"""Сборка тестовой базы и EPF для измерения покрытия Windows x64."""
import argparse
import collections
import hashlib
import json
import re
import shutil
import subprocess
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PRODUCT = ("epf", "plugins", "features/libraries", "tests/smoke", "tests/smoke-add-plus",
           "tools/epf", "tools/add-plus", "lib/featurereader", "lib/video")
TEST_TREES = ("plugins", "tests/xunit", "tests/smoke", "tests/fixtures", "fixtures")
OBJECT = "a637f77f-3840-441d-a1c3-699c8c5cb7e0"
FORM = "32e087ab-1491-49b6-aba7-43571b41ac2b"
METADATA = re.compile(rb'<(ExternalDataProcessor|ExternalReport|Form) uuid="([0-9a-fA-F-]{36})"')
SUITES = ("xunit", "smoke")


def file_hash(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def read_json(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def write_json(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding="utf-8")


def under(path, roots):
    return any(path.is_relative_to(Path(base)) for base in roots)


def inventory(root):
    descriptors, modules = {}, []
    for parent in dict.fromkeys((*PRODUCT, *TEST_TREES)):
        for path in (root / parent).rglob("*.xml"):
            rel = path.relative_to(root)
            if rel in descriptors or not path.with_suffix("").is_dir():
                continue
            match = METADATA.search(path.read_bytes())
            if not match or match[1] == b"Form":
                continue
            tree = path.with_suffix("")
            descriptors[rel] = "erf" if match[1] == b"ExternalReport" else "epf"
            candidates = [(path, tree / "Ext/ObjectModule.bsl", OBJECT)]
            for form in (tree / "Forms").glob("*.xml"):
                candidates.append((form, form.with_suffix("") / "Ext/Form/Module.bsl", FORM))
            for xml, bsl, prop in candidates:
                if not bsl.is_file():
                    continue
                source = bsl.relative_to(root)
                match_id = METADATA.search(xml.read_bytes())
                if not match_id:
                    raise ValueError(f"В XML не найден UUID для {source}")
                modules.append(dict(source=source.as_posix(), xml=xml.relative_to(root).as_posix(),
                                    original=match_id[2].decode().lower(), prop=prop,
                                    product=under(source, PRODUCT) and not source.is_relative_to("features/libraries/VB"),
                                    sha256=file_hash(bsl)))
    expected = {p.relative_to(root).as_posix() for parent in PRODUCT for p in (root / parent).rglob("*.bsl")
                if not p.is_relative_to(root / "features/libraries/VB")}
    if expected != {m["source"] for m in modules if m["product"]}:
        raise ValueError(f"Неполная карта BSL: {sorted(expected - {m['source'] for m in modules})}")
    return descriptors, modules


def assign_ids(stage, modules):
    groups = collections.Counter((m["original"], m["prop"]) for m in modules)
    ids = set()
    for module in modules:
        old, prop = module["original"], module["prop"]
        new = old
        if groups[old, prop] > 1:
            new = str(uuid.uuid5(uuid.NAMESPACE_URL, "vanessa-add/coverage/" + module["source"]))
            xml = stage / module["xml"]
            data = xml.read_bytes()
            match = METADATA.search(data)
            if not match or match[2].decode().lower() != old:
                raise ValueError(f"UUID изменился: {xml}")
            xml.write_bytes(data[:match.start(2)] + new.encode() + data[match.end(2):])
        if (new, prop) in ids or file_hash(stage / module["source"]) != module["sha256"]:
            raise ValueError(f"Неоднозначный модуль или изменился BSL: {module['source']}")
        ids.add((new, prop))
        module["id"] = new


def embedded_test_modules(work, ibcmd, connection):
    # Загрузчики записывают макеты на диск как EPF и исполняют их как отдельные обработки.
    result, known = [], {}
    tree = work / "src"
    for template in sorted((tree / "tests/xunit").glob("**/Templates/ТестовыйНабор*/Ext/Template.bin")):
        sha = file_hash(template)
        if sha not in known:
            temp = work / "embedded-tests" / sha[:12]
            temp.mkdir(parents=True, exist_ok=True)
            epf = temp / "input.epf"
            shutil.copyfile(template, epf)
            ibcmd("config", "export", connection, f"--file={epf}", temp / "dump.xml")
            ids = []
            for xml in sorted(temp.rglob("*.xml")):
                match = METADATA.search(xml.read_bytes())
                if match:
                    ids.append([match[2].decode().lower(), FORM if match[1] == b"Form" else OBJECT])
            if not ids:
                raise ValueError(f"Выгрузка тестовой обработки пуста: {template}")
            known[sha] = ids
        result.append(dict(source=template.relative_to(tree).as_posix(), sha256=sha, ids=known[sha]))
    return result


def prepare(work, platform, static):
    # Отдельная копия нужна для замены UUID и для относительного поиска EPF в тестах.
    work.mkdir(parents=True, exist_ok=False)
    stage, db = work / "src", work / "db"
    stage.mkdir()
    git = ["git", "-C", str(ROOT)]
    paths = subprocess.check_output(git + ["ls-files", "-co", "--exclude-standard", "-z"]).decode().split("\0")
    for rel in filter(None, paths):
        source, dest = ROOT / rel, stage / rel
        if source.is_file():
            dest.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, dest)
    descriptors, modules = inventory(stage)
    assign_ids(stage, modules)
    manifest = dict(commit=subprocess.check_output(git + ["rev-parse", "HEAD"], text=True).strip(), modules=modules)
    logs = work / "build.log"
    def ibcmd(*args):
        with logs.open("ab") as log:
            subprocess.run([platform / "ibcmd.exe", "infobase", *args, f"--data={work / 'ibcmd-data'}"], stdout=log, stderr=subprocess.STDOUT,
                           check=True, timeout=180)
    conn = f"--db-path={db}"
    print("Создание информационной базы", flush=True)
    ibcmd("create", conn, "--create-database", "--apply", "--force")
    ibcmd("config", "import", conn, stage / "lib/CF/83xddNoSync")
    ibcmd("config", "apply", conn, "--force")
    for name, folder in (("CIMock", "МокТестирование"), ("CIMockTests", "ТестМоков")):
        ext = work / name
        shutil.copytree(stage / "lib/cfe" / folder, ext)
        ibcmd("config", "extension", "create", conn, f"--name={name}", f"--name-prefix={name}_", "--purpose=customization")
        ibcmd("config", "extension", "update", conn, f"--name={name}", "--safe-mode=no", "--unsafe-action-protection=no")
        ibcmd("config", "import", conn, f"--extension={name}", ext)
        ibcmd("config", "apply", conn, f"--extension={name}", "--force")
    runner = Path("epf/xddTestRunner/xddTestRunner.xml")
    builds = sorted(d for d in descriptors if d == runner or under(d, TEST_TREES))
    for index, desc in enumerate(builds, 1):
        # Для ibcmd на Windows пути входа/выхода обработки должны быть в ASCII.
        tmp = work / "compile"
        tmp.mkdir()
        src = stage / desc
        shutil.copyfile(src, tmp / "source.xml")
        shutil.copytree(src.with_suffix(""), tmp / "source")
        binary = tmp / ("result." + descriptors[desc])
        print(f"{index}/{len(builds)} {desc.as_posix()}", flush=True)
        ibcmd("config", "import", conn, f"--out={binary}", tmp / "source.xml")
        if not binary.stat().st_size:
            raise ValueError(f"Пустой результат сборки {desc}")
        dest = stage / "xddTestRunner.epf" if desc == runner else src.parent.parent / (src.stem + binary.suffix)
        shutil.copyfile(binary, dest)
        shutil.rmtree(tmp)
    manifest["embeddedTests"] = embedded_test_modules(work, ibcmd, conn)
    write_json(work / "modules.json", manifest)
    print("Статический анализ поставляемых BSL", flush=True)
    args = [str(static), "--base", str(stage), "--out", str(work / "lines.json"), "--format", "json"]
    for entry in PRODUCT:
        args.extend(("--src", str(stage / entry)))
    with logs.open("ab") as log:
        subprocess.run(args, stdout=log, stderr=subprocess.STDOUT, check=True, timeout=300)
    write_json(work / "build.json", {"binaries": len(builds), "modules": len(modules)})
    print(f"Собрано {len(builds)} обработок и отчётов", flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ("work", "platform", "static"):
        parser.add_argument("--" + arg, type=Path, required=True)
    opts = parser.parse_args()
    prepare(opts.work.resolve(), opts.platform.resolve(), opts.static.resolve())
