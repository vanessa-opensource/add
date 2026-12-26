# Проверки поставки профилей и helper

Согласованный seam — публичные экспортные функции собранного helper, native configpath и xUnit runner. Этот набор находится вне общего рекурсивного `tests/xunit`, который запускает Jenkins. Отдельный явно выбранный запуск использует те же XML/BSL и три сценария; обязательные пути по-прежнему должны быть заданы, ошибки конфигурации не скрываются как skip. Исходные строки BSL не подменяют поведенческую проверку.

`python3 tests/add-plus-regression/ADDPlusProfiles/check_profiles.py` разбирает все поставленные профили/снимки и карту 29/24/5: native-ключи, явное отключение пяти новых, относительные ссылки, одиночные корни, согласованная identity, массивы непустых строк, четыре категории predefined и пути штатной упаковки. Это аудит данных, не второй resolver, не доказательство исполнения native plugin. Первый запуск до поставки профилей дал FileNotFoundError; после создания профилей проверка проходит.

Команды ниже используют **Runner 2.2.2**. Точные прямые команды **Runner 3.0.1**, ограничения штатной упаковки и discovery — в [сверке версий](../../../doc/add-plus-migration/runner-compatibility.md).

## Runtime на новой disposable базе без БСП

Собрать из проверяемого SHA framework/plugins, helper и `Тесты_ADDPlusProfiles.xml`. Для этого набора подходит новая `lib/CF/83xddNoSync`; данные прикладных баз не используются. Минимальная fixture не объявляется проверкой реального релиза БСП/УХ/ЗУП/ERP.

В runtime JSON задать абсолютные пути `ADDPlusProfilesПутьHelper` (собранный EPF) и `ADDPlusProfilesКаталогСнимков` (каталог disposable артефактов). [runtime.json](runtime.json) показывает вариант с `$workspaceRoot` для штатного расположения build. Запустить:

```sh
vrunner xunit <out>/Тесты_ADDPlusProfiles.epf --ibconnection /F<disposable> --pathxunit <out>/xddTestRunner.epf --xddConfig <runtime.json> --v8version <platform> --nocacheuse
```

Ожидаются три passed: реальный снимок метаданных (42 коллекции и identity, имена/пути реквизитов имеющихся справочников), четыре коллекции predefined включая пустые, UTF-8 запись и readback обоих файлов. Третий сценарий сохраняет `smoke-vendor.json` с фактической identity базы и двумя относительными configpath. Затем собрать/использовать принятую самодиагностику ticket02 и выполнить **отдельный штатный запуск**:

```sh
vrunner xunit <out>/Тесты_ПроверкаНастроекADDPlus.epf --ibconnection /F<тот-же-disposable> --pathxunit <out>/xddTestRunner.epf --xddConfig <exportdir>/smoke-vendor.json --v8version <platform> --nocacheuse
```

Самодиагностика должна принять оба файла через native-плагин. Одна лишь запись/readback этого не доказывает. Для негативного контроля на копии экспортного каталога удалить обязательный файл, испортить JSON/корень, identity, тип коллекции/элемента: должен наблюдаться error/failed. Контроли удаления/переименования сохранённого metadata имени находятся в регрессиях S3; изменение свойства при прежнем имени не проверяется снимком.

В изолированном runtime также нужно проверить discovery штатными командами [примера](../../../examples/add-plus/README.md): обычный smoke не содержит ни одного из пяти новых EPF/skip-узлов, отдельный набор обнаруживает все пять. Сборка helper/пакета, round-trip и применение конкретных конфигурационных релизов остаются отдельными gates, пока нет source SHA, команды, платформы и логов результата.


Адресное исправление P1 review: перенос из `tests/xunit` в `tests/add-plus-regression` устраняет безусловное обнаружение exporter штатным Jenkins TDD. Критерий после сборки — общий `vrunner xunit tests/xunit --settings tools/JSON/vrunner.json` не обнаруживает `Тесты_ADDPlusProfiles`; отдельная команда выше по новому пути по-прежнему обнаруживает ровно три сценария и требует обязательные настройки. Это изоляция каталогов, без нового opt-in/fallback в тестовом коде.

Все три XML helper переведены с формата 2.17 на 2.16 с сохранением полного содержимого. Результат структурной сверки — [metadata-compatibility.json](metadata-compatibility.json). На исходниках `96d2d48b` root подтвердил успешную сборку трёх EPF runtime-пакета на 8.3.23.1912; формат helper принят. Round-trip остаётся отдельной проверкой.

Первый exporter runtime дал **2 passed / 1 error**: обе публичные функции и проверки 42 коллекций метаданных, identity и четырёх predefined-коллекций прошли. UTF-8 readback остановился на типе второго параметра `ЧтениеJSON.ОткрытьФайл`. Исправление задаёт строку `"UTF-8"` для `ЧтениеJSON` и `ЗаписьJSON`; `ТекстовыйДокумент.Записать` сохраняет `КодировкаТекста.UTF8`. Все три сценария и assertions сохранены. Для `4f9fed814eafd11b8eca8fb1b0ed890c48b1c43f` root подтвердил **exporter 3 passed и native consuming 1 passed**; шесть негативных контролей отклонены, native round-trip трёх EPF и четырёх BSL подтверждён. Два startup rejection до JUnit учитываются отдельно от четырёх JUnit errors. Дополнительная NoBSP fixture подтвердила три пустые predefined-категории. Общие discovery и packaging gates проверяются на объединённой версии. Строка кодировки для `ЗаписьJSON` также показана в [официальном примере 1С](https://1c-dn.com/blog/methods-of-integration-with-1c-enterprise-applications/).
