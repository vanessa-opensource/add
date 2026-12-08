# Fixture ADDPlusS3

Только для новой disposable файловой базы. Исходники `cf/` образуют отдельную минимальную конфигурацию без БСП; shared CF не меняется. UUID и имена fixture выделены для ticket04. Основа XML — существующие native metadata templates ADD, готовые EPF донора не используются.

В `cf/` заданы три документа (корректные типы, оба неверных типа, отсутствующие реквизиты), три отчёта (включая `_ДеМоADDPlusS3`), два предопределённых элемента (верный/неверный префикс), шаблон и верная/нарушенная формы. У конфигурации не назначены общие основные формы, поэтому отсутствие назначения в отчёте наблюдаемо.

1. Создать новую файловую базу, загрузить `cf/Configuration.xml` через `/LoadConfigFromFiles <absolute cf directory>`, затем `/UpdateDBCfg`.
2. Собрать native runner/plugins обычным способом проекта. Все исходные XML дополнительных EPF и выходы перечислены в `build-targets.json`. Сборка каждой обработки: `DESIGNER /F <disposable-base> /LoadExternalDataProcessorOrReportFromFiles <absolute source.xml> <absolute output.epf> /Out <build-log>`.
3. Указать `КаталогПроекта` равным корню актуального checkout на runtime-хосте. Все 14 EPF проверок должны лежать в `tests/fixtures/ADDPlusS3/epf/` под native-именами из manifest. Собранный `ADDPlusS3_Поведение.epf` запускать отдельным xUnit-набором.
4. Сохранить JUnit и полный лог. Набор содержит 37 регрессионных сценариев. Он намеренно исполняет вложенные failed/skip примеры и проверяет их ожидаемые статусы; успешный внешний тест означает правильное обнаружение такого результата.

Внешняя граница регрессий: `ЗагрузчикФайла.Загрузить`, `ПолучитьКонтекстПоПути`, `ВыполнитьТестовыйМетодНаКлиенте`. Новая форма создаётся для каждого вложенного исполнения; настройки передаются через штатный плагин. Не вызываются внутренние функции проверок и не анализируются строки их исходников.

Этот fixture предназначен для сценариев без БСП. Для проверки применимых API конкретного релиза БСП требуется отдельный запуск на disposable копии этой конфигурации. Статический анализ не считается сборкой или runtime-доказательством.

Глобальные Vendor-настройки передаются как полный raw JSON с единственным одноимённым корнем. Например, значение `ПолучитьНастройку("КонфигурацияПоставщика")` имеет вид `{"КонфигурацияПоставщика":{"ИмяКонфигурации":"ADDPlusS3","Редакция":"1.0.0.0","Справочники":[]}}`; predefined аналогично с корнем `ПредопределенныеЭлементыПоставщика`. Идентичность находится внутри корня снимка. `Информация` — отдельный ключ выбранного профиля. Плоский глобальный снимок без корня отклоняется; альтернативная схема не поддерживается. Ранее поддержанный per-test filepath остаётся legacy способом загрузки.

Vendor-регрессии используют этот контракт, проверяют ровно один оставшийся объект из пары после исключения и приоритет resolved global над намеренно отсутствующим legacy-файлом. Потребитель префиксов также проверяется через native loader: имя поставщика не попадает в набор новых объектов, новый prefixed объект исполняется на свежей форме.

Проверка старого профиля подсистем использует `ADDPlusS3_Служебная`, куда включён `Справочник.ADDPlusS3_ФормаВерная`: профиль задаёт только прежние Префикс/Подсистема, без нового поля СлужебныеПодсистемы. Отдельно проверяется генерация с пустым default списка.

s3_02 независимо от optional самодиагностики требует внутри корня непустые строковые ИмяКонфигурации/Редакция с совпадением с базой, хотя бы одну явную поддерживаемую коллекцию и массивы непустых строк имён. Неизвестные категории, корни, типы и отсутствующая идентичность дают ошибку профиля. Для частичного снимка обходятся только явно перечисленные категории; отсутствие категории не означает пустой набор имён поставщика для неё.

Оба metadata-потребителя s3_01/s3_03 до использования resolved global проверяют обязательную идентичность, наличие хотя бы одной поддерживаемой категории, массивы и непустые строковые элементы. Эти требования не зависят от optional self-check. Строка вместо массива не превращается в skip. Негативные сценарии выполняют public loader для каждого потребителя. Отдельный positive сценарий обоих потребителей использует временный legacy-файл старого вида без новой identity, подтверждая сохранение прежней filepath-ветки; единая global raw single-root схема при этом не расширяется.

