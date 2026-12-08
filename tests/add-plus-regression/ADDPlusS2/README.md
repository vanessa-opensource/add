# Runtime ticket03

Набор `Тесты_ADDPlusS2` проверяет пять native s2 и новую
`Тесты_ПроверкаПринадлежностиРолиПрофилю` через штатные loader,
`Настройки.ДобавитьНастройку` и `ВыполнитьТестовыйМетодНаКлиенте`.
Используются реальные метаданные и права ролей. Текст исходников не является oracle.
Новый execution-контекст создаётся loader отдельно от генерации дерева;
его одноаргументную инициализацию вызывает native runner.

Локально в Linux 1С отсутствует: red/green, сборка EPF/CF и runtime **не выполнены**.
Ниже воспроизводимые команды для разрешённого notebook/RDP, в новой файловой базе.
`WithProfiles` — искусственная модель нужного metadata-контракта, не БСП-дистрибутив;
успех на ней не доказывает совместимость реального релиза БСП.

Родитель передал фактический прогон pin `e089191727c8955ae1d3e074745501a98315c0d7`
на 1С **8.3.23.1912**: обе CF load/update прошли, 7 EPF собраны без ошибок,
проверены 40 baseline hashes. NoBSP: **13 = 10 Passed + 1 Error + 2 ожидаемых Pending**;
WithProfiles: **13 = 9 Passed + 3 Error + 1 ожидаемый Pending**. Это не зелёный прогон.
Тест RLS в обеих базах обнаружил коллизию присваивания глобальному имени `Метаданные`;
два случая membership в WithProfiles обнаружили отсутствие метода `Найти`
у коллекции `СтандартныеРеквизиты`. Адресное исправление переименовывает локальный
массив имён RLS и ищет стандартные реквизиты перебором по имени, сохраняя guards.
Те же 13 внешних cases повторно проверяют обе причины; ожидания не ослаблены,
новых cases и изменений fixture нет. Положительный leaf Просмотра и синонимы из
review-fix `4c570a9c50128c751dbd07359a354137d298c702` сохранены.
Повторный runtime исправленного pin ещё требуется; red-контроль не выполнялся.

Следующий фактический прогон pin `729210883586905a3b74c4c6dec71871df10fbf2`
устранил прежние четыре Error: NoBSP13 = **11 Passed + 2 Pending**, ADD0;
WithProfiles13 = **11 Passed + 1 Failed + 1 Pending**, ADD1. Обе CF и 7 EPF
прошли compile/round-trip. Оставшийся внешний Failed скрывал вложенный Error4
в положительной membership-паре. Существующий suite-runtime.log уточнил SQL-причину:
`Неоднозначное поле "Роли.Роль.Имя"` во втором запросе membership.

В адресном follow-up псевдоним табличной части переименован с `Роли` в
`РолиПрофилей`, чтобы не совпадать с именем табличной части у присоединённого
справочника `Профили`. Условия запроса, функция ВРег, metadata guards и fixture
compatibility не меняются. Оба существующих membership assertions теперь передают
имя роли, `Сообщение` и `ПодробноеСообщение` вложенного результата в диагностику.
Ожидания положительной/отрицательной пары и 13 внешних cases сохранены.
Повторный green этого follow-up ещё не подтверждён; red-контроль не выполнялся.

## Исходники и сборка

Команды PowerShell выполняются из checkout проверяемого commit. Задать только
фактический путь к платформе и корень этого checkout. Не использовать прикладные базы.
Все XML берутся из checkout, готовые donor EPF не используются. Полные native
`xddTestRunner` и `plugins` должны быть собраны из того же дерева обычной сборкой ADD;
для ticket03 они не меняются. Их размещение: `build/xddTestRunner.epf`, `build/plugins/*.epf`.

