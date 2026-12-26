# fixtures/core

Пакетный набор `Тесты_ЗапускВПакетномРежиме` ищет эти файлы рядом с `xddTestRunner.epf`: `fixtures/core/Тесты_Настройки.epf`, `Тесты_Настройки.json`, `Тесты_Настройки_Родитель.json`.

`Тесты_Настройки.json` задаёт `МеткаИсточника=прямой-файл` и `МеткаВложения=значение-листа`. Родительский файл содержит другие значения тех же ключей и `configpath` на лист. Плагин `Настройки` при наличии `configpath` подменяет объект содержимым указанного файла, поэтому оба ключа читаются из листа.

Штатная подготовка `tasks/init.os` вызывает `oscript tasks/cepf.os` без `--key`. `cepf` берёт массив `include` из `ospx/settings.json` и для каталога не из корня `epf` запускает `vrunner compileepf <каталог> <каталог>`. Каталог `fixtures` входит в `include` и не входит в `opm_build`, поэтому обработка собирается на место `fixtures/core/Тесты_Настройки.epf` и в выпускной пакет не кладётся. Исходник: `fixtures/core/src/Тесты_Настройки.xml`.

Команды ниже — Windows PowerShell 5.1 из корня checkout. `oscript.exe` и `main.os` лежат вне checkout. Вызов `& $oscript` ждёт завершения процесса; следующий шаг выполняется только после нулевого кода возврата.

Сборка фикстуры — та же строка, которую `cepf` формирует для элемента `fixtures`. Прогон — аргументы принятого набора `stage10-batch-corrected.xml` (12 passed, код 0). Обработка набора `tests/xunit/Core/Тесты_ЗапускВПакетномРежиме.epf` собирается тем же `cepf` из элемента `include` `tests`.

```powershell
Set-Location 'C:\Users\aayukhanov\bb-work\add-stage1-live'
Remove-Item Env:RUNNER_DBUSER -ErrorAction SilentlyContinue
$oscript = 'C:\Users\aayukhanov\AppData\Local\ovm\1.9.1\bin\oscript.exe'
$main = 'C:\Users\aayukhanov\AppData\Local\ovm\1.8.3\lib\vanessa-runner\src\main.os'

& $oscript $main compileepf .\fixtures .\fixtures --ibconnection /F./build/ibservice
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$env:RUNNER_DBUSER = 'Admin'
& $oscript $main xunit '.\tests\xunit\Core\Тесты_ЗапускВПакетномРежиме.epf' --ibconnection '/F./build/ib-83xdd' --db-user Admin --pathxunit '.\xddTestRunner.epf' --reportsxunit 'ГенераторОтчетаJUnitXML{build/junit-final/stage10-batch-corrected.xml}' --xddExitCodePath 'build/junit-final/stage10-batch-corrected-exit.txt' --ordinaryapp 0 --workspace . --nocacheuse --v8version 8.3.27.1786
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
```
