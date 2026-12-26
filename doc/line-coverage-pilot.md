# Пилот построчного покрытия Vanessa-ADD на 8.3.27 x64

На машине «офис» (`317WS034`) файловая 1С:Предприятие 8.3.27.1786 x64 выполнила код двух плагинов Vanessa-ADD. В общем прогоне выполнено **19 из 1 068 исполняемых строк (1,78%)**. Знаменатель относится к четырём BSL-файлам этих двух плагинов. [Архитектура и план внедрения](line-coverage-plan.md)

## Результат по модулям

| Плагин | Модуль | Покрыто / исполняемых | Выполнений строк |
|---|---|---:|---:|
| LoadSettings | Объект | 6 / 7 | 6 |
| LoadSettings | Управляемая форма | 3 / 996 | 6 |
| ВыводВЛогФайл | Объект | 7 / 32 | 8 |
| ВыводВЛогФайл | Управляемая форма | 3 / 33 | 6 |
| **Итого** | | **19 / 1 068** | **26** |

В обоих плагинах проверен вызов серверного метода `ОписаниеПлагина`. На клиенте проверены результаты `LoadSettings.ПростойТип(42)` и `ВыводВЛогФайл.Открыт()`. Общий сценарий после подключения второго плагина снова вызывает форму первого. Строки 57, 59 и 61 формы LoadSettings получили по два попадания, в раздельных запусках — по одному. Остальные частоты совпали. В общей выгрузке присутствуют все 1 049 исполняемых строк с нулевой частотой.

## Как привязать события отладчика к файлам

Для каждого варианта сборки выполнены четыре запуска в отдельной файловой базе с управляемым приложением. Первый запуск проверяет оба плагина без отладчика. Следующие три снимают покрытие первого плагина, второго и обоих вместе. Контрольные методы успешно вернули ожидаемые значения во всех восьми запусках.

На 8.3.27.1786 для событий внешних модулей `ExtMDModule` поля `URL` и `ExtensionName` пусты. Обе исходные обработки используют UUID объекта `11c5f751-bfaf-480a-92fe-7f30023f2e9a` и UUID формы `4e8e1a4a-a947-419b-95c8-58a411e3ffa4`. Событие различает вид модуля через `PropertyID`, однако в общем прогоне на каждую пару `ObjectID` и `PropertyID` приходится два исходных файла. Экспорт этого замера завершился с диагностикой «кандидатов 2». В раздельных запусках плагин известен из сценария, что позволяет получить независимый эталон частот.

Параметр `-DistinctCoverageIds` задаёт два фиксированных UUID в **сборочной копии XML** плагина «ВыводВЛогФайл», перед компиляцией EPF. В манифесте замера сохранены исходные и фактические UUID, соответствующие им пути, SHA-256 исходных BSL и собранных EPF. Хеши всех четырёх BSL совпали у обеих сборок. После приведения идентификаторов к исходным совпали исходные события внешних модулей и частоты для каждого из трёх сценариев в обеих сборках. Эту проверку необходимо повторить для остальных групп коллизий при расширении пилота.

## Воспроизведение на «офисе»

Рабочее дерево находится в `C:\Users\UserZero\Documents\repo\add-coverage-pr4`. Скрипт создаёт базы, собирает обе EPF из исходных XML с помощью `ibcmd`, запускает клиент и собственный `dbgs` на свободном порту локального интерфейса. OneScript с CoverageBSL снимает события, `lines-to-cover` строит статический список. Каждый запуск получает свой каталог в `build\coverage-pilot\runs`. Для экспорта завершённого замера 1С можно закрыть.

В подготовленном дереве инструменты лежат под `build\coverage-pilot\tools`.