```powershell
$addRoot = (Get-Location).Path
$onecExe = 'C:\Program Files\1cv8\8.3.23.1912\bin\1cv8.exe'
$buildRoot = Join-Path $addRoot 'build'
$fixtureRoot = Join-Path $addRoot 'tests\fixtures\ADDPlusS2'
New-Item -ItemType Directory -Force "$buildRoot\ADDPlusS2" | Out-Null
$pin = git rev-parse HEAD
$pin | Set-Content -Encoding UTF8 "$buildRoot\ADDPlusS2\source-sha.txt"

# Вводить только новый путь. CREATEINFOBASE не должен открывать существующую базу.
foreach ($variant in @('NoBSP', 'WithProfiles')) {
    $ibPath = "$buildRoot\ADDPlusS2\ib-$variant-$($pin.Substring(0,8))"
    if (Test-Path $ibPath) { throw "Для свежего прогона выберите новый disposable путь: $ibPath" }
    & $onecExe CREATEINFOBASE "File='$ibPath';" /DisableStartupMessages /Out "$buildRoot\ADDPlusS2\create-$variant.log" | Out-Null
    & $onecExe DESIGNER /F $ibPath /LoadConfigFromFiles "$fixtureRoot\$variant" /DisableStartupMessages /Out "$buildRoot\ADDPlusS2\load-$variant.log" | Out-Null
    & $onecExe DESIGNER /F $ibPath /UpdateDBCfg /DisableStartupMessages /Out "$buildRoot\ADDPlusS2\update-$variant.log" | Out-Null
    # Проверять exit code и содержимое каждого /Out до продолжения.
}

$buildIb = "$buildRoot\ADDPlusS2\ib-NoBSP-$($pin.Substring(0,8))"
$nativeNames = @(
    'Тесты_ПроверкаСтандартныхРолей',
    'Тесты_ПроверкаПравНаЧтениеОбъектов',
    'Тесты_ПроверкаПравНаЧтениеОбъектовRLS',
    'Тесты_ПроверкаПраваИнтерактивногоУдаления',
    'Тесты_ПроверкаПраваИнтерактивногоУдаленияПомеченных'
)
foreach ($name in $nativeNames) {
    New-Item -ItemType Directory -Force "$buildRoot\tests\smoke" | Out-Null
    & $onecExe DESIGNER /F $buildIb /LoadExternalDataProcessorOrReportFromFiles "$addRoot\tests\smoke\$name\$name.xml" "$buildRoot\tests\smoke\$name.epf" /DisableStartupMessages /Out "$buildRoot\ADDPlusS2\build-$name.log" | Out-Null
}
$name = 'Тесты_ПроверкаПринадлежностиРолиПрофилю'
New-Item -ItemType Directory -Force "$buildRoot\tests\smoke-add-plus" | Out-Null
& $onecExe DESIGNER /F $buildIb /LoadExternalDataProcessorOrReportFromFiles "$addRoot\tests\smoke-add-plus\$name\$name.xml" "$buildRoot\tests\smoke-add-plus\$name.epf" /DisableStartupMessages /Out "$buildRoot\ADDPlusS2\build-$name.log" | Out-Null
$name = 'Тесты_ADDPlusS2'
New-Item -ItemType Directory -Force "$buildRoot\tests\xunit\ADDPlusS2" | Out-Null
& $onecExe DESIGNER /F $buildIb /LoadExternalDataProcessorOrReportFromFiles "$addRoot\tests\xunit\ADDPlusS2\$name\$name.xml" "$buildRoot\tests\xunit\ADDPlusS2\$name.epf" /DisableStartupMessages /Out "$buildRoot\ADDPlusS2\build-$name.log" | Out-Null

# Зафиксировать SHA256 фактически собранных входов runtime.
Get-ChildItem "$buildRoot\tests\smoke\Тесты_Проверка*.epf", "$buildRoot\tests\smoke-add-plus\*.epf", "$buildRoot\tests\xunit\ADDPlusS2\*.epf" | Get-FileHash -Algorithm SHA256 | Format-Table -AutoSize | Out-String | Set-Content -Encoding UTF8 "$buildRoot\ADDPlusS2\epf-sha256.txt"
```

Это команды подготовки, а не уже полученное доказательство валидности metadata-схемы.
При ошибке платформы сохранять полный log и SHA, затем исправлять собственную fixture.
Общие `83xddNoSync` и `tests/fixtures/cf` не меняются.

## Регрессии

```powershell
# В params заменить macro конкретным buildRoot, чтобы вложенный loader видел точный путь.
$paramsText = Get-Content -Raw "$fixtureRoot\xUnitParams.json"
$paramsText = $paramsText.Replace('$workspaceRoot/build', $buildRoot.Replace('\', '/'))
$paramsPath = "$buildRoot\ADDPlusS2\xUnitParams.json"
[System.IO.File]::WriteAllText($paramsPath, $paramsText, [System.Text.UTF8Encoding]::new($false))
foreach ($variant in @('NoBSP', 'WithProfiles')) {
    $ibPath = "$buildRoot\ADDPlusS2\ib-$variant-$($pin.Substring(0,8))"
    vrunner xunit "$buildRoot\tests\xunit\ADDPlusS2" --ibconnection "/F$ibPath" --v8version 8.3.23.1912 --pathxunit "$buildRoot\xddTestRunner.epf" --xddConfig $paramsPath --reportsxunit "ГенераторОтчетаJUnitXML{$buildRoot\ADDPlusS2\junit-$variant.xml}" --xddExitCodePath "$buildRoot\ADDPlusS2\exit-$variant.txt"
}
```

