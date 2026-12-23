# Внутренние тесты Vanessa-ADD

## GitHub Actions

При изменениях в основной ветке и в pull request из этого репозитория запускается [Vanessa-ADD](https://github.com/vanessa-opensource/add/actions/workflows/1c-pilot.yml). На Windows и Ubuntu тонкий клиент 1С 8.3.27.2170 выполняет [xUnit](xunit/) и [дымовые тесты](smoke/readme.md) на автономном сервере. Обработки с неизменившимися исходниками берутся из кэша.

Откройте **Summary** нужного запуска. В нём есть таблица результатов. HTML-отчёт Allure каждой ОС доступен в артефактах запуска. Артефакты `vanessa-add-windows-pilot-…` и `vanessa-add-ubuntu-pilot-…` содержат пакет, собранные `.epf`, JUnit XML, Allure и журналы. Ошибка теста, пустой отчёт или расхождение числа результатов JUnit и Allure приводят к ошибке задания.

## Подготовка локальной копии

Следующие команды выполняйте из корня репозитория. Для файловых баз нужны установленная платформа 1С с Конфигуратором и клиентом, OneScript и Vanessa Runner в `PATH`. Установите зависимости и подготовьте базы, пользователя `Admin` и общие обработки.

```powershell
opm install vanessa-runner
opm install
oscript tasks/init.os file --v8version 8.3.27.2170
```

Скрипт создаёт `env.json` для локальной платформы и собирает обработки рядом с исходниками. После правок модулей можно пересобрать их командой `oscript tasks/cepf.os`. [Подготовка среды разработки](../.github/CONTRIBUTING.md)

## xUnit и дымовые тесты

Для модульных и дымовых тестов используйте отдельные команды. Каждый набор записывает собственные JUnit XML и результаты Allure.

```powershell
vrunner xunit tests/xunit --settings env.json --reportsxunit "ГенераторОтчетаJUnitXML{build/junit-tdd/junit-tdd.xml};ГенераторОтчетаAllureXMLВерсия2{build/allure-tdd/allure.xml}"
vrunner xunit tests/smoke --settings env.json --xddConfig tools/JSON/xUnitParams-83xdd.json --reportsxunit "ГенераторОтчетаJUnitXML{build/junit-smoke/junit-smoke.xml};ГенераторОтчетаAllureXMLВерсия2{build/allure-smoke/allure.xml}"
```

Для проверки одной обработки передайте путь к её собранному файлу.

```powershell
vrunner xunit "tests/xunit/Core/Тесты_СистемаПлагинов.epf" --settings env.json
```

Дополнительные дымовые проверки ADD Plus находятся в [smoke-add-plus](smoke-add-plus/). Для регрессионных тестов со своей базой и профилем используйте инструкции конкретного набора, например [проверки профилей](add-plus-regression/ADDPlusProfiles/README.md) и [интеграционный тест](add-plus-regression/ADDPlusIntegration/README.md). Для проверки печатных форм УПП в обычном приложении предусмотрен [отдельный набор](smoke-for-ordinary-app/).

## Пакетные xUnit-тесты толстого клиента

В [tests/tests-thick](tests-thick/) находятся шесть сценариев пакетного запуска в обычном приложении. Их можно запустить вручную или на агенте Windows с лицензией 1С, толстым клиентом и графической сессией. Соответствующие сценарии тонкого клиента находятся в [tests/xunit/Core](xunit/Core/Тесты_ЗапускВПакетномРежиме/) и входят в пилот GitHub Actions.

После подготовки локальной копии соберите и запустите обработку отдельным [профилем Vanessa Runner](../tools/JSON/vrunner-thick-client.json).

```powershell
vrunner compileepf --settings tools/JSON/vrunner-thick-client.json
vrunner xunit --settings tools/JSON/vrunner-thick-client.json
```

Профиль собирает обработку в `build/tests-thick` и запускает её через `1cv8` в обычном режиме на базе `build/ibservicexdd` под пользователем `Admin`. JUnit записывается в `build/junit-tdd-ordinaryapp/junit-batch.xml`, результаты Allure в `build/allure-tdd-ordinaryapp`, код выполнения в `build/xdd-thick-exit-code.txt`.

## Сценарии OneScript через 1bdd

В [features/1bdd](../features/1bdd/) четыре файла. Они проверяют запуск xUnit из командной строки, коды возврата, пустой набор, открытие форм и командный интерфейс. Шаги запускают `vrunner` и сверяют его вывод и файлы результата. Для дымовых сценариев нужны подготовленная база `build/ibservicexdd`, собранные обработки в `tests/smoke` и пакет `add`, откуда Runner берёт `$addRoot/xddTestRunner.epf`. Для проверки текущей сборки установите её пакет `.ospx`.

Запуск всех четырёх файлов с отчётом JUnit, одного файла и одного сценария внутри него выполняется так.

```powershell
opm install 1bdd
1bdd exec features/1bdd -junit-out "$PWD/build/1bdd.xml"
1bdd exec "features/1bdd/Запуск тестов.feature"
1bdd exec "features/1bdd/Запуск тестов.feature" -name "Запуск тестирования xunit"
```

Стандартные шаги работы с временными каталогами, командами и файлами поставляются вместе с [1bdd](https://github.com/artbear/1bdd#командная-строка-запуска).

## BDD-сценарии внутри 1С

Для проверки библиотечных шагов и ядра Vanessa-ADD используйте `bddRunner.epf` через команду `vrunner vanessa`. Можно передать каталог или отдельный feature-файл.

```powershell
vrunner vanessa --settings env.json --path features/libraries
vrunner vanessa --settings env.json --path "features/Core/TestClient/HTML-report.feature"
```

Параметры клиента тестирования и пути к отчётам задаёт [профиль BDD](../tools/JSON/VBParams.json). В GitLab команда для библиотек приведена в [задании BDD](../.gitlab-ci.yml).
