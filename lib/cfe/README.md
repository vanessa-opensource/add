# Сборка и загрузка тестовых расширений

Каталог не входит в `opm_build` и не попадает в `add-*.ospx`. Успешный прогон на `build/ibservicexdd` — vanessa-runner 2.5.0, платформа 8.3.27.1786. Журналы: `build-cfe.log` (`CFEFILE_EXIT` 0 для обоих имён, временная база, исходники `lib/cfe/МокТестирование` и `lib/cfe/ТестМоков`) и `reload-cfe-file.log` (`LOAD_EXIT` 0, «Безопасный режим снят»).

`compileext` в ту же базу включает безопасный режим. Каталог исходников нельзя передавать как `Путь`: загрузчик читает двоичные данные файла. Строка «Установлено расширение …» не доказывает, какой файл только что записан.

Блок ниже — Windows PowerShell 5.1 из корня репозитория. `$runnerRoot` задаётся здесь: это каталог vanessa-runner 2.5.0, в котором лежат `src\main.os` и `epf\ЗагрузитьРасширениеВРежимеПредприятия.epf`. На машине успешного прогона путь такой, как в присваивании. PowerShell подставляет переменные до запуска, поэтому `--execute` получает уже собранный путь одним аргументом, а `--command` — одну строку с `;`.

```powershell
$runnerRoot = 'C:\Users\aayukhanov\AppData\Local\ovm\1.8.3\lib\vanessa-runner'
$oscript = 'C:\Users\aayukhanov\AppData\Local\ovm\1.9.1\bin\oscript.exe'
$main = Join-Path $runnerRoot 'src\main.os'
$epf = Join-Path $runnerRoot 'epf\ЗагрузитьРасширениеВРежимеПредприятия.epf'
New-Item -ItemType Directory -Force -Path 'build\cfe' | Out-Null
foreach ($name in @('МокТестирование', 'ТестМоков')) {
    & $oscript $main compileexttocfe --src "./lib/cfe/$name" --out "./build/cfe/$name.cfe" --ibconnection '/F./build/ibservicexdd' --db-user Admin
    $file = Join-Path (Get-Location) "build\cfe\$name.cfe"
    $command = "Путь=$file;Имя=$name;Перезаписывать;БезопасныйРежим=Ложь;ЗащитаОтОпасныхДействий=Ложь;ЗавершитьРаботуСистемы"
    & $oscript $main run --ibconnection '/F./build/ibservicexdd' --db-user Admin --ordinaryapp 0 --command $command --execute $epf
}
```

Эти аргументы совпадают с прогоном, который записал оба журнала. `compileexttocfe` без `--current` собирает cfe во временной базе. `БезопасныйРежим=Ложь` и `ЗащитаОтОпасныхДействий=Ложь` относятся только к своей тестовой базе `build/ibservicexdd`.