Регрессии вложенных Vendor-путей используют реальные `HTTPService.ADDPlusS3_HTTP` (шаблон/метод GET), `ChartOfAccounts.ADDPlusS3_ПланСчетов` (Валютный/Суммовой), `CalculationRegister.ADDPlusS3_Расчет` (Перерасчет/ИзмерениеПерерасчета). Поддерживающие планы типов выделены namespace ADDPlusS3; существующий документ с верными типами назначен регистратором без изменения проверяемых реквизитов. Шесть новых сценариев проверяют positive и negative public loader→runner результаты, включая отсутствующего родителя при существующем имени метода. HTTP endpoint не публикуется и не вызывается.

План `ADDPlusS3_ВидыРасчета` использует зависимость от базы по периоду регистрации (`OnRegistrationPeriod`), а его список базовых планов содержит этот же план. В регистре `ADDPlusS3_Расчет` включён `BasePeriod`; ведущие данные измерения перерасчёта ссылаются на измерение этого же регистра. Так для проверяемого перерасчёта явно задана поддержка базы без добавления периода действия и графика. Связь перерасчёта с зависимостью от базы описана в [руководстве платформы](https://kb.1ci.com/1C_Enterprise_Platform/Tutorials/Practical_developer_guide_8.3/Lesson_17._Charts_of_calculation_types_and_calculation_registers/Understanding_calculation_registers/Dependency_by_base_period/?language=en). Проверка этой CF на платформе остаётся отдельным обязательным шагом.

Поля HTTPService/Recalculation сверены с primary designer XML fixtures [1c-syntax/mdclasses, pin ea69cc0c](https://github.com/1c-syntax/mdclasses/tree/ea69cc0c076f51a2a6050bbc2171eeeb018ec8be/src/test/resources/ext/designer/mdclasses/src/cf); dimension перерасчёта — с [fixture 3.25](https://github.com/1c-syntax/mdclasses/tree/ea69cc0c076f51a2a6050bbc2171eeeb018ec8be/src/test/resources/ext/designer/mdclasses_3_25/src/cf/CalculationRegisters). Остальные новые metadata объекты основаны на native XML ADD. Это проверка формата исходников; успешная загрузка новой CF платформой и runtime37 требуют отдельного подтверждения.

## Положительные потребители ADDPlusS5

Профили лежат в `profiles/`. `stage5-positive.json` включает семь потребителей; привилегированный режим в нём отбирает префикс `ADDPlusS3_` и поэтому видит документ `ADDPlusS3_ТипыВерные`. `stage5-option.json` — тот же потребитель с префиксом `ADDPlusS5_`: функциональная опция `ADDPlusS5_Опция` и бизнес-процесс `ADDPlusS5_Процесс` (`CreateTaskInPrivilegedMode=true`, задача `ADDPlusS5_Задача`, маршрут `BusinessProcesses/ADDPlusS5_Процесс/Ext/Flowchart.xml`). Оба объекта входят в подсистему `ADDPlusS5_Интерфейс` с `IncludeInCommandInterface=true`. Синонимы — «Процесс» и «Задача».

Команды ниже — Windows PowerShell 5.1 из корня checkout. Это те же аргументы, которыми прошли загрузка `LOAD2_EXIT 0`, запись основания `WRITE_EXIT 0` и `stage6-privileged-option.xml`. `oscript.exe` и `main.os` лежат вне checkout.

```powershell
Set-Location 'C:\Users\aayukhanov\bb-work\add-stage1-live'
$env:RUNNER_DBUSER = 'Admin'
$oscript = 'C:\Users\aayukhanov\AppData\Local\ovm\1.9.1\bin\oscript.exe'
$main = 'C:\Users\aayukhanov\AppData\Local\ovm\1.8.3\lib\vanessa-runner\src\main.os'

& $oscript $main update-dev --src './tests/fixtures/ADDPlusS3/cf' --ibconnection '/F./build/ib-addplus-s3' --db-user Admin --v8version 8.3.27.1786

& $oscript $main run --ibconnection '/F./build/ib-addplus-s3' --db-user Admin --v8version 8.3.27.1786 --ordinaryapp 0 --command 'ADDPlusS5ЗаписатьОснование'

& $oscript $main xunit './tests/smoke/Тесты_ПроверкаПривилегированногоРежимаОбъектов.epf' --ibconnection '/F./build/ib-addplus-s3' --db-user Admin --pathxunit './xddTestRunner.epf' --xddConfig './tests/fixtures/ADDPlusS3/profiles/stage5-option.json' --reportsxunit 'ГенераторОтчетаJUnitXML{build/junit-final/stage6-privileged-option.xml}' --xddExitCodePath 'build/junit-final/stage6-privileged-option-exit.txt' --ordinaryapp 0 --workspace . --nocacheuse --v8version 8.3.27.1786
```

Запись основания выполняется отдельным запуском предприятия до xunit. Профиль бизнес-процесса — `profiles/stage5-option.json`. Остальные потребители того же прогона берут `profiles/stage5-positive.json` и свой EPF из `tests/smoke` тем же вызовом `xunit`.
