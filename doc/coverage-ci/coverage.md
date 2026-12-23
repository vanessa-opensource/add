# Покрытие строк Vanessa-ADD

Выполнено 14444 из 68662 покрываемых строк (21,04 %). Код без попаданий — 54218 строк.

Машина 317WS034, Windows, платформа 1С 8.3.27.1786 x64. Начало прогона 2026-12-01T16:56:01+00:00. Измерены тонкий клиент и автономный сервер 1С.

## Тесты и вклад наборов

| Набор | Тесты | Пройдены | Пропуски | Ошибки | Строки с попаданиями | Покрытие |
|---|---|---|---|---|---|---|
| tests/xunit | 410 | 410 | 0 | 0 | 9448 | 13,76 % |
| tests/smoke | 159 | 139 | 20 | 0 | 8665 | 12,62 % |
| Оба набора | 569 | 549 | 20 | 0 | 14444 | 21,04 % |

Оба набора выполнили 3669 общих строк. Итог учитывает каждую такую строку один раз. Классы, имена, повторения и статусы всех тестов совпали с эталонным JUnit. Числа записей JUnit и Allure совпали.

На управляемой форме xddTestRunner проверены попадания внутри двух обработчиков с явными директивами исполнения. Пропажа клиентского или серверного замера завершает проверку ошибкой.

| Набор | Обработчик | Строка BSL | Выполнения |
|---|---|---|---|
| xunit | ПриСозданииНаСервере | 42 | 7 |
| xunit | ПриОткрытии | 66 | 1 |
| smoke | ПриСозданииНаСервере | 42 | 1 |
| smoke | ПриОткрытии | 66 | 1 |

