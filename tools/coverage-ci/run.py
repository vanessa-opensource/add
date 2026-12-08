"""Запустить оба набора GitHub CI с замером клиента, тест-клиента и сервера 1С."""
import argparse
import contextlib
import datetime
import os
import platform
import shutil
import socket
import struct
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build import ROOT, SUITES, read_json, write_json


def port():
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


def wait_ready(process, ready, name):
    deadline = time.monotonic() + 45
    while not ready():
        if process.poll() is not None or time.monotonic() >= deadline:
            raise RuntimeError(f"{name}: нет готовности, код {process.poll()}")
        time.sleep(0.2)


def port_open(number):
    with socket.socket() as sock:
        return sock.connect_ex(("127.0.0.1", number)) == 0


@contextlib.contextmanager
def process(args, log, cwd):
    with log.open("wb") as stream:
        proc = subprocess.Popen(args, stdout=stream, stderr=subprocess.STDOUT, cwd=cwd)
        try:
            yield proc
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.wait(timeout=20)


def run_client(exe, url, output, args, parameters, timeout):
    opts = [str(exe), "ENTERPRISE", "/WS", url, "/Lru", "/VLru", "/DisableStartupDialogs",
            "/DisableStartupMessages", "/DisableUnrecoverableErrorMessage", "/Out", str(output), *args]
    # Платформа разбирает вложенные кавычки /C по правилам 1С для Windows.
    command = subprocess.list2cmdline(opts) + ' /C "' + parameters.replace('"', '""') + '"'
    subprocess.run(command, cwd=output.parent, check=True, timeout=timeout)


def run_suite(work, output, suite, bin_dir, oscript):
    src = work / "src"
    dest = output / suite
    junit = dest / "junit"
    junit.mkdir(parents=True)
    (dest / "allure").mkdir()
    debug_port, web_port, client_port = port(), port(), port()
    debug = f"http://127.0.0.1:{debug_port}"
    url = f"http://127.0.0.1:{web_port}"
    flags = ["/Debug", "-http", "-attach", "/DEBUGGERURL", debug]
    exe = bin_dir / "1cv8c.exe"
    profile = "xUnitParams-83xdd.json" if suite == "smoke" else "xUnitParams.json"
    config = read_json(src / "tools/JSON" / profile)
    config["ИмяФайлаЛогВыполненияСценариев"] = str(dest / "tests.log")
    write_json(dest / "profile.json", config)
    parameters = [
        f'workspaceRoot "{src}"', f'xddConfig "{dest / "profile.json"}"', f'xddTestClient ::{client_port}',
        "xddTestClientAdditional " + " ".join(flags),
        f'xddRun ЗагрузчикКаталога "{src / "tests" / suite}"',
        f'xddReport ГенераторОтчетаJUnitXML "{junit / "report.xml"}"',
        f'xddReport ГенераторОтчетаAllureXMLВерсия2 "{dest / "allure"}"',
        f'xddExitCodePath ГенерацияКодаВозврата "{dest / "exit.txt"}"', "xddShutdown", ""]
    print(f"Запуск {suite}, HTTP {web_port}, отладчик {debug_port}, тест-клиент {client_port}", flush=True)
    with contextlib.ExitStack() as stack:
        def start(args, log):
            return stack.enter_context(process(args, dest / log, src))
        notify = dest / "dbgs.notify"
        dbg = start([bin_dir / "dbgs.exe", "--addr=127.0.0.1", f"--port={debug_port}", f"--notify={notify}"], "dbgs.log")
        wait_ready(dbg, notify.is_file, "dbgs")
        server = start([bin_dir / "ibsrv.exe", f"--db-path={output / 'db'}", f"--data={output / 'server-data'}",
                        "--http-address=127.0.0.1",
                        f"--http-port={web_port}", "--debug=server", f"--debug-server-url={debug}",
                        f"--log-data={dest / 'server-log'}"], "ibsrv.log")
        wait_ready(server, lambda: port_open(web_port), "ibsrv")
        if suite == SUITES[0]:
            run_client(exe, url, dest / "admin.log", [], "AdminCreate", 90)
        collector = start([oscript, ROOT / "tools/coverage-pilot/collect.os", debug, dest, "700"], "collector.log")
        wait_ready(collector, (dest / "ready").is_file, "CoverageBSL")
        try:
            run_client(exe, url, dest / "client.log", ["/NAdmin", "/TestManager", "/DisplayAllFunctions", "/iTaxi",
                       "/Execute", str(src / "xddTestRunner.epf"), *flags], ";".join(parameters), 600)
        finally:
            (dest / "done").touch()
            if collector.wait(timeout=90) or not (dest / "raw.json").is_file():
                raise RuntimeError(f"{suite}: CoverageBSL не записал замер")
        if not (dest / "exit.txt").is_file() or (dest / "exit.txt").read_text(encoding="utf-8-sig").strip() != "0":
            raise RuntimeError(f"{suite}: ADD вернул ошибку, проверьте JUnit и журнал {dest}")
    print(f"Завершён {suite}", flush=True)


def measure(work, output, bin_dir, oscript):
    if not (work / "build.json").is_file():
        raise ValueError(f"Нет завершённой сборки в {work}")
    exe = bin_dir / "1cv8c.exe"
    with exe.open("rb") as stream:
        stream.seek(60)
        offset, = struct.unpack("<I", stream.read(4))
        stream.seek(offset + 4)
        machine, = struct.unpack("<H", stream.read(2))
    env = dict(os.environ, COVERAGE_CLIENT=str(exe))
    version = subprocess.check_output(["powershell", "-NoProfile", "-Command",
        "(Get-Item -LiteralPath $env:COVERAGE_CLIENT).VersionInfo.FileVersion"], text=True, env=env).strip()
    if not version.startswith("8.3.27.") or machine != 0x8664:
        raise ValueError(f"Требуется 8.3.27 x64, получено {version} / {machine:#x}")
    output.mkdir(parents=True, exist_ok=False)
    write_json(output / "environment.json", {"machine": platform.node(), "version": version, "arch": "x64",
               "start": datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")})
    shutil.copytree(work / "db", output / "db")
    for suite in SUITES:
        run_suite(work, output, suite, bin_dir, oscript)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("work", "output", "platform", "oscript"):
        parser.add_argument("--" + key, type=Path, required=True)
    opts = parser.parse_args()
    measure(opts.work.resolve(), opts.output.resolve(), opts.platform.resolve(), opts.oscript.resolve())
