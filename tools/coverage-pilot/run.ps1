[CmdletBinding()]
param(
    [string]$PlatformBin,
    [switch]$DistinctCoverageIds
)
$ErrorActionPreference = 'Stop'
$root = (Get-Item (Join-Path $PSScriptRoot '..\..')).FullName
$build = Join-Path $root 'build\coverage-pilot'
if (!$PlatformBin) { $PlatformBin = Join-Path $build 'tools\platform\8.3.27.1786\bin' }
$client = Join-Path $PlatformBin '1cv8.exe'
$ibcmd = Join-Path $PlatformBin 'ibcmd.exe'
$debugger = Join-Path $PlatformBin 'dbgs.exe'
$oneScript = Join-Path $build 'tools\onescript\bin\oscript.exe'
$version = (Get-Item $client).VersionInfo.FileVersion
$pe = [IO.BinaryReader]::new([IO.File]::OpenRead($client))
try {
    $pe.BaseStream.Position = 60
    $pe.BaseStream.Position = $pe.ReadInt32() + 4
    $machine = $pe.ReadUInt16()
} finally { $pe.Dispose() }
if ($version -notlike '8.3.27.*' -or $machine -ne 0x8664) { throw "Ожидается 8.3.27 x64, получено $version/$machine" }
function New-Folder($path) { [IO.Directory]::CreateDirectory($path).FullName }
$moduleMap = [Collections.Generic.List[object]]::new()
$logCopies = @{}
function Start-PilotProcess($exe, $arguments, $log) {
    $si = [Diagnostics.ProcessStartInfo]::new()
    $si.FileName = $exe
    $si.WorkingDirectory = $root
    $si.UseShellExecute = $false
    $si.Arguments = ($arguments | ForEach-Object {
        if ($_ -match '[\s|]') { '"' + $_ + '"' } else { $_ }
    }) -join ' '
    $si.CreateNoWindow = $true
    $si.RedirectStandardOutput = [bool]$log
    $si.RedirectStandardError = [bool]$log
    $p = [Diagnostics.Process]::Start($si)
    if ($log) {
        $copies = @()
        foreach ($name in 'StandardOutput','StandardError') {
            $suffix = if ($name -eq 'StandardOutput') { '.out' } else { '.err' }
            $file = [IO.File]::Open($log + $suffix,'Create','Write','Read')
            $copies += @{ task=$p.$name.BaseStream.CopyToAsync($file); stream=$file }
        }
        $logCopies[$p.Id] = $copies
    }
    $p
}
function Close-ProcessLogs($p) {
    if (!$p -or !$logCopies.ContainsKey($p.Id)) { return }
    foreach ($copy in $logCopies[$p.Id]) {
        try { $copy.task.GetAwaiter().GetResult() | Out-Null } finally { $copy.stream.Dispose() }
    }
    $logCopies.Remove($p.Id)
}
function Start-BuildStep($name, $arguments) {
    $log = Join-Path $run $name
    $p = Start-PilotProcess $ibcmd $arguments $log
    if (!$p.WaitForExit(120000)) { $p.Kill(); throw "Таймаут ibcmd $name" }
    Close-ProcessLogs $p
    if ($p.ExitCode -ne 0) { throw "ibcmd $name завершился с кодом $($p.ExitCode). См. $log.err и $log.out" }
}
function Build-Processing($name, $relative) {
    $src = Get-Item -LiteralPath (Join-Path $root $relative)
    $stage = New-Folder (Join-Path $run ('source-' + $name))
    $xml = Join-Path $stage 'source.xml'
    Copy-Item -LiteralPath $src.FullName -Destination $xml
    Copy-Item -LiteralPath (Join-Path $src.DirectoryName $src.BaseName) -Destination (Join-Path $stage 'source') -Recurse
    # Идентификаторы свойств модулей подтверждены сырыми замерами 8.3.27.
    $objectProperty = 'a637f77f-3840-441d-a1c3-699c8c5cb7e0'
    $formProperty = '32e087ab-1491-49b6-aba7-43571b41ac2b'
    $modules = @(
        @{ xml=$xml; bsl='Ext/ObjectModule.bsl'; property=$objectProperty; tagged='e8954ac5-69ef-50e5-803a-186c2949fdd1' },
        @{ xml=(Join-Path $stage 'source\Forms\Форма.xml'); bsl='Forms/Форма/Ext/Form/Module.bsl'; property=$formProperty; tagged='4336adf9-43d8-5131-9d8e-98954d7b9330' }
    )
    foreach ($m in $modules) {
        $contents = [IO.File]::ReadAllText($m.xml)
        $old = ([xml]$contents).SelectSingleNode('/*/*[@uuid]').GetAttribute('uuid')
        $id = $old
        if ($DistinctCoverageIds -and $name -eq 'B') {
            # Только эти два атрибута в копии B. Фиксированные UUIDv5 рассчитаны от пути BSL.
            $id = $m.tagged
            $attribute = 'uuid="' + $old + '"'
            if ([regex]::Matches($contents,[regex]::Escape($attribute)).Count -ne 1) { throw "Неоднозначный UUID в $($m.xml)" }
            [IO.File]::WriteAllText($m.xml,$contents.Replace($attribute,('uuid="' + $id + '"')),[Text.UTF8Encoding]::new($true))
        }
        $path = ('plugins/' + $src.BaseName + '/' + $src.BaseName + '/' + $m.bsl)
        $originalHash = (Get-FileHash -LiteralPath (Join-Path $root $path)).Hash
        $stagedHash = (Get-FileHash -LiteralPath (Join-Path (Join-Path $stage 'source') $m.bsl)).Hash
        if ($originalHash -ne $stagedHash) { throw "Изменился BSL $path" }
        $moduleMap.Add(@{plugin=$name;source=$path;originalId=$old;objectId=$id;propertyId=$m.property;sha256=$originalHash})
    }
    $result = Join-Path $stage 'processing.epf'
    Start-BuildStep ('build-' + $name) @('infobase','config','import',"--db-path=$db","--out=$result",$xml)
    if ((Get-Item -LiteralPath $result).Length -le 0) { throw "Пустая обработка $result" }
    Copy-Item -LiteralPath $result -Destination (Join-Path $epf ($src.BaseName + '.epf'))
}
function Wait-Marker($path, $process, $seconds) {
    $until = [DateTime]::UtcNow.AddSeconds($seconds)
    while (!(Test-Path -LiteralPath $path)) {
        if ($process.HasExited) { throw "Процесс $($process.Id) завершился ($($process.ExitCode)), ожидался $path" }
        if ([DateTime]::UtcNow -gt $until) { throw "Таймаут ожидания $path" }
        Start-Sleep -Milliseconds 250
    }
}
function Stop-OwnedProcess($process) {
    if ($process -and !$process.HasExited) { $process.Kill(); [void]$process.WaitForExit(10000) }
}
function Run-Case($name) {
    $caseDir = Join-Path $run $name
    if (Test-Path $caseDir) { throw "Каталог результатов уже существует: $caseDir" }
    [void](New-Folder $caseDir)
    $proof = Join-Path $caseDir 'proof.txt'
    $mode = if ($name -eq 'baseline') {'AB'} else {$name}
    $args1c = @('ENTERPRISE','/F',$db,'/Lru','/VLru','/RunModeManagedApplication','/DisableStartupDialogs','/DisableStartupMessages','/DisableUnrecoverableErrorMessage','/Out',(Join-Path $caseDir '1c.log'),'/C',($mode + '|' + $epf + '|' + $proof))
    $dbg = $null; $collector = $null; $app = $null
    try {
        if ($name -ne 'baseline') {
            $listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0)
            $listener.Start(); $port = $listener.LocalEndpoint.Port; $listener.Stop()
            $url = "http://127.0.0.1:$port"
            $notify = Join-Path $caseDir 'dbgs.notify'
            $dbg = Start-PilotProcess $debugger @('--addr=127.0.0.1',"--port=$port","--notify=$notify") (Join-Path $caseDir 'dbgs')
            Wait-Marker $notify $dbg 30
            $collector = Start-PilotProcess $oneScript @((Join-Path $PSScriptRoot 'collect.os'),$url,$caseDir) (Join-Path $caseDir 'collector')
            Wait-Marker (Join-Path $caseDir 'ready') $collector 30
            $args1c += @('/Debug','-http','-attach','/DEBUGGERURL',$url)
        }
        $app = Start-PilotProcess $client $args1c (Join-Path $caseDir 'client')
        "case=$name pid=$($app.Id)" | Add-Content -Encoding utf8 (Join-Path $run 'progress.log')
        if (!$app.WaitForExit(90000)) { throw "Клиент $name не завершился за 90 с, PID $($app.Id)" }
        if ($collector) {
            [IO.File]::WriteAllText((Join-Path $caseDir 'done'),'done')
            if (!$collector.WaitForExit(30000) -or $collector.ExitCode -ne 0) { throw "Ошибка сборщика $name" }
            if (!(Test-Path (Join-Path $caseDir 'raw.json'))) { throw "Отсутствует raw.json для $name" }
        }
        if (!(Test-Path $proof)) { throw "Нет результата вызовов BSL у $name, код клиента $($app.ExitCode). См. $caseDir" }
        $actual = [IO.File]::ReadAllText($proof).Trim()
        if ($actual -ne "OK $mode" -or $app.ExitCode -ne 0) { throw "$name ($($app.ExitCode)): $actual" }
        "$name $actual" | ForEach-Object { Write-Output $_; Add-Content -Encoding UTF8 (Join-Path $run 'progress.log') $_ }
    } finally {
        Stop-OwnedProcess $app
        Close-ProcessLogs $app
        if ($collector -and !$collector.HasExited) {
            [IO.File]::WriteAllText((Join-Path $caseDir 'done'),'done')
            [void]$collector.WaitForExit(10000)
        }
        Stop-OwnedProcess $collector
        Stop-OwnedProcess $dbg
        Close-ProcessLogs $collector
        Close-ProcessLogs $dbg
    }
}
$run = New-Folder (Join-Path $build ('runs\' + [datetime]::UtcNow.ToString('yyyyMMddTHHmmssZ') + '-' + [guid]::NewGuid().ToString('N').Substring(0,6)))
$epf=New-Folder (Join-Path $run 'epf'); $db=Join-Path $run 'db'
[IO.File]::WriteAllText((Join-Path $build 'last-run.txt'),$run)
"$env:COMPUTERNAME $version x64 $run" | ForEach-Object { Write-Output $_; Add-Content -Encoding UTF8 (Join-Path $run 'progress.log') $_ }
try {
    Start-BuildStep 'create' @('infobase','create',"--db-path=$db",'--create-database','--apply','--force')
    $config = Join-Path $run 'config'
    Copy-Item -LiteralPath (Join-Path $root 'lib\CF\83xddNoSync') -Destination $config -Recurse
    $formModule = Join-Path $config 'DataProcessors\Тест_Обработка\Forms\Форма\Ext\Form\Module.bsl'
    $entryModule = Join-Path $config 'Ext\ManagedApplicationModule.bsl'
    $entry = @'

Процедура ПриНачалеРаботыСистемы()
    ФормаПилота = ПолучитьФорму("Обработка.Тест_Обработка.Форма.Форма");
    ФормаПилота.ВыполнитьПилотПокрытия();
КонецПроцедуры
'@
    [IO.File]::AppendAllText($formModule, ([Environment]::NewLine + [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'driver.bsl'))), [Text.UTF8Encoding]::new($false))
    [IO.File]::AppendAllText($entryModule, ([Environment]::NewLine + $entry), [Text.UTF8Encoding]::new($false))
    Start-BuildStep 'import' @('infobase','config','import',"--db-path=$db",$config)
    Start-BuildStep 'apply' @('infobase','config','apply',"--db-path=$db",'--force')
    Build-Processing 'A' 'plugins\LoadSettings\LoadSettings.xml'
    Build-Processing 'B' 'plugins\ВыводВЛогФайл\ВыводВЛогФайл.xml'
    $hashes = @(Get-ChildItem -LiteralPath $epf -Filter '*.epf' | ForEach-Object { @{file=$_.Name;sha256=(Get-FileHash -LiteralPath $_.FullName).Hash} })
    @{commit=(git -C $root rev-parse HEAD);machine=$env:COMPUTERNAME;version=$version;architecture='x64';distinctIds=[bool]$DistinctCoverageIds;epf=$hashes;modules=$moduleMap.ToArray()} | ConvertTo-Json -Depth 4 | Set-Content -Encoding UTF8 (Join-Path $run 'environment.json')
    $staticTool = Join-Path $build 'tools\static\image\bin\lines-to-cover.bat'
    & $staticTool --base $root --src (Join-Path $root 'plugins\LoadSettings') --src (Join-Path $root 'plugins\ВыводВЛогФайл') --out (Join-Path $run 'lines.json') --format json
    if ($LASTEXITCODE -ne 0) { throw "lines-to-cover: $LASTEXITCODE" }
    foreach ($case in 'baseline','A','B','AB') { Run-Case $case }
} catch { $_.ToString() | Add-Content -Encoding UTF8 (Join-Path $run 'progress.log'); throw }
