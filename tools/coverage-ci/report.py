"""Сверить JUnit с GitHub CI и вывести покрытие одного запуска в Markdown, HTML, LCOV и SonarQube."""
import argparse
from collections import Counter, defaultdict
import hashlib
from html import escape
import json
from pathlib import Path
import re
import subprocess
import sys
import xml.etree.ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build import PRODUCT, ROOT, SUITES, file_hash, read_json


def digest(value):
    return hashlib.sha256(json.dumps(value, ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()


def test_results(directory, expected):
    by_status = defaultdict(list)
    for result in sorted((directory / "junit").glob("*-result.xml")):
        cases = ET.parse(result).findall(".//testcase")
        if not cases:
            raise ValueError(f"{result}: отсутствуют testcase")
        for case in cases:
            status = case.get("status")
            if status not in ("passed", "skipped") or any(case.find(tag) is not None for tag in ("error", "failure")):
                raise ValueError(f"{directory.name}: {case.get('name')}: {ET.tostring(case, encoding='unicode')}")
            by_status[status].append((case.attrib["classname"], case.attrib["name"]))
    received = {key: {"count": len(rows), "sha256": digest(sorted(rows))} for key, rows in by_status.items()}
    if received != expected:
        raise ValueError(f"{directory.name}: состав и статусы JUnit разошлись с GitHub CI: {received}, ожидалось {expected}")
    if (directory / "exit.txt").read_text(encoding="utf-8-sig").strip() != "0":
        raise ValueError(f"{directory.name}: ненулевой код ADD")
    # ADD сохраняет потоковую и финальную копии Allure с разными UUID.
    allure = set()
    for path in (directory / "allure").glob("*-result.json"):
        record = read_json(path)
        if not record.pop("uuid") or record["status"] not in by_status:
            raise ValueError(f"Ошибка Allure в {path}")
        allure.add(json.dumps(record, sort_keys=True, ensure_ascii=False))
    if len(allure) != sum(map(len, by_status.values())):
        raise ValueError(f"{directory.name}: {len(allure)} записей Allure, число отличается от JUnit")
    return by_status


def verify_contexts(work, hits):
    path = "epf/xddTestRunner/xddTestRunner/Forms/УправляемаяФорма/Ext/Form/Module.bsl"
    source = (work / "src" / path).read_text(encoding="utf-8-sig")
    result = []
    for context, method in (("НаСервере", "ПриСозданииНаСервере"), ("НаКлиенте", "ПриОткрытии")):
        signature = rf"(?im)^&{context}\s*\nПроцедура {method}\([^\n]*\)(?:[^\n]*\n)(.*?)^КонецПроцедуры\b"
        body = re.search(signature, source, re.DOTALL)
        if body:
            first = source.count("\n", 0, body.start(1)) + 1
            end = first + body[1].count("\n")
            recorded = sorted(n for n in hits.get(path, {}) if first <= n < end)
            if recorded:
                result.append((method, recorded[0], hits[path][recorded[0]]))
                continue
        raise ValueError(f"Нет замера {context} в {method} ({path})")
    return result


def analyze(work, run):
    manifest = read_json(work / "modules.json")
    modules = manifest["modules"]
    index = {(m["id"].lower(), m["prop"].lower()): m for m in modules}
    if len(index) != len(modules):
        raise ValueError("Повторился UUID сборки")
    embedded = set()
    for fixture in manifest["embeddedTests"]:
        if file_hash(work / "src" / fixture["source"]) != fixture["sha256"]:
            raise ValueError(f"Изменилась встроенная тестовая обработка: {fixture['source']}")
        embedded.update(tuple(key) for key in fixture["ids"])
    if embedded.intersection(index):
        raise ValueError("UUID встроенной тестовой обработки совпал с UUID модуля манифеста")
    product = {m["source"]: m for m in modules if m["product"]}
    static = {key.replace("\\", "/"): value for key, value in read_json(work / "lines.json").items()}
    rows, lengths = {}, {}
    for path, module in sorted(product.items()):
        source = work / "src" / path
        if file_hash(source) != module["sha256"] or file_hash(ROOT / path) != module["sha256"]:
            raise ValueError(f"BSL не совпадает с исходником сборки: {path}")
        content = source.read_text(encoding="utf-8-sig").splitlines()
        lengths[path] = len(content)
        if path not in static and any(s.strip() and not s.lstrip().startswith("//") for s in content):
            raise ValueError(f"Нет результата статического анализа для {path}")
        numbers = sorted(set(static.get(path, [])))
        if any(n < 1 or n > len(content) for n in numbers):
            raise ValueError(f"Статическая строка за границами исходного файла: {path}")
        rows[path] = dict.fromkeys(numbers, 0)
    reference = read_json(Path(__file__).with_name("reference.json"))
    tests, suites, outside, contexts = {}, {}, {}, {}
    for suite in SUITES:
        dest = run / suite
        tests[suite] = test_results(dest, reference["suites"][suite])
        hits = defaultdict(Counter)
        extra = defaultdict(Counter)
        for record in read_json(dest / "raw.json")["Data"]:
            ident = record["ModuleId"]
            if ident["ModuleType"] != "ExtMDModule":
                continue
            key = (ident["ObjectID"].lower(), ident["PropertyID"].lower())
            if suite == "xunit" and key in embedded:
                continue
            if key not in index:
                raise ValueError(f"{suite}: неопознанный внешний модуль {ident}")
            module = index[key]
            if not module["product"]:
                continue
            path = module["source"]
            for line in record["LineInfo"]:
                number, count = line["LineNo"], line["Frequency"]
                if not 1 <= number <= lengths[path] or count < 0:
                    raise ValueError(f"{suite}: недопустимое событие {path}:{number} ({count})")
                if count:
                    target = hits if number in rows[path] else extra
                    target[path][number] += count
        if not hits:
            raise ValueError(f"{suite}: отладчик не зарегистрировал ни одной продуктовой строки")
        for path, counts in hits.items():
            for n, count in counts.items():
                rows[path][n] += count
        suites[suite], outside[suite] = hits, extra
        contexts[suite] = verify_contexts(work, hits)
    return manifest, reference, tests, rows, suites, outside, contexts


def export(out, rows):
    root = ET.Element("coverage", version="1")
    lcov = []
    for path, lines in rows.items():
        # Пустые модули отражаются в сводке, запись SF/DA нужна для модулей с покрываемыми строками.
        if not lines:
            continue
        file = ET.SubElement(root, "file", path=path)
        lcov.append("SF:" + path)
        for n, count in lines.items():
            ET.SubElement(file, "lineToCover", lineNumber=str(n), covered=str(count > 0).lower())
            lcov.append(f"DA:{n},{count}")
        lcov += [f"LF:{len(lines)}", f"LH:{sum(c > 0 for c in lines.values())}", "end_of_record"]
    ET.indent(root)
    ET.ElementTree(root).write(out / "sonar-coverage.xml", encoding="utf-8", xml_declaration=True)
    (out / "lcov.info").write_text("\n".join(lcov) + "\n", encoding="utf-8")


def percentage(hits, total):
    return f"{100 * hits / total:.2f} %".replace(".", ",") if total else "—"


def interval_text(values):
    ranges = []
    for n in sorted(values):
        if ranges and n == ranges[-1][1] + 1:
            ranges[-1][1] = n
        else:
            ranges.append([n, n])
    return ", ".join(str(a) if a == b else f"{a}–{b}" for a, b in ranges) or "—"


def table(headers, rows, md, html):
    md += ["| " + " | ".join(headers) + " |", "|" + "|".join("---" for _ in headers) + "|"]
    html.append("<table><thead><tr>" + "".join(f"<th>{escape(h)}</th>" for h in headers) + "</tr></thead><tbody>")
    for row in rows:
        md.append("| " + " | ".join(str(v).replace("|", r"\|") for v in row) + " |")
        html.append("<tr>" + "".join(f"<td>{escape(str(v))}</td>" for v in row) + "</tr>")
    md.append("")
    html.append("</tbody></table>")


def render(out, env, build, result):
    manifest, reference, tests, rows, suites, outside, contexts = result
    paths = sorted(rows)
    total = sum(len(lines) for lines in rows.values())
    covered = {p: {n for n, count in rows[p].items() if count} for p in paths}
    unique = sum(map(len, covered.values()))
    fingerprint = digest(sorted((m["source"], m["sha256"]) for m in manifest["modules"] if m["product"]))
    md, html = [], []
    def heading(text, level=2):
        md.extend(["#" * level + " " + text, ""])
        html.append(f"<h{level}>{escape(text)}</h{level}>")
    def paragraph(text):
        md.extend([text, ""])
        html.append("<p>" + escape(text) + "</p>")
    heading("Покрытие строк Vanessa-ADD", 1)
    paragraph(f"Выполнено {unique} из {total} покрываемых строк ({percentage(unique, total)}). "
              f"Код без попаданий — {total - unique} строк.")
    paragraph(f"Машина {env['machine']}, Windows, платформа 1С {env['version']} {env['arch']}. "
              f"Начало прогона {env['start']}. Измерены тонкий клиент и автономный сервер 1С.")
    heading("Тесты и вклад наборов")
    totals = Counter()
    table_rows = []
    for suite in SUITES:
        data = tests[suite]
        passed, skipped = len(data["passed"]), len(data["skipped"])
        hits = sum(len(numbers) for numbers in suites[suite].values())
        table_rows.append((f"tests/{suite}", passed + skipped, passed, skipped, 0, hits, percentage(hits, total)))
        totals.update(passed=passed, skipped=skipped)
    table_rows.append(("Оба набора", sum(totals.values()), totals["passed"], totals["skipped"], 0, unique, percentage(unique, total)))
    table(["Набор", "Тесты", "Пройдены", "Пропуски", "Ошибки", "Строки с попаданиями", "Покрытие"], table_rows, md, html)
    overlap = sum(len(v) for suite in suites.values() for v in suite.values()) - unique
    paragraph(f"Оба набора выполнили {overlap} общих строк. Итог учитывает каждую такую строку один раз. "
              "Классы, имена, повторения и статусы всех тестов совпали с эталонным JUnit. Числа записей JUnit и Allure совпали.")
    paragraph("На управляемой форме xddTestRunner проверены попадания внутри двух обработчиков с явными директивами исполнения. "
              "Пропажа клиентского или серверного замера завершает проверку ошибкой.")
    table(["Набор", "Обработчик", "Строка BSL", "Выполнения"],
          [(suite, *row) for suite in SUITES for row in contexts[suite]], md, html)
    url = reference["run"]
    md.extend([f"[Эталонный отчёт Allure для Windows]({url})", ""])
    html.append(f'<p><a href="{escape(url, quote=True)}">Эталонный отчёт Allure для Windows</a></p>')
    heading("Покрытие по каталогам")
    def stats(label, subset):
        n = sum(len(rows[p]) for p in subset)
        hit = sum(len(covered[p]) for p in subset)
        return (label, len(subset), n, hit, n - hit, percentage(hit, n))
    groups = [stats(base, [p for p in paths if p.startswith(base + "/")]) for base in PRODUCT]
    table(["Исходники", "Модули", "Строки", "Покрыто", "Без попаданий", "Покрытие"], groups + [stats("Всего", paths)], md, html)
    heading("Как считали")
    paragraph(f"В сборке {build['binaries']} EPF и ERF. В продуктовую область вошли {len(paths)} BSL-модулей поставки, "
              f"из них {sum(not lines for lines in rows.values())} без покрываемых строк. Сюда входят поставляемые дымовые проверки. "
              "Фикстуры, тестовая конфигурация, тесты фреймворка и features/libraries/VB исключены.")
    paragraph("Lines_to_cover_1c 0.1.0 определяет покрываемые строки по исходному BSL, включая модули без попаданий. "
              "CoverageBSL 0.5.0 записывает исполнения через HTTP-отладчик 1С. Замеры сопоставлены с BSL по UUID объекта и свойства модуля. "
              "Совпадающие UUID разделены в копии XML перед сборкой. SHA-256 исходных BSL проверены.")
    paragraph(f"Git HEAD рабочей копии при сборке — {manifest['commit']}. "
              f"Контрольная сумма путей и SHA-256 измеренных BSL — {fingerprint}.")
    git = ["git", "-C", str(ROOT)]
    if not subprocess.check_output(git + ["status", "--porcelain", "--untracked-files=all", "--", *PRODUCT]):
        commit = subprocess.check_output(git + ["rev-parse", "HEAD"], text=True).strip()
        paragraph(f"Продуктовые BSL побайтово совпали с рабочей копией коммита {commit}. "
                  "Git подтвердил чистое состояние продуктовых каталогов.")
    extra = {p: set().union(*(s.get(p, {}) for s in outside.values())) for p in paths}
    diffs = [(p, interval_text(numbers)) for p, numbers in extra.items() if numbers]
    if diffs:
        paragraph(f"Для {sum(map(len, extra.values()))} физических строк отладчик записал событие вне списка статического анализатора. "
                  "Такие события сохранены в исходном замере и перечислены ниже. В процент по статическим строкам они не входят.")
        table(["Модуль", "Строки вне статического списка"], diffs, md, html)
    paragraph("Для SonarQube передайте sonar-coverage.xml через sonar.coverageReportPaths. "
              "Для VS Code откройте корень репозитория и загрузите lcov.info в Coverage Gutters. Пути в обоих файлах заданы относительно корня репозитория.")
    heading("Штатные пропуски")
    skipped_cases = Counter((suite, group, name) for suite in SUITES for group, name in tests[suite]["skipped"])
    table(["Набор", "Группа", "Тест", "Число"], [(*k, count) for k, count in sorted(skipped_cases.items())], md, html)
    heading("Покрытие по исходным файлам")
    columns = ["BSL-модуль", "Строки", "xUnit", "Smoke", "Объединение", "Покрытие"]
    file_rows = [(p, len(rows[p]), *(len(suites[s].get(p, {})) for s in SUITES), len(covered[p]),
                  percentage(len(covered[p]), len(rows[p]))) for p in paths]
    table(columns, file_rows, md, html)
    html.append("<h2>Номера строк по модулям</h2>")
    for p in paths:
        if rows[p]:
            html.append(f"<details><summary>{escape(p)}</summary><p>Покрыты: {interval_text(covered[p])}</p>"
                        f"<p>Без попаданий: {interval_text(set(rows[p]) - covered[p])}</p></details>")
    (out / "coverage.md").write_text("\n".join(md), encoding="utf-8")
    page = """<!doctype html><html lang="ru"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Покрытие строк Vanessa-ADD</title><style>
:root{color-scheme:light dark}body{max-width:90rem;margin:auto;padding:1.5rem;font:16px/1.5 system-ui,sans-serif}
h1,h2{line-height:1.2}h2{margin-top:2rem}table{border-collapse:collapse;width:100%;margin-bottom:1.2rem}
td,th{border-bottom:1px solid #8887;padding:.35rem;text-align:right;font-variant-numeric:tabular-nums}
td:first-child,th:first-child{text-align:left;overflow-wrap:anywhere}tbody tr:nth-child(even){background:#8881}
summary{cursor:pointer;overflow-wrap:anywhere}details>p{margin-left:1rem}a{color:inherit;text-decoration:underline}
@media(max-width:700px){body{padding:.5rem}table{display:block;overflow:auto}}
</style></head><body>"""
    (out / "coverage.html").write_text(page + "\n".join(html) + "</body></html>\n", encoding="utf-8")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for key in ("work", "run", "out"):
        parser.add_argument("--" + key, type=Path, required=True)
    args = parser.parse_args()
    results = analyze(args.work, args.run)
    args.out.mkdir(parents=True, exist_ok=True)
    export(args.out, results[3])
    render(args.out, read_json(args.run / "environment.json"), read_json(args.work / "build.json"), results)
    print(f"Отчёты записаны в {args.out}")