Используется native CLI-профиль `xunit` (`--pathxunit`, `--xddConfig`, positional testsPath),
как в `tools/JSON/vrunner.json`. Native `Настройки` читает per-test JSON-объекты
по прежним ключам. Новый публичный API/третий параметр объявления не нужен.
Параметр `ADDPlusS2КореньСборки` нужен только regression-набору.

Ожидания: 13 внешних regression-тестов. После review положительный лист Просмотра
добавлен в существующий case; количество внешних cases не изменилось.
В `NoBSP` две ветки применимости
WithProfiles пропущены; в `WithProfiles` пропущена одна ветка NoBSP.
Остальные regression-тесты проходят только если вложенные production-тесты дают
ожидаемые Passed/Failed/Pending/Error; намеренно дефектные права не считаются
ошибкой regression-набора при корректно проверенном Failed.
Проверяются:

- префиксы ADD/Внешняя/несуществующий меняют выбранные роли;
- исключённая роль/объект имеет Pending даже при корректных правах, второй дефект остаётся Failed;
- неверный тип и категория исключений дают ошибку профиля;
- Чтение остаётся включённым; в том же внешнем case `ТестЧтениеИПросмотрРазличаются`
  опциональный Просмотр для `ADDЧитаемый` даёт Failed, для `ADDУдаляемый` с View=true — Passed.
  Оба листа исполняются через loader и свежий execution-контекст штатного runner;
- константа не получает неприменимое Просмотр, отчёт/обработка используют Использование;
- native RLS сохраняет явные объекты и исключения ролей, обе проверки удаления сохраняют права;
- произвольная ошибка тела остаётся Error;
- новая s2_06 без opt-in даёт Pending, без БСП сообщает отсутствующий metadata-контракт;
- отсутствие активных профилей даёт Pending; в активном профиле ADDЧтение проходит,
  ADDВторая даёт Failed, её исключение — Pending/скрытие без потери первой роли.

Fixture WithProfiles создаёт только собственные записи `ADDPlusS2` и `ADDЧтение`.
Изменение пометки удаления профиля восстанавливается в штатном hook. Эти данные
не являются продукционной БСП. Набор проверяет имя disposable-конфигурации до записи.
Реальный БСП-прогон, иерархические профили и реальные ограничения RLS остаются
отдельными обязательными runtime gates оркестратора.

## Прямой opt-in запуск и изоляция

```powershell
$membershipParams = "$fixtureRoot\membership.example.json"
vrunner xunit "$buildRoot\tests\smoke-add-plus\Тесты_ПроверкаПринадлежностиРолиПрофилю.epf" --ibconnection "/F$buildRoot\ADDPlusS2\ib-WithProfiles-$($pin.Substring(0,8))" --v8version 8.3.23.1912 --pathxunit "$buildRoot\xddTestRunner.epf" --xddConfig $membershipParams --reportsxunit "ГенераторОтчетаJUnitXML{$buildRoot\ADDPlusS2\membership.xml}"
```

В прямом примере ADDВторая намеренно не включена в профиль: ожидается один Failed.
Для положительного контрольного прогона добавить ADDВторая в исключения примера
(её результат станет Pending). Не менять production-код для получения зелёного отчёта.
Обычный рекурсивный каталог `build/tests/smoke` не включает sibling `smoke-add-plus`.
Упаковкой и общими профилями управляет ticket05.

Для red-контроля сохранить новые regression-EPF и fixture, пересобрать только пять
native production-EPF из base `b1f70464738b4e53b06d62124256a4c40c06ad9c`
в отдельном временном checkout/выходном каталоге. Выбрать регрессии исключений и
Просмотра: baseline возвращает Passed для исключённого корректного объекта и не
объявляет опциональную проверку Просмотр. Новый s2_06 в baseline отсутствует.
Этот red/green контроль здесь не запускался.

Специальный набор изолирован от общего Jenkins `tests/xunit` решением D13. Перенос каталога не меняет XML/BSL, native xUnit seam и строгие ожидания. Исторические evidence source pins сохраняют прежние пути; повтор итоговой интеграции использует этот каталог.
