# Команды поставки: Runner 2.2.2 и 3.0.1

Проверены опубликованные исходники **конкретных тегов**, без установки пакетов или изменения общего workflow:

| Версия | Source pin | Вывод для этой поставки |
| --- | --- | --- |
| 2.2.2 | `cf6129a24ffe0ddd51db217660d6f0fe2a7dabcd` | Штатные `tasks/cepf.os`, `packagedef` и `opm build .` сохраняют команды `compileepf`/`xunit`. |
| 3.0.1 | `90252979f06eb9b30dbfdb48c10f673a4c7f26d4` | Изолированная сборка — `epf compile`; запуск — `test xunit`, опции перед позиционным путём. Общий OPM-hook ADD остаётся для 2.x. |

В [УпаковщикВнешнихОбработок.os 2.2.2](https://github.com/vanessa-opensource/vanessa-runner/blob/cf6129a24ffe0ddd51db217660d6f0fe2a7dabcd/src/Классы/УпаковщикВнешнихОбработок.os) обычная сборка также копирует файлы, не являющиеся исходниками EPF, с сохранением относительного пути. Поэтому `examples/add-plus` в `opm_build` уже доставляет JSON в release staging. Дополнительный вызов копирования для профилей удалён; существующие copy-команды шаблонов/locales не меняются.

[Миграция compileepf в 3.0.1](https://github.com/vanessa-opensource/vanessa-runner/blob/90252979f06eb9b30dbfdb48c10f673a4c7f26d4/docs/product/миграция/compileepf.md) и [миграция xunit](https://github.com/vanessa-opensource/vanessa-runner/blob/90252979f06eb9b30dbfdb48c10f673a4c7f26d4/docs/product/миграция/xunit.md) задают новые команды. В [CLI compile](https://github.com/vanessa-opensource/vanessa-runner/blob/90252979f06eb9b30dbfdb48c10f673a4c7f26d4/src/cli/Epf_Подкоманды/ПодкомандаEpfCompile.os) нет прежних `--onlycopy`/`--cachekey`; `--nocacheuse` также не входит в 3.0.1. Подмена одной команды в OPM-hook не сделает старый workflow совместимым, поэтому общая миграция здесь не выполняется.

## Изолированная сборка Runner 3.0.1

Из корня checkout, с новой подготовленной `build/ibservice`; версию платформы при необходимости добавить `--v8version`. `-R` находит корневые XML внешних обработок рекурсивно; `--out` складывает EPF в указанный каталог. Названия выходов совпадают с [картой](delivery-map.json) и [helper manifest](../../tests/add-plus-regression/ADDPlusProfiles/build-targets.json).

```sh
vrunner epf compile --ibconnection /F./build/ibservice --out ./build/tools/add-plus -R ./tools/add-plus
vrunner epf compile --ibconnection /F./build/ibservice --out ./build/tests/add-plus-regression/ADDPlusProfiles -R ./tests/add-plus-regression/ADDPlusProfiles
vrunner epf compile --ibconnection /F./build/ibservice --out ./build/tests/smoke -R ./tests/smoke
vrunner epf compile --ibconnection /F./build/ibservice --out ./build/tests/smoke-add-plus -R ./tests/smoke-add-plus
```

Framework/plugins собираются тем же проверяемым SHA обычным способом проекта. Новая архитектура CLI или альтернативный resolver не добавляются.

## Runtime helper и native consumption

В `runtime.json` задать абсолютные `ADDPlusProfilesПутьHelper` и `ADDPlusProfilesКаталогСнимков`. База — новая no-БСП disposable. Runner 2.2.2:

```text
vrunner xunit <out>/Тесты_ADDPlusProfiles.epf --ibconnection /F<disposable> --pathxunit <out>/xddTestRunner.epf --xddConfig <runtime.json> --reportsxunit GenerateReportJUnitXML{<reports>/helper.xml} --nocacheuse
vrunner xunit <out>/Тесты_ПроверкаНастроекADDPlus.epf --ibconnection /F<disposable> --pathxunit <out>/xddTestRunner.epf --xddConfig <exportdir>/smoke-vendor.json --reportsxunit GenerateReportJUnitXML{<reports>/consume.xml} --nocacheuse
```

Runner 3.0.1, те же source-built EPF/база/профиль:

```text
vrunner test xunit --ibconnection /F<disposable> --pathxunit <out>/xddTestRunner.epf --xddConfig <runtime.json> --reportsxunit GenerateReportJUnitXML{<reports>/helper.xml} <out>/Тесты_ADDPlusProfiles.epf
vrunner test xunit --ibconnection /F<disposable> --pathxunit <out>/xddTestRunner.epf --xddConfig <exportdir>/smoke-vendor.json --reportsxunit GenerateReportJUnitXML{<reports>/consume.xml} <out>/Тесты_ПроверкаНастроекADDPlus.epf
```

Ожидаются три passed helper-suite, два UTF-8 single-root JSON и созданный `smoke-vendor.json`, затем passed native-самодиагностики обоих снимков. Требуются реальные логи/exit code/JUnit, source SHA и SHA-256 EPF/JSON; чтение исходников Runner не доказывает исполнение команд или потребление JSON.

## Discovery и упаковка

Два набора запускаются раздельно. Для проверки discovery на новой disposable базе можно использовать копию обычного профиля со всеми 24 native `Используется=false`, сохранив ссылки на снимки рядом; в исходных поставляемых профилях настройки не менять. Отдельный `smoke-add-plus.json` уже выключает пять новых. Запуск должен закончить загрузку набора: проверка только исходной файловой топологии недостаточна.

Runner 2.2.2 использует команды [основного примера](../../examples/add-plus/README.md). Runner 3.0.1:

```text
vrunner test xunit --ibconnection /F<disposable> --pathxunit <out>/xddTestRunner.epf --xddConfig <ordinary-profile>/smoke.json --reportsxunit GenerateReportJUnitXML{<reports>/ordinary.xml} ./build/tests/smoke
vrunner test xunit --ibconnection /F<disposable> --pathxunit <out>/xddTestRunner.epf --xddConfig ./examples/add-plus/profiles/bsp-3.1.11.173/smoke-add-plus.json --reportsxunit GenerateReportJUnitXML{<reports>/additional.xml} ./build/tests/smoke-add-plus
```

В ordinary дереве/отчёте нет ни одного из пяти дополнительных тестов или их skip-узлов; additional обнаруживает все пять. Отключённое правило даёт skip, поэтому этот gate проверяет состав, а не положительное выполнение норм. Полные имена и XML источников пяти проверок перечислены в строках `new sibling opt-in` карты. Число ordinary узлов не приравнивается к 24: у native-набора есть собственные дополнительные проверки.

**Штатная упаковка только с Runner 2.2.2:** `opm build .` после подготовки `build/ibservice` и зависимостей ADD. В реальном ZIP/OSPX проверить пять EPF под `tests/smoke-add-plus`, собранный helper под `tools/add-plus`, оба JSON каждого профиля и их SHA-256. Результат на Runner 3.0.1 не заявляется: существующий package-hook использует API 2.x. Прямые команды 3.0.1 выше предназначены для source-build/runtime/discovery, не заменяют обязательную проверку OPM-архива на 2.2.2.

Реальный gate на Windows с Runner 2.2.2 / OPM 1.1.2 выявил ошибку до запуска 1С: `tasks/cepf.os` передавал `vrunner compileepf epf .forbuild/ ...`, а Runner запрещает завершающий разделитель в параметре outputPath. Для двух веток с готовым каталогом назначения `cepf.os` теперь убирает конечный `/`. Префикс `ОписаниеСборкиРазборки` с разделителем сохранён для конкатенации вложенных путей; третья ветка, CLI, cachekey и package-hook не меняются. Исправление требует повторного штатного `opm build .`; успешная упаковка пока не заявлена.

Следующий реальный запуск из чистого архива на коротком Windows-пути прошёл все native compile стадии, включая пять новых тестов и helper, но остановился при добавлении staging в ZIP. Native replay подтвердил первый дубль `tools/add-plus/README.md` и все 23 пересечения raw/staging с одинаковыми SHA-256. В [OPM 1.1.2](https://github.com/oscript-library/opm/blob/cbe99c1f309852113130b557186544a5bb80a198/src/core/Классы/СборщикПакета.os#L164) манифестные `ВключитьФайл` добавляются в content.zip **до** вызова `ПриСборке` с тем же writer. Поэтому raw-каталоги helper/examples пересекались с копиями README и профилей из `opm_build`.

Манифест теперь включает только каталог исходников обработки helper: все два BSL и три XML сохранены. Его собранный EPF и README добавляются через штатный staging; native inventory подтвердил, что там ровно эти два файла. Все 22 исходных файла examples (Markdown/JSON, включая десять pinned snapshots) копируются Runner без преобразования и добавляются только из staging. Пять новых EPF, attribution/NOTICE/MIT и `opm_build` не меняются; повторного добавления этих данных манифестом нет. Полный штатный build и проверка итогового ZIP/OSPX остаются обязательны: диагностический replay и статическое отсутствие пересечений их не заменяют.

### Единственный raw-владелец legacy-файла

`features/libraries/UITestRunner/ОткрытьTestClient.featurelegacy` должен входить в пакет ровно один раз, без изменения имени и содержимого: расширение сохраняет существующий discovery. В Runner 2.2.2 проверка `СтрНайти(Файл.ПолноеИмя, Элемент.Ключ) > 0` в списке обработанных файлов (`УпаковщикВнешнихОбработок.os:390–396`) принимает соседний `.feature` за префикс `.featurelegacy` и пропускает его копирование в staging (`447–455`). Реальный пакет, собранный из `7f48765c`, этот tracked файл не содержал.

Единственный владелец этого raw-файла — точный `ВключитьФайл` в `packagedef`. Тот же точный относительный путь обязателен в `opm_build_exclude`: существующий hook удаляет только staging-копию перед добавлением каталогов в ZIP. Это предотвращает дубль и в случае, если Runner начнёт копировать файл; исходник сохраняется. Обе записи меняются согласованно. Несуществующие корневые `MakeAutoVideo.md` и `history` не объявляются: реальные `doc/bdd/MakeAutoVideo.md` и `doc/history.MD` поставляются через `doc`. Статическая проверка этого контракта не заменяет новый чистый `opm build .` на Runner 2.2.2 / OPM 1.1.2 и проверку его настоящего архива.