[Эталонный отчёт Allure для Windows](https://vanessa-opensource.github.io/add/ci/46608997054/1/windows/)

## Покрытие по каталогам

| Исходники | Модули | Строки | Покрыто | Без попаданий | Покрытие |
|---|---|---|---|---|---|
| epf | 14 | 21494 | 1633 | 19861 | 7,60 % |
| plugins | 84 | 17978 | 8185 | 9793 | 45,53 % |
| features/libraries | 67 | 9460 | 0 | 9460 | 0,00 % |
| tests/smoke | 80 | 12801 | 4626 | 8175 | 36,14 % |
| tests/smoke-add-plus | 8 | 658 | 0 | 658 | 0,00 % |
| tools/epf | 9 | 1127 | 0 | 1127 | 0,00 % |
| tools/add-plus | 2 | 271 | 0 | 271 | 0,00 % |
| lib/featurereader | 1 | 3566 | 0 | 3566 | 0,00 % |
| lib/video | 1 | 1307 | 0 | 1307 | 0,00 % |
| Всего | 266 | 68662 | 14444 | 54218 | 21,04 % |

## Как считали

В сборке 121 EPF и ERF. В продуктовую область вошли 266 BSL-модулей поставки, из них 49 без покрываемых строк. Сюда входят поставляемые дымовые проверки. Фикстуры, тестовая конфигурация, тесты фреймворка и features/libraries/VB исключены.

Lines_to_cover_1c 0.1.0 определяет покрываемые строки по исходному BSL, включая модули без попаданий. CoverageBSL 0.5.0 записывает исполнения через HTTP-отладчик 1С. Замеры сопоставлены с BSL по UUID объекта и свойства модуля. Совпадающие UUID разделены в копии XML перед сборкой. SHA-256 исходных BSL проверены.

Git HEAD рабочей копии при сборке — b390d367dfb4e96e0d131ad146223cd0edf3d26e. Контрольная сумма путей и SHA-256 измеренных BSL — 0bdc99284be2a0ec36484fa1d4b46922ee48b142e6b340945eb0fcad69245464.

Продуктовые BSL побайтово совпали с рабочей копией коммита a573e4594e9248a1187b502e5172d25ada124eaf. Git подтвердил чистое состояние продуктовых каталогов.

Для SonarQube передайте sonar-coverage.xml через sonar.coverageReportPaths. Для VS Code откройте корень репозитория и загрузите lcov.info в Coverage Gutters. Пути в обоих файлах заданы относительно корня репозитория.

## Штатные пропуски

| Набор | Группа | Тест | Число |
|---|---|---|---|
| smoke | Проведение и проверка движений до и после - <Admin> | Нет подходящих тестовых данных с учётом настроек и исключений - <Admin> | 1 |
| smoke | Пропуск проверки - <Admin> | Проверка выключена настройкой Используется - <Admin> | 5 |
| smoke | Пропуск проверки - <Admin> | Тест отключен или отсутствуют подходящие данные - <Admin> | 12 |
| smoke | УпрФорма # Smoke_InputBasedOn - <Admin> | Нет данных для ввода на основании с учётом исключений - <Admin> | 1 |
| smoke | Формирование печатных форм - <Admin> | В конфигурации нет необязательного модуля УправлениеПечатью (БСП) - <Admin> | 1 |

## Покрытие по исходным файлам

| BSL-модуль | Строки | xUnit | Smoke | Объединение | Покрытие |
|---|---|---|---|---|---|
| epf/bddRunner/bddRunner/Ext/ObjectModule.bsl | 1538 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/ВыборИзвестногоШага/Ext/Form/Module.bsl | 442 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/ВыборИзвестногоШагаОФ/Ext/Form/Module.bsl | 203 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/ДеталиОшибки/Ext/Form/Module.bsl | 19 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/ЗаписьJSON/Ext/Form/Module.bsl | 76 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/ИсследовательФормы/Ext/Form/Module.bsl | 494 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/МодульАсинк/Ext/Form/Module.bsl | 359 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/РедактированиеТаблицы/Ext/Form/Module.bsl | 111 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/УправляемаяФорма/Ext/Form/Module.bsl | 12580 | 0 | 0 | 0 | 0,00 % |
| epf/bddRunner/bddRunner/Forms/Форма/Ext/Form/Module.bsl | 2298 | 0 | 0 | 0 | 0,00 % |
| epf/xddTestRunner/xddTestRunner/Ext/ObjectModule.bsl | 797 | 578 | 349 | 607 | 76,16 % |
| epf/xddTestRunner/xddTestRunner/Forms/МодульАсинк/Ext/Form/Module.bsl | 389 | 19 | 15 | 19 | 4,88 % |
| epf/xddTestRunner/xddTestRunner/Forms/УправляемаяФорма/Ext/Form/Module.bsl | 1743 | 972 | 939 | 1007 | 57,77 % |
| epf/xddTestRunner/xddTestRunner/Forms/Форма/Ext/Form/Module.bsl | 445 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Smoke/Smoke_InputBasedOn/Smoke_InputBasedOn/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/Smoke/Smoke_InputBasedOn/Smoke_InputBasedOn/Forms/Форма/Ext/Form/Module.bsl | 181 | 0 | 0 | 0 | 0,00 % |
| features/libraries/TestClients/step_definitions/many_test_clients_one_scenario/many_test_clients_one_scenario/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/TestClients/step_definitions/many_test_clients_one_scenario/many_test_clients_one_scenario/Forms/Форма/Ext/Form/Module.bsl | 63 | 0 | 0 | 0 | 0,00 % |
| features/libraries/TestClients/step_definitions/РаботаСTestClient/РаботаСTestClient/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/TestClients/step_definitions/РаботаСTestClient/РаботаСTestClient/Forms/Форма/Ext/Form/Module.bsl | 482 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/Гиперссылки/Гиперссылки/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/UITestRunner/step_definitions/Гиперссылки/Гиперссылки/Forms/Форма/Ext/Form/Module.bsl | 23 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/ОткрытьTestClient/ОткрытьTestClient/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/UITestRunner/step_definitions/ОткрытьTestClient/ОткрытьTestClient/Forms/Форма/Ext/Form/Module.bsl | 125 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/ПодключениеНесколькихКлиентовТестированияБиблиотека/ПодключениеНесколькихКлиентовТестированияБиблиотека/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/UITestRunner/step_definitions/ПодключениеНесколькихКлиентовТестированияБиблиотека/ПодключениеНесколькихКлиентовТестированияБиблиотека/Forms/Форма/Ext/Form/Module.bsl | 36 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/ПроверкаЗначенияМакета/ПроверкаЗначенияМакета/Forms/Форма/Ext/Form/Module.bsl | 64 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/ПроверкаИсключенияШага/ПроверкаИсключенияШага/Forms/Форма/Ext/Form/Module.bsl | 25 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/РаботаСИнтерфейсом/РаботаСИнтерфейсом/Ext/ObjectModule.bsl | 4 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/РаботаСИнтерфейсом/РаботаСИнтерфейсом/Forms/Форма/Ext/Form/Module.bsl | 5021 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/РаботаСИнтерфейсомДополнительный/РаботаСИнтерфейсомДополнительный/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/UITestRunner/step_definitions/РаботаСИнтерфейсомДополнительный/РаботаСИнтерфейсомДополнительный/Forms/Форма/Ext/Form/Module.bsl | 192 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/РаботаСОкномСообщений/РаботаСОкномСообщений/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/UITestRunner/step_definitions/РаботаСОкномСообщений/РаботаСОкномСообщений/Forms/Форма/Ext/Form/Module.bsl | 76 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/РаботаСТаблицами/РаботаСТаблицами/Forms/Форма/Ext/Form/Module.bsl | 107 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/СохранитьМакетИзОбработкиВФайл/СохранитьМакетИзОбработкиВФайл/Forms/Форма/Ext/Form/Module.bsl | 15 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/ФильтрФормыСписка/ФильтрФормыСписка/Forms/Форма/Ext/Form/Module.bsl | 23 | 0 | 0 | 0 | 0,00 % |
| features/libraries/UITestRunner/step_definitions/ФильтрФормыСпискаЭкспорт/ФильтрФормыСпискаЭкспорт/Forms/Форма/Ext/Form/Module.bsl | 58 | 0 | 0 | 0 | 0,00 % |
| features/libraries/manually/step_definitions/setlabelsallure/setlabelsallure/Forms/Форма/Ext/Form/Module.bsl | 47 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Автоинструкции/step_definitions/ВыводТекста/ВыводТекста/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/Автоинструкции/step_definitions/ВыводТекста/ВыводТекста/Forms/Форма/Ext/Form/Module.bsl | 17 | 0 | 0 | 0 | 0,00 % |
| features/libraries/ВстроенныйЯзык/ВстроенныйЯзык/ВстроенныйЯзык/Ext/ObjectModule.bsl | 16 | 0 | 0 | 0 | 0,00 % |
| features/libraries/ВстроенныйЯзык/ВстроенныйЯзык/ВстроенныйЯзык/Forms/Форма/Ext/Form/Module.bsl | 56 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Данные/step_definitions/ЗапросыКБД/ЗапросыКБД/Forms/Форма/Ext/Form/Module.bsl | 128 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Данные/step_definitions/ИнформаторШаги/ИнформаторШаги/Ext/ObjectModule.bsl | 7 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Данные/step_definitions/ИнформаторШаги/ИнформаторШаги/Forms/Форма/Ext/Form/Module.bsl | 24 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Данные/step_definitions/Регламентные_задания/Регламентные_задания/Forms/Форма/Ext/Form/Module.bsl | 207 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Макеты/step_definitions/Load1000ItemsfromMxl/Load1000ItemsfromMxl/Ext/ObjectModule.bsl | 36 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Макеты/step_definitions/Load1000ItemsfromMxl/Load1000ItemsfromMxl/Forms/Форма/Ext/Form/Module.bsl | 33 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Макеты/step_definitions/СозданиеFixturesПоМакетуОбработкиФичи/СозданиеFixturesПоМакетуОбработкиФичи/Ext/ObjectModule.bsl | 30 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Макеты/step_definitions/СозданиеFixturesПоМакетуОбработкиФичи/СозданиеFixturesПоМакетуОбработкиФичи/Forms/Форма/Ext/Form/Module.bsl | 63 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Макеты/step_definitions/СозданиеДокументовСДвижениями/СозданиеДокументовСДвижениями/Forms/Форма/Ext/Form/Module.bsl | 109 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Макеты/step_definitions/СозданиеЗаписейРС/СозданиеЗаписейРС/Ext/ObjectModule.bsl | 59 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Макеты/step_definitions/СозданиеЗаписейРС/СозданиеЗаписейРС/Forms/Форма/Ext/Form/Module.bsl | 63 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Макеты/step_definitions/УстановкаСистемныхПараметров/УстановкаСистемныхПараметров/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/Макеты/step_definitions/УстановкаСистемныхПараметров/УстановкаСистемныхПараметров/Forms/Форма/Ext/Form/Module.bsl | 30 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Нумерация/step_definitions/Обновление_нумерации_объектов/Обновление_нумерации_объектов/Forms/Форма/Ext/Form/Module.bsl | 23 | 0 | 0 | 0 | 0,00 % |
| features/libraries/ОбычныеФормы/step_definitions/КнопкаНажималкаОбычныйИнтерфейс/КнопкаНажималкаОбычныйИнтерфейс/Ext/ObjectModule.bsl | 110 | 0 | 0 | 0 | 0,00 % |
| features/libraries/ПакетныйРежим/ПакетныйРежим/Forms/Форма/Ext/Form/Module.bsl | 38 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Пауза/step_definitions/СделатьПаузу/СделатьПаузу/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/Пауза/step_definitions/СделатьПаузу/СделатьПаузу/Forms/Форма/Ext/Form/Module.bsl | 35 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Пауза/step_definitions/СделатьПаузуОФ/СделатьПаузуОФ/Ext/ObjectModule.bsl | 14 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Пауза/step_definitions/СделатьПаузуОФ/СделатьПаузуОФ/Forms/ФормаТаймера/Ext/Form/Module.bsl | 15 | 0 | 0 | 0 | 0,00 % |
| features/libraries/ПеременныеОкружения/step_definitions/ПеременныеОкружения/Переменные_окружения/Forms/Форма/Ext/Form/Module.bsl | 28 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Плагины/step_definitions/Фича_ИнтернетПочта/Фича_ИнтернетПочта/Forms/Форма/Ext/Form/Module.bsl | 267 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Плагины/step_definitions/Фича_Работа_с_FakeSMTPServer/Фича_Работа_с_FakeSMTPServer/Forms/Форма/Ext/Form/Module.bsl | 177 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Плагины/step_definitions/Фича_РегулярныеВыражения/Фича_РегулярныеВыражения/Ext/ObjectModule.bsl | 62 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Плагины/step_definitions/Фича_РегулярныеВыражения/Фича_РегулярныеВыражения/Forms/Форма/Ext/Form/Module.bsl | 126 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Плагины/step_definitions/Фича_УправлениеПриложениями/Фича_УправлениеПриложениями/Ext/ObjectModule.bsl | 30 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Плагины/step_definitions/Фича_УправлениеПриложениями/Фича_УправлениеПриложениями/Forms/Форма/Ext/Form/Module.bsl | 33 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Роли/step_definitions/ДоступнстьРоли/ДоступнстьРоли/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| features/libraries/Роли/step_definitions/ДоступнстьРоли/ДоступнстьРоли/Forms/Форма/Ext/Form/Module.bsl | 16 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Условие/step_definitions/Условие/Условие/Ext/ObjectModule.bsl | 17 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Условие/step_definitions/Условие/Условие/Forms/Форма/Ext/Form/Module.bsl | 367 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Файлы/step_definitions/Доступ_к_каталогу_проекта/Доступ_к_каталогу_проекта/Forms/Форма/Ext/Form/Module.bsl | 14 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Файлы/step_definitions/Файловые_операции/Файловые_операции/Forms/Форма/Ext/Form/Module.bsl | 364 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Формы/step_definitions/ОткрытьФормуОбъектаЗагруженногоИзМакета/ОткрытьФормуОбъектаЗагруженногоИзМакета/Forms/Форма/Ext/Form/Module.bsl | 25 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Формы/ОткрытьФормуЧерезКоманду/ОткрытьФормуЧерезКоманду/Forms/Форма/Ext/Form/Module.bsl | 43 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Цикл/step_definitions/ПереборМассива/ПереборМассива/Forms/Форма/Ext/Form/Module.bsl | 121 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Цикл/step_definitions/Цикл/Цикл/Ext/ObjectModule.bsl | 25 | 0 | 0 | 0 | 0,00 % |
| features/libraries/Цикл/step_definitions/Цикл/Цикл/Forms/Форма/Ext/Form/Module.bsl | 90 | 0 | 0 | 0 | 0,00 % |
| lib/featurereader/vbFeatureReader/vbFeatureReader/Ext/ObjectModule.bsl | 3566 | 0 | 0 | 0 | 0,00 % |
| lib/video/РаботаСВидео/РаботаСВидео/Forms/Форма/Ext/Form/Module.bsl | 1307 | 0 | 0 | 0 | 0,00 % |
| plugins/LoadSettings/LoadSettings/Ext/ObjectModule.bsl | 7 | 7 | 7 | 7 | 100,00 % |
| plugins/LoadSettings/LoadSettings/Forms/Форма/Ext/Form/Module.bsl | 996 | 0 | 0 | 0 | 0,00 % |
| plugins/Аллюр2Отчет/Аллюр2Отчет/Ext/ObjectModule.bsl | 418 | 9 | 9 | 9 | 2,15 % |
| plugins/Аллюр2Отчет/Аллюр2Отчет/Forms/Форма/Ext/Form/Module.bsl | 67 | 0 | 0 | 0 | 0,00 % |
| plugins/БазовыеУтверждения/БазовыеУтверждения/Ext/ObjectModule.bsl | 263 | 86 | 12 | 86 | 32,70 % |
| plugins/БазовыеУтверждения/БазовыеУтверждения/Forms/Форма/Ext/Form/Module.bsl | 225 | 47 | 22 | 50 | 22,22 % |
| plugins/ВременныеФайлы/ВременныеФайлы/Ext/ObjectModule.bsl | 45 | 8 | 8 | 8 | 17,78 % |
| plugins/ВременныеФайлы/ВременныеФайлы/Forms/Форма/Ext/Form/Module.bsl | 9 | 0 | 0 | 0 | 0,00 % |
| plugins/ВыводВЛогФайл/ВыводВЛогФайл/Ext/ObjectModule.bsl | 32 | 11 | 9 | 11 | 34,38 % |
| plugins/ВыводВЛогФайл/ВыводВЛогФайл/Forms/Форма/Ext/Form/Module.bsl | 33 | 22 | 22 | 22 | 66,67 % |
| plugins/ГенераторОтчетаAllureXML/ГенераторОтчетаAllureXML/Ext/ObjectModule.bsl | 189 | 164 | 8 | 164 | 86,77 % |
| plugins/ГенераторОтчетаAllureXML/ГенераторОтчетаAllureXML/Forms/Форма/Ext/Form/Module.bsl | 84 | 11 | 0 | 11 | 13,10 % |
| plugins/ГенераторОтчетаAllureXMLВерсия2/ГенераторОтчетаAllureXMLВерсия2/Ext/ObjectModule.bsl | 183 | 176 | 146 | 176 | 96,17 % |
| plugins/ГенераторОтчетаAllureXMLВерсия2/ГенераторОтчетаAllureXMLВерсия2/Forms/Форма/Ext/Form/Module.bsl | 90 | 81 | 81 | 81 | 90,00 % |
| plugins/ГенераторОтчетаGenericExecution/ГенераторОтчетаGenericExecution/Ext/ObjectModule.bsl | 10 | 10 | 10 | 10 | 100,00 % |
| plugins/ГенераторОтчетаGenericExecution/ГенераторОтчетаGenericExecution/Forms/Форма/Ext/Form/Module.bsl | 101 | 0 | 0 | 0 | 0,00 % |
| plugins/ГенераторОтчетаJSON/ГенераторОтчетаJSON/Ext/ObjectModule.bsl | 44 | 9 | 9 | 9 | 20,45 % |
| plugins/ГенераторОтчетаJSON/ГенераторОтчетаJSON/Forms/Форма/Ext/Form/Module.bsl | 52 | 0 | 0 | 0 | 0,00 % |
| plugins/ГенераторОтчетаJUnitXML/ГенераторОтчетаJUnitXML/Ext/ObjectModule.bsl | 125 | 103 | 73 | 103 | 82,40 % |
| plugins/ГенераторОтчетаJUnitXML/ГенераторОтчетаJUnitXML/Forms/Форма/Ext/Form/Module.bsl | 52 | 30 | 30 | 30 | 57,69 % |
| plugins/ГенераторОтчетаJUnitXML_TFS/ГенераторОтчетаJUnitXML_TFS/Ext/ObjectModule.bsl | 86 | 81 | 7 | 81 | 94,19 % |
| plugins/ГенераторОтчетаJUnitXML_TFS/ГенераторОтчетаJUnitXML_TFS/Forms/Форма/Ext/Form/Module.bsl | 20 | 0 | 0 | 0 | 0,00 % |
| plugins/ГенераторОтчетаMXL/ГенераторОтчетаMXL/Ext/ObjectModule.bsl | 77 | 47 | 7 | 47 | 61,04 % |
| plugins/ГенераторОтчетаMXL/ГенераторОтчетаMXL/Forms/Форма/Ext/Form/Module.bsl | 46 | 0 | 0 | 0 | 0,00 % |
| plugins/ГенерацияКодаВозврата/ГенерацияКодаВозврата/Ext/ObjectModule.bsl | 33 | 7 | 7 | 7 | 21,21 % |
| plugins/ГенерацияКодаВозврата/ГенерацияКодаВозврата/Forms/Форма/Ext/Form/Module.bsl | 33 | 18 | 18 | 18 | 54,55 % |
| plugins/Данные/Данные/Ext/ObjectModule.bsl | 397 | 328 | 9 | 328 | 82,62 % |
| plugins/Данные/Данные/Forms/Форма/Ext/Form/Module.bsl | 7 | 0 | 0 | 0 | 0,00 % |
| plugins/ДвиженияДокумента/ДвиженияДокумента/Ext/ObjectModule.bsl | 266 | 227 | 7 | 227 | 85,34 % |
| plugins/ДвиженияДокумента/ДвиженияДокумента/Forms/Форма/Ext/Form/Module.bsl | 7 | 0 | 0 | 0 | 0,00 % |
| plugins/ЗагрузчикИзПодсистемКонфигурации/ЗагрузчикИзПодсистемКонфигурации/Ext/ObjectModule.bsl | 241 | 162 | 15 | 162 | 67,22 % |
| plugins/ЗагрузчикИзПодсистемКонфигурации/ЗагрузчикИзПодсистемКонфигурации/Forms/УправляемаяФорма/Ext/Form/Module.bsl | 262 | 205 | 0 | 205 | 78,24 % |
| plugins/ЗагрузчикИзПодсистемКонфигурации/ЗагрузчикИзПодсистемКонфигурации/Forms/ФормаВыбораПодсистемУФ/Ext/Form/Module.bsl | 12 | 0 | 0 | 0 | 0,00 % |
| plugins/ЗагрузчикИзПодсистемКонфигурации/ЗагрузчикИзПодсистемКонфигурации/Forms/ФормаВыбораПодсистемы/Ext/Form/Module.bsl | 12 | 0 | 0 | 0 | 0,00 % |
| plugins/ЗагрузчикКаталога/ЗагрузчикКаталога/Ext/ObjectModule.bsl | 56 | 40 | 7 | 40 | 71,43 % |
| plugins/ЗагрузчикКаталога/ЗагрузчикКаталога/Forms/Форма/Ext/Form/Module.bsl | 120 | 60 | 53 | 60 | 50,00 % |
| plugins/ЗагрузчикПользовательскихНастроек/ЗагрузчикПользовательскихНастроек/Ext/ObjectModule.bsl | 7 | 7 | 7 | 7 | 100,00 % |
| plugins/ЗагрузчикПользовательскихНастроек/ЗагрузчикПользовательскихНастроек/Forms/Форма/Ext/Form/Module.bsl | 156 | 0 | 0 | 0 | 0,00 % |
| plugins/ЗагрузчикРасширения/ЗагрузчикРасширения/Ext/ObjectModule.bsl | 219 | 18 | 18 | 18 | 8,22 % |
| plugins/ЗагрузчикРасширения/ЗагрузчикРасширения/Forms/Форма/Ext/Form/Module.bsl | 202 | 0 | 0 | 0 | 0,00 % |
| plugins/ЗагрузчикФайла/ЗагрузчикФайла/Ext/ObjectModule.bsl | 250 | 200 | 145 | 204 | 81,60 % |
| plugins/ЗагрузчикФайла/ЗагрузчикФайла/Forms/Форма/Ext/Form/Module.bsl | 360 | 285 | 247 | 293 | 81,39 % |
| plugins/ЗапросыИзБД/ЗапросыИзБД/Ext/ObjectModule.bsl | 178 | 23 | 11 | 27 | 15,17 % |
| plugins/ЗапросыИзБД/ЗапросыИзБД/Forms/Форма/Ext/Form/Module.bsl | 14 | 0 | 0 | 0 | 0,00 % |
| plugins/ЗапускТестовДляПользователей/ЗапускТестовДляПользователей/Ext/ObjectModule.bsl | 174 | 8 | 8 | 8 | 4,60 % |
| plugins/ЗапускТестовДляПользователей/ЗапускТестовДляПользователей/Forms/Форма/Ext/Form/Module.bsl | 8 | 0 | 0 | 0 | 0,00 % |
| plugins/Информатор/Информатор/Ext/ObjectModule.bsl | 7 | 7 | 7 | 7 | 100,00 % |
| plugins/Информатор/Информатор/Forms/Форма/Ext/Form/Module.bsl | 115 | 93 | 93 | 93 | 80,87 % |
| plugins/ИтераторМетаданных/ИтераторМетаданных/Ext/ObjectModule.bsl | 190 | 175 | 144 | 177 | 93,16 % |
| plugins/ИтераторМетаданных/ИтераторМетаданных/Forms/Форма/Ext/Form/Module.bsl | 7 | 0 | 0 | 0 | 0,00 % |
| plugins/КомандныйФайл/КомандныйФайл/Ext/ObjectModule.bsl | 34 | 7 | 7 | 7 | 20,59 % |
| plugins/КомандныйФайл/КомандныйФайл/Forms/Форма/Ext/Form/Module.bsl | 34 | 0 | 0 | 0 | 0,00 % |
| plugins/Настройки/Настройки/Ext/ObjectModule.bsl | 291 | 146 | 65 | 146 | 50,17 % |
| plugins/Настройки/Настройки/Forms/Форма/Ext/Form/Module.bsl | 314 | 233 | 197 | 249 | 79,30 % |
| plugins/ПарсерКоманднойСтроки/ПарсерКоманднойСтроки/Ext/ObjectModule.bsl | 126 | 125 | 125 | 125 | 99,21 % |
| plugins/ПарсерКоманднойСтроки/ПарсерКоманднойСтроки/Forms/Форма/Ext/Form/Module.bsl | 12 | 7 | 7 | 7 | 58,33 % |
| plugins/ПеременныеОкружения/ПеременныеОкружения/Ext/ObjectModule.bsl | 7 | 7 | 7 | 7 | 100,00 % |
| plugins/ПеременныеОкружения/ПеременныеОкружения/Forms/Форма/Ext/Form/Module.bsl | 60 | 37 | 0 | 37 | 61,67 % |
| plugins/Пользователи/Пользователи/Ext/ObjectModule.bsl | 12 | 7 | 7 | 7 | 58,33 % |
| plugins/Пользователи/Пользователи/Forms/Форма/Ext/Form/Module.bsl | 8 | 0 | 0 | 0 | 0,00 % |
| plugins/ПостроительДереваТестов/ПостроительДереваТестов/Ext/ObjectModule.bsl | 54 | 54 | 54 | 54 | 100,00 % |
| plugins/ПостроительДереваТестов/ПостроительДереваТестов/Forms/Форма/Ext/Form/Module.bsl | 34 | 27 | 27 | 27 | 79,41 % |
| plugins/ПроверкаОрфографии/ПроверкаОрфографии/Ext/ObjectModule.bsl | 7 | 7 | 7 | 7 | 100,00 % |
| plugins/ПроверкаОрфографии/ПроверкаОрфографии/Forms/Форма/Ext/Form/Module.bsl | 216 | 147 | 0 | 147 | 68,06 % |
| plugins/РегулярныеВыражения/РегулярныеВыражения/Ext/ObjectModule.bsl | 97 | 9 | 75 | 75 | 77,32 % |
| plugins/РегулярныеВыражения/РегулярныеВыражения/Forms/Форма/Ext/Form/Module.bsl | 89 | 60 | 60 | 60 | 67,42 % |
| plugins/СериализаторMXL/СериализаторMXL/Ext/ObjectModule.bsl | 4248 | 2176 | 51 | 2176 | 51,22 % |
| plugins/СериализаторMXL/СериализаторMXL/Forms/УправляемаяФорма/Ext/Form/Module.bsl | 744 | 73 | 0 | 73 | 9,81 % |
| plugins/СериализаторMXL/СериализаторMXL/Forms/Форма/Ext/Form/Module.bsl | 205 | 0 | 0 | 0 | 0,00 % |
| plugins/СериализаторMXL/СериализаторMXL/Forms/ФормаСтруктурыПодчиненности/Ext/Form/Module.bsl | 585 | 0 | 0 | 0 | 0,00 % |
| plugins/СериализаторMXL/СериализаторMXL/Forms/ФормаСтруктурыСсылокОбъекта/Ext/Form/Module.bsl | 198 | 0 | 0 | 0 | 0,00 % |
| plugins/СериализаторMXL/СериализаторMXL/Forms/ФормаУстановкиПодчиненныхРегистраторовПоДереву/Ext/Form/Module.bsl | 124 | 0 | 0 | 0 | 0,00 % |
| plugins/СтроковыеУтилиты/СтроковыеУтилиты/Ext/ObjectModule.bsl | 640 | 480 | 31 | 480 | 75,00 % |
| plugins/СтроковыеУтилиты/СтроковыеУтилиты/Forms/Форма/Ext/Form/Module.bsl | 680 | 542 | 62 | 542 | 79,71 % |
| plugins/ТестКлиенты/ТестКлиенты/Ext/ObjectModule.bsl | 8 | 8 | 8 | 8 | 100,00 % |
| plugins/ТестКлиенты/ТестКлиенты/Forms/Форма/Ext/Form/Module.bsl | 1019 | 346 | 549 | 549 | 53,88 % |
| plugins/УправлениеПриложениями/УправлениеПриложениями/Ext/ObjectModule.bsl | 264 | 8 | 8 | 8 | 3,03 % |
| plugins/УправлениеПриложениями/УправлениеПриложениями/Forms/Форма/Ext/Form/Module.bsl | 275 | 36 | 36 | 36 | 13,09 % |
| plugins/УтвержденияBDD/УтвержденияBDD/Ext/ObjectModule.bsl | 262 | 174 | 32 | 174 | 66,41 % |
| plugins/УтвержденияBDD/УтвержденияBDD/Forms/Форма/Ext/Form/Module.bsl | 238 | 143 | 21 | 143 | 60,08 % |
| plugins/УтвержденияПроверкаТаблиц/УтвержденияПроверкаТаблиц/Ext/ObjectModule.bsl | 288 | 217 | 14 | 217 | 75,35 % |
| plugins/УтвержденияПроверкаТаблиц/УтвержденияПроверкаТаблиц/Forms/Форма/Ext/Form/Module.bsl | 13 | 8 | 0 | 8 | 61,54 % |
| plugins/Файлы/Файлы/Ext/ObjectModule.bsl | 93 | 8 | 8 | 8 | 8,60 % |
| plugins/Файлы/Файлы/Forms/Форма/Ext/Form/Module.bsl | 112 | 22 | 22 | 22 | 19,64 % |
| tests/smoke-add-plus/Тесты_ПроверкаНастроекADDPlus/Тесты_ПроверкаНастроекADDPlus/Ext/ObjectModule.bsl | 97 | 0 | 0 | 0 | 0,00 % |
| tests/smoke-add-plus/Тесты_ПроверкаПрефиксаПредопределенныхЭлементов/Тесты_ПроверкаПрефиксаПредопределенныхЭлементов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke-add-plus/Тесты_ПроверкаПрефиксаПредопределенныхЭлементов/Тесты_ПроверкаПрефиксаПредопределенныхЭлементов/Forms/Форма/Ext/Form/Module.bsl | 161 | 0 | 0 | 0 | 0,00 % |
| tests/smoke-add-plus/Тесты_ПроверкаПринадлежностиРолиПрофилю/Тесты_ПроверкаПринадлежностиРолиПрофилю/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke-add-plus/Тесты_ПроверкаПринадлежностиРолиПрофилю/Тесты_ПроверкаПринадлежностиРолиПрофилю/Forms/Форма/Ext/Form/Module.bsl | 168 | 0 | 0 | 0 | 0,00 % |
| tests/smoke-add-plus/Тесты_ПроверкаСортировкиОбъектов/Тесты_ПроверкаСортировкиОбъектов/Ext/ObjectModule.bsl | 91 | 0 | 0 | 0 | 0,00 % |
| tests/smoke-add-plus/Тесты_ПроверкаФормНовыхОбъектовПоШаблону/Тесты_ПроверкаФормНовыхОбъектовПоШаблону/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke-add-plus/Тесты_ПроверкаФормНовыхОбъектовПоШаблону/Тесты_ПроверкаФормНовыхОбъектовПоШаблону/Forms/Форма/Ext/Form/Module.bsl | 141 | 0 | 0 | 0 | 0,00 % |
| tests/smoke/Smoke_InputBasedOn/Smoke_InputBasedOn/Ext/ObjectModule.bsl | 12 | 0 | 10 | 10 | 83,33 % |
| tests/smoke/Smoke_InputBasedOn/Smoke_InputBasedOn/Forms/Форма/Ext/Form/Module.bsl | 323 | 0 | 99 | 99 | 30,65 % |
| tests/smoke/Tests_SmokeCommonModules/Tests_SmokeCommonModules/Ext/ObjectModule.bsl | 376 | 0 | 90 | 90 | 23,94 % |
| tests/smoke/Tests_SmokeCommonModules/Tests_SmokeCommonModules/Forms/Form/Ext/Form/Module.bsl | 298 | 0 | 185 | 185 | 62,08 % |
| tests/smoke/ПроверкаРежимаБлокировки/ПроверкаРежимаБлокировки/Ext/ObjectModule.bsl | 121 | 0 | 3 | 3 | 2,48 % |
| tests/smoke/ПроверкаЧтенияНеАдминистраторами/ПроверкаЧтенияНеАдминистраторами/Ext/ObjectModule.bsl | 190 | 0 | 136 | 136 | 71,58 % |
| tests/smoke/Тесты_ЕстьПравоНаЧтениеПерекрывающееПравоRLS/Тесты_ЕстьПравоНаЧтениеПерекрывающееПравоRLS/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ЕстьПравоНаЧтениеПерекрывающееПравоRLS/Тесты_ЕстьПравоНаЧтениеПерекрывающееПравоRLS/Forms/Форма/Ext/Form/Module.bsl | 364 | 0 | 43 | 43 | 11,81 % |
| tests/smoke/Тесты_ПереходНаУправляемыеФормы/Тесты_ПереходНаУправляемыеФормы/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПереходНаУправляемыеФормы/Тесты_ПереходНаУправляемыеФормы/Forms/Форма/Ext/Form/Module.bsl | 191 | 0 | 61 | 61 | 31,94 % |
| tests/smoke/Тесты_ПроверкаАвтоРегистрацииПлановОбмена/Тесты_ПроверкаАвтоРегистрацииПлановОбмена/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаАвтоРегистрацииПлановОбмена/Тесты_ПроверкаАвтоРегистрацииПлановОбмена/Forms/Форма/Ext/Form/Module.bsl | 151 | 0 | 59 | 59 | 39,07 % |
| tests/smoke/Тесты_ПроверкаВключенияОбъектовВКомандныйИнтерфейс/Тесты_ПроверкаВключенияОбъектовВКомандныйИнтерфейс/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаВключенияОбъектовВКомандныйИнтерфейс/Тесты_ПроверкаВключенияОбъектовВКомандныйИнтерфейс/Forms/Форма/Ext/Form/Module.bsl | 262 | 0 | 79 | 79 | 30,15 % |
| tests/smoke/Тесты_ПроверкаВключенияОбъектовСПрефиксомВПодсистему/Тесты_ПроверкаВключенияОбъектовСПрефиксомВПодсистему/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаВключенияОбъектовСПрефиксомВПодсистему/Тесты_ПроверкаВключенияОбъектовСПрефиксомВПодсистему/Forms/Форма/Ext/Form/Module.bsl | 241 | 0 | 65 | 65 | 26,97 % |
| tests/smoke/Тесты_ПроверкаИндексированияУстаревшихОбъектовМетаданных/Тесты_ПроверкаИндексированияУстаревшихОбъектовМетаданных/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаИндексированияУстаревшихОбъектовМетаданных/Тесты_ПроверкаИндексированияУстаревшихОбъектовМетаданных/Forms/Форма/Ext/Form/Module.bsl | 242 | 0 | 57 | 57 | 23,55 % |
| tests/smoke/Тесты_ПроверкаКаноничностиПрефиксаОбъектовСвойств/Тесты_ПроверкаКаноничностиПрефиксаОбъектовСвойств/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаКаноничностиПрефиксаОбъектовСвойств/Тесты_ПроверкаКаноничностиПрефиксаОбъектовСвойств/Forms/Форма/Ext/Form/Module.bsl | 261 | 0 | 52 | 52 | 19,92 % |
| tests/smoke/Тесты_ПроверкаМакетовСКДВнешнихОтчетовОбработок/Тесты_ПроверкаМакетовСКДВнешнихОтчетовОбработок/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаМакетовСКДВнешнихОтчетовОбработок/Тесты_ПроверкаМакетовСКДВнешнихОтчетовОбработок/Forms/Форма/Ext/Form/Module.bsl | 246 | 0 | 68 | 68 | 27,64 % |
| tests/smoke/Тесты_ПроверкаОбщихРеквизитов/Тесты_ПроверкаОбщихРеквизитов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаОбщихРеквизитов/Тесты_ПроверкаОбщихРеквизитов/Forms/Форма/Ext/Form/Module.bsl | 154 | 0 | 57 | 57 | 37,01 % |
| tests/smoke/Тесты_ПроверкаОбъектовМетаданныхКонфигурацииПоставщика/Тесты_ПроверкаОбъектовМетаданныхКонфигурацииПоставщика/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаОбъектовМетаданныхКонфигурацииПоставщика/Тесты_ПроверкаОбъектовМетаданныхКонфигурацииПоставщика/Forms/Форма/Ext/Form/Module.bsl | 328 | 0 | 46 | 46 | 14,02 % |
| tests/smoke/Тесты_ПроверкаОсновныхФормОтчетов/Тесты_ПроверкаОсновныхФормОтчетов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаОсновныхФормОтчетов/Тесты_ПроверкаОсновныхФормОтчетов/Forms/Форма/Ext/Form/Module.bsl | 260 | 0 | 92 | 92 | 35,38 % |
| tests/smoke/Тесты_ПроверкаПериодичностиНумерацииДокументов/Тесты_ПроверкаПериодичностиНумерацииДокументов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПериодичностиНумерацииДокументов/Тесты_ПроверкаПериодичностиНумерацииДокументов/Forms/Форма/Ext/Form/Module.bsl | 153 | 0 | 61 | 61 | 39,87 % |
| tests/smoke/Тесты_ПроверкаПользовательскихПредставленийОбъектов/Тесты_ПроверкаПользовательскихПредставленийОбъектов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПользовательскихПредставленийОбъектов/Тесты_ПроверкаПользовательскихПредставленийОбъектов/Forms/Форма/Ext/Form/Module.bsl | 189 | 0 | 65 | 65 | 34,39 % |
| tests/smoke/Тесты_ПроверкаПравКУстаревшимОбъектам/Тесты_ПроверкаПравКУстаревшимОбъектам/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПравКУстаревшимОбъектам/Тесты_ПроверкаПравКУстаревшимОбъектам/Forms/Форма/Ext/Form/Module.bsl | 181 | 0 | 55 | 55 | 30,39 % |
| tests/smoke/Тесты_ПроверкаПравНаПредопределенныеДанныеОбъектов/Тесты_ПроверкаПравНаПредопределенныеДанныеОбъектов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПравНаПредопределенныеДанныеОбъектов/Тесты_ПроверкаПравНаПредопределенныеДанныеОбъектов/Forms/Форма/Ext/Form/Module.bsl | 107 | 0 | 39 | 39 | 36,45 % |
| tests/smoke/Тесты_ПроверкаПравНаЧтениеОбъектов/Тесты_ПроверкаПравНаЧтениеОбъектов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПравНаЧтениеОбъектов/Тесты_ПроверкаПравНаЧтениеОбъектов/Forms/Форма/Ext/Form/Module.bsl | 296 | 0 | 85 | 85 | 28,72 % |
| tests/smoke/Тесты_ПроверкаПравНаЧтениеОбъектовRLS/Тесты_ПроверкаПравНаЧтениеОбъектовRLS/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПравНаЧтениеОбъектовRLS/Тесты_ПроверкаПравНаЧтениеОбъектовRLS/Forms/Форма/Ext/Form/Module.bsl | 394 | 0 | 158 | 158 | 40,10 % |
| tests/smoke/Тесты_ПроверкаПраваИнтерактивногоУдаления/Тесты_ПроверкаПраваИнтерактивногоУдаления/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПраваИнтерактивногоУдаления/Тесты_ПроверкаПраваИнтерактивногоУдаления/Forms/Форма/Ext/Form/Module.bsl | 134 | 0 | 53 | 53 | 39,55 % |
| tests/smoke/Тесты_ПроверкаПраваИнтерактивногоУдаленияПомеченных/Тесты_ПроверкаПраваИнтерактивногоУдаленияПомеченных/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПраваИнтерактивногоУдаленияПомеченных/Тесты_ПроверкаПраваИнтерактивногоУдаленияПомеченных/Forms/Форма/Ext/Form/Module.bsl | 120 | 0 | 47 | 47 | 39,17 % |
| tests/smoke/Тесты_ПроверкаПрефиксаВНовыхОбъектахИРеквизитах/Тесты_ПроверкаПрефиксаВНовыхОбъектахИРеквизитах/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПрефиксаВНовыхОбъектахИРеквизитах/Тесты_ПроверкаПрефиксаВНовыхОбъектахИРеквизитах/Forms/Форма/Ext/Form/Module.bsl | 437 | 0 | 64 | 64 | 14,65 % |
| tests/smoke/Тесты_ПроверкаПрефиксаСвойствНовыхОбъектов/Тесты_ПроверкаПрефиксаСвойствНовыхОбъектов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПрефиксаСвойствНовыхОбъектов/Тесты_ПроверкаПрефиксаСвойствНовыхОбъектов/Forms/Форма/Ext/Form/Module.bsl | 299 | 0 | 60 | 60 | 20,07 % |
| tests/smoke/Тесты_ПроверкаПривилегированногоРежимаОбъектов/Тесты_ПроверкаПривилегированногоРежимаОбъектов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаПривилегированногоРежимаОбъектов/Тесты_ПроверкаПривилегированногоРежимаОбъектов/Forms/Форма/Ext/Form/Module.bsl | 204 | 0 | 61 | 61 | 29,90 % |
| tests/smoke/Тесты_ПроверкаРегистровДляОтчетаДвиженияДокумента/Тесты_ПроверкаРегистровДляОтчетаДвиженияДокумента/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаРегистровДляОтчетаДвиженияДокумента/Тесты_ПроверкаРегистровДляОтчетаДвиженияДокумента/Forms/Форма/Ext/Form/Module.bsl | 205 | 0 | 63 | 63 | 30,73 % |
| tests/smoke/Тесты_ПроверкаРегламентныхЗаданий/Тесты_ПроверкаРегламентныхЗаданий/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаРегламентныхЗаданий/Тесты_ПроверкаРегламентныхЗаданий/Forms/Форма/Ext/Form/Module.bsl | 160 | 0 | 61 | 61 | 38,12 % |
| tests/smoke/Тесты_ПроверкаРеквизитовДокументовКомментарийОтветственный/Тесты_ПроверкаРеквизитовДокументовКомментарийОтветственный/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаРеквизитовДокументовКомментарийОтветственный/Тесты_ПроверкаРеквизитовДокументовКомментарийОтветственный/Forms/Форма/Ext/Form/Module.bsl | 231 | 0 | 76 | 76 | 32,90 % |
| tests/smoke/Тесты_ПроверкаСинонимаОбъектовИСвойствСПрефиксом/Тесты_ПроверкаСинонимаОбъектовИСвойствСПрефиксом/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаСинонимаОбъектовИСвойствСПрефиксом/Тесты_ПроверкаСинонимаОбъектовИСвойствСПрефиксом/Forms/Форма/Ext/Form/Module.bsl | 290 | 0 | 62 | 62 | 21,38 % |
| tests/smoke/Тесты_ПроверкаСинонимаУстаревшихОбъектовМетаданных/Тесты_ПроверкаСинонимаУстаревшихОбъектовМетаданных/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаСинонимаУстаревшихОбъектовМетаданных/Тесты_ПроверкаСинонимаУстаревшихОбъектовМетаданных/Forms/Форма/Ext/Form/Module.bsl | 273 | 0 | 57 | 57 | 20,88 % |
| tests/smoke/Тесты_ПроверкаСоставныхТиповДанных/Тесты_ПроверкаСоставныхТиповДанных/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаСоставныхТиповДанных/Тесты_ПроверкаСоставныхТиповДанных/Forms/Форма/Ext/Form/Module.bsl | 379 | 0 | 65 | 65 | 17,15 % |
| tests/smoke/Тесты_ПроверкаСтандартныхРолей/Тесты_ПроверкаСтандартныхРолей/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаСтандартныхРолей/Тесты_ПроверкаСтандартныхРолей/Forms/Форма/Ext/Form/Module.bsl | 272 | 0 | 83 | 83 | 30,51 % |
| tests/smoke/Тесты_ПроверкаУстаревшихТиповДанных/Тесты_ПроверкаУстаревшихТиповДанных/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаУстаревшихТиповДанных/Тесты_ПроверкаУстаревшихТиповДанных/Forms/Форма/Ext/Form/Module.bsl | 269 | 0 | 58 | 58 | 21,56 % |
| tests/smoke/Тесты_ПроверкаХранилищаВариантовОтчетов/Тесты_ПроверкаХранилищаВариантовОтчетов/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ПроверкаХранилищаВариантовОтчетов/Тесты_ПроверкаХранилищаВариантовОтчетов/Forms/Форма/Ext/Form/Module.bsl | 334 | 0 | 88 | 88 | 26,35 % |
| tests/smoke/Тесты_ШаблонТеста/Тесты_ШаблонТеста/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tests/smoke/Тесты_ШаблонТеста/Тесты_ШаблонТеста/Forms/Форма/Ext/Form/Module.bsl | 112 | 0 | 39 | 39 | 34,82 % |
| tests/smoke/тесты_ЗаписьГруппСправочников/тесты_ЗаписьГруппСправочников/Ext/ObjectModule.bsl | 129 | 0 | 101 | 101 | 78,29 % |
| tests/smoke/тесты_ЗаписьЭлементовСправочников/тесты_ЗаписьЭлементовСправочников/Ext/ObjectModule.bsl | 127 | 0 | 100 | 100 | 78,74 % |
| tests/smoke/тесты_КомандныйИнтерфейс/тесты_КомандныйИнтерфейс/Forms/Форма/Ext/Form/Module.bsl | 654 | 0 | 390 | 390 | 59,63 % |
| tests/smoke/тесты_ОткрытиеФормКонфигурации/Тесты_ОткрытиеФормКонфигурации/Ext/ObjectModule.bsl | 1025 | 0 | 399 | 399 | 38,93 % |
| tests/smoke/тесты_ОткрытиеФормКонфигурации/Тесты_ОткрытиеФормКонфигурации/Forms/ПолучениеФорм/Ext/Form/Module.bsl | 5 | 0 | 0 | 0 | 0,00 % |
| tests/smoke/тесты_ОткрытиеФормКонфигурации/Тесты_ОткрытиеФормКонфигурации/Forms/УправляемаяФорма/Ext/Form/Module.bsl | 845 | 0 | 664 | 664 | 78,58 % |
| tests/smoke/тесты_ПроведениеДокументов/тесты_ПроведениеДокументов/Ext/ObjectModule.bsl | 258 | 0 | 94 | 94 | 36,43 % |
| tests/smoke/тесты_ПроверкаМакетовСКД/тесты_ПроверкаМакетовСКД/Ext/ObjectModule.bsl | 249 | 0 | 139 | 139 | 55,82 % |
| tests/smoke/тесты_ПроверкаМакетовСКД/тесты_ПроверкаМакетовСКД/Forms/Форма/Ext/Form/Module.bsl | 118 | 0 | 89 | 89 | 75,42 % |
| tests/smoke/тесты_ФормированиеПечатныхФорм/тесты_ФормированиеПечатныхФорм/Ext/ObjectModule.bsl | 332 | 0 | 48 | 48 | 14,46 % |
| tools/add-plus/ВыгрузкаОбъектовМетаданныхКонфигурации/ВыгрузкаОбъектовМетаданныхКонфигурации/Ext/ObjectModule.bsl | 235 | 0 | 0 | 0 | 0,00 % |
| tools/add-plus/ВыгрузкаОбъектовМетаданныхКонфигурации/ВыгрузкаОбъектовМетаданныхКонфигурации/Forms/Форма/Ext/Form/Module.bsl | 36 | 0 | 0 | 0 | 0,00 % |
| tools/epf/Close1C/Close1C/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tools/epf/Close1C/Close1C/Forms/Форма/Ext/Form/Module.bsl | 2 | 0 | 0 | 0 | 0,00 % |
| tools/epf/init/init/Ext/ObjectModule.bsl | 161 | 0 | 0 | 0 | 0,00 % |
| tools/epf/init/init/Forms/Форма/Ext/Form/Module.bsl | 132 | 0 | 0 | 0 | 0,00 % |
| tools/epf/utils/xddGuidShow/xddGuidShow/Ext/ObjectModule.bsl | 0 | 0 | 0 | 0 | — |
| tools/epf/utils/xddGuidShow/xddGuidShow/Forms/УправляемаяФорма/Ext/Form/Module.bsl | 9 | 0 | 0 | 0 | 0,00 % |
| tools/epf/utils/xddGuidShow/xddGuidShow/Forms/Форма/Ext/Form/Module.bsl | 9 | 0 | 0 | 0 | 0,00 % |
| tools/epf/utils/УправлениеДымовымиТестами/УправлениеДымовымиТестами/Forms/Форма/Ext/Form/Module.bsl | 804 | 0 | 0 | 0 | 0,00 % |
| tools/epf/ОтключениеИнтернетПоддержкиВТиповыхКонфигурациях/ОтключениеИнтернетПоддержкиВТиповыхКонфигурациях/Forms/Форма/Ext/Form/Module.bsl | 10 | 0 | 0 | 0 | 0,00 % |