| Инструмент | Путь относительно каталога инструментов |
|---|---|
| Платформа 8.3.27.1786 x64 | `platform\8.3.27.1786\bin` с `ibcmd.exe`, `1cv8.exe` и `dbgs.exe`. Другую установку 8.3.27 x64 можно указать параметром `-PlatformBin`. |
| OneScript 1.9.4.16 x64 и CoverageBSL 0.5.0 | `onescript\bin\oscript.exe` с библиотекой `coveragebsl` в пути поиска OneScript. [OneScript](https://github.com/EvilBeaver/OneScript/releases/tag/v1.9.4) · [CoverageBSL](https://github.com/yukon39/CoverageBSL/releases/tag/v0.5.0) |
| lines-to-cover 0.1.0, дистрибутив Windows | `static\image\bin\lines-to-cover.bat`. [Релиз](https://github.com/Segate-ekb/Lines_to_cover_1c/releases/tag/v0.1.0) |

В PowerShell на «офисе» выполните весь блок. Первый экспорт суммирует независимые прогоны, второй обрабатывает один общий прогон.

```powershell
Set-Location 'C:\Users\UserZero\Documents\repo\add-coverage-pr4'

powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\coverage-pilot\run.ps1
if ($LASTEXITCODE) { throw 'Ошибка исходной сборки или прогона' }
$original = (Get-Content -Raw 'build\coverage-pilot\last-run.txt').Trim()
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\coverage-pilot\report.ps1 -RunDirectory $original -Dataset separate
if ($LASTEXITCODE) { throw 'Ошибка экспорта раздельных замеров' }

powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\coverage-pilot\run.ps1 -DistinctCoverageIds
if ($LASTEXITCODE) { throw 'Ошибка сборки или прогона с раздельными UUID' }
$joint = (Get-Content -Raw 'build\coverage-pilot\last-run.txt').Trim()
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\tools\coverage-pilot\report.ps1 -RunDirectory $joint -Dataset joint
if ($LASTEXITCODE) { throw 'Ошибка экспорта общего замера' }
```

Отрицательная проверка — отдельно выполнить `report.ps1 -RunDirectory $original -Dataset joint`. Ожидается ненулевой код и сообщение с числом кандидатов. При неоднозначном входе скрипт останавливается до записи отчёта. При повторном экспорте сохранённого замера сверяются коммит и SHA-256 BSL.

В каталоге замера находятся `environment.json` с манифестом, `lines.json` со статическим перечнем, исходные `A/raw.json`, `B/raw.json`, `AB/raw.json` и результаты проверок `proof.txt`. Общий отчёт лежит в `$joint\reports\joint`, раздельный — в `$original\reports\separate`. Каждый содержит `lcov.info`, `sonar-coverage.xml` и `summary.json`.

## Просмотр результатов

**VS Code.** Откройте корень рабочей копии с исходниками того же коммита, скопируйте в корень `lcov.info`, откройте нужный `.bsl` и выполните **Coverage Gutters: Display Coverage**. На «офисе» VS Code 1.95.3 и Coverage Gutters 2.15.0 открыли все четыре файла. В журнале расширения подтверждены четыре совпавших пути, включая обе управляемые формы и кириллицу. LCOV сохраняет число выполнений конкретной строки. [Coverage Gutters](https://marketplace.visualstudio.com/items?itemName=ryanluker.vscode-coverage-gutters)

**SonarQube.** Перенесите `sonar-coverage.xml` в рабочую копию анализируемого коммита. Передайте сканеру `-Dsonar.coverageReportPaths=sonar-coverage.xml` и включите в область анализа четыре соответствующих BSL-файла. Серверу нужна поддержка BSL. Путь `file/@path` считается от корня проекта, `covered` передаётся для каждой исполняемой строки. XML проверен на «офисе» по схеме Generic Coverage от SonarSource. [Формат SonarQube](https://docs.sonarsource.com/sonarqube-server/analyzing-source-code/test-coverage/generic-test-data)

На отдельном экземпляре SonarQube Community Build 25.4.0.105899 с 1C (BSL) Community Plugin 1.20.0 выполнен импорт через SonarScanner CLI 6.2.1.4610. Сканер сообщил `Imported coverage data for 4 files`, сервер завершил обработку со статусом `SUCCESS`. API вернул `lines_to_cover=1068`, `uncovered_lines=1049` и `line_coverage=1.8`. Для каждого файла через `api/sources/lines` проверены номера строк и признак покрытия. Все 1 068 значений совпали с XML. [Открыть проект в браузере «офиса»](http://127.0.0.1:19082/dashboard?id=vanessa-add-coverage-pilot)

Веб-интерфейс слушает `127.0.0.1:19082` на «офисе». Проект доступен для чтения без входа. Данные этого экземпляра хранятся в `D:\bb-pilots\add-coverage-8c2bp8\sonarqube-25.4.0.105899\data`. Если после перезагрузки машины потребуется снова открыть результаты, подойдёт следующая команда PowerShell.

```powershell
$stand = 'D:\bb-pilots\add-coverage-8c2bp8'
$env:JAVA_HOME = Join-Path $stand 'jdk-21.0.13.1+2'
$env:SONAR_JAVA_PATH = Join-Path $env:JAVA_HOME 'bin\java.exe'
& (Join-Path $stand 'sonarqube-25.4.0.105899\bin\windows-x86-64\StartSonar.bat')
```

В архиве результатов лежат оба варианта замера, проверка отказа при неоднозначных UUID и протоколы потребителей. После распаковки команда `python3 validate.py` заново сравнивает сырые события, манифесты, статический список и оба формата, включая частоты повторного вызова.

## Полный набор CI для ветки PR № 4

Проверка запускает `tests/xunit` и `tests/smoke` в тонком клиенте с автономным сервером. В качестве эталона используются имена, классы, число повторений и статусы тестов из исторического прогона 1 декабря 2026 года. Список модулей охватывает исходники поставляемых обработок, включая модули без попаданий. [Офисный отчёт в Markdown](coverage-ci/coverage.md) · [Самодостаточный HTML](coverage-ci/coverage.html) · [Эталонный Allure для Windows](https://vanessa-opensource.github.io/add/ci/46608997054/1/windows/)

Для воспроизведения нужны Windows, Git, Python 3.9 или новее и 1С 8.3.27 x64 с `ibcmd`, `ibsrv`, `dbgs` и тонким клиентом. Укажите путь к установленной платформе и новый короткий каталог стенда. Сборка и каждый замер создают отдельные каталоги. Запустите из корня репозитория в PowerShell.

```powershell
$bin = (Get-Item (Get-Command 1cv8c.exe).Source).DirectoryName
$stand = 'D:\add-cov'
$env:PYTHONUTF8 = '1'
python tools/coverage-ci/install.py "$stand/tools"
if ($LASTEXITCODE) { throw 'Ошибка установки инструментов' }
python tools/coverage-ci/build.py --work "$stand/work" --platform $bin --static "$stand/tools/static/image/bin/lines-to-cover.bat"
if ($LASTEXITCODE) { throw 'Ошибка сборки' }
python tools/coverage-ci/run.py --work "$stand/work" --output "$stand/run" --platform $bin --oscript "$stand/tools/onescript/bin/oscript.exe"
if ($LASTEXITCODE) { throw 'Ошибка выполнения тестов' }
python tools/coverage-ci/report.py --work "$stand/work" --run "$stand/run" --out "$stand/reports"
if ($LASTEXITCODE) { throw 'Ошибка проверки результатов' }
```

`reports` содержит `coverage.md`, `coverage.html`, `lcov.info` и `sonar-coverage.xml`. Для следующего замера на той же сборке укажите новый `--output`. GitHub Actions выполняет ту же последовательность и прикладывает к запуску отчёты, JUnit, исходные замеры отладчика и журналы. [Workflow покрытия](../.github/workflows/line-coverage.yml) · [Архитектура и последующие этапы](line-coverage-plan.md)
