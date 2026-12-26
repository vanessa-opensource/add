[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$RunDirectory,
    [ValidateSet('joint','separate')][string]$Dataset = 'joint'
)
$ErrorActionPreference = 'Stop'
$root = (Get-Item (Join-Path $PSScriptRoot '..\..')).FullName
function Read-Json($path) { [IO.File]::ReadAllText($path) | ConvertFrom-Json }
$run = (Get-Item -LiteralPath $RunDirectory).FullName
$environment = Read-Json (Join-Path $run 'environment.json')
$lines = Read-Json (Join-Path $run 'lines.json')
$modules = @($environment.modules)
# При повторном экспорте сверяем содержимое BSL по манифесту каждого замера.
& git -C $root cat-file -e ($environment.commit + '^{commit}')
if ($LASTEXITCODE -ne 0) { throw "Коммит замера отсутствует в репозитории: $($environment.commit)" }
$counts = [ordered]@{}
foreach ($file in $lines.PSObject.Properties) {
    $path = $file.Name.Replace('\','/')
    $source = @($modules | Where-Object { $_.source -ceq $path })
    if ($source.Count -ne 1 -or (Get-FileHash -LiteralPath (Join-Path $root $path)).Hash -ne $source[0].sha256) { throw "Исходник не совпадает с манифестом: $path" }
    $counts[$path] = [ordered]@{}
    foreach ($number in ($file.Value | Sort-Object -Unique)) { $counts[$path].Add([string]$number,[long]0) }
}
if ($counts.Count -ne 4 -or $modules.Count -ne $counts.Count) { throw 'Пилот ожидает четыре исходных модуля' }
if ([IO.File]::ReadAllText((Join-Path $run 'baseline\proof.txt')).Trim() -ne 'OK AB') { throw 'Не прошёл контроль без отладчика' }
$cases = if ($Dataset -eq 'joint') { @('AB') } else { @('A','B') }
foreach ($case in $cases) {
    $caseDir = Join-Path $run $case
    if ([IO.File]::ReadAllText((Join-Path $caseDir 'proof.txt')).Trim() -ne "OK $case") { throw "Ошибка выполнения $case" }
    $raw = Read-Json (Join-Path $caseDir 'raw.json')
    $external = @($raw.Data | Where-Object { $_.ModuleId.ModuleType -eq 'ExtMDModule' })
    if (!$external.Count) { throw "Отладчик не вернул внешние модули для $case" }
    foreach ($record in $external) {
        $id = $record.ModuleId
        $match = @($modules | Where-Object {
            ($case -eq 'AB' -or $_.plugin -eq $case) -and $_.objectId -eq $id.ObjectID -and $_.propertyId -eq $id.PropertyID
        })
        if ($match.Count -ne 1) { throw "Невозможно сопоставить $case / $($id.ObjectID) / $($id.PropertyID): кандидатов $($match.Count)" }
        $path = $match[0].source
        foreach ($hit in $record.LineInfo) {
            $frequency = [long]$hit.Frequency
            $number = [string]$hit.LineNo
            if ($frequency -lt 0) { throw "Отрицательная частота $path $number" }
            if ($frequency -eq 0) { continue }
            if (!$counts[$path].Contains($number)) { throw "Исполненная строка вне статического списка: $path $number" }
            $counts[$path][$number] += $frequency
        }
    }
}
$out = [IO.Directory]::CreateDirectory((Join-Path $run ('reports\' + $Dataset))).FullName
$settings = [Xml.XmlWriterSettings]::new()
$settings.Indent = $true
$settings.Encoding = [Text.UTF8Encoding]::new($false)
$xml = [Xml.XmlWriter]::Create((Join-Path $out 'sonar-coverage.xml'),$settings)
$lcov = [Collections.Generic.List[string]]::new()
$summary = [Collections.Generic.List[object]]::new()
try {
    $xml.WriteStartDocument(); $xml.WriteStartElement('coverage'); $xml.WriteAttributeString('version','1')
    foreach ($path in $counts.Keys) {
        $xml.WriteStartElement('file'); $xml.WriteAttributeString('path',$path)
        $lcov.Add('SF:' + $path)
        $hits = 0
        foreach ($number in $counts[$path].Keys) {
            $frequency = $counts[$path][$number]
            $covered = $frequency -gt 0
            if ($covered) { $hits++ }
            $xml.WriteStartElement('lineToCover'); $xml.WriteAttributeString('lineNumber',$number); $xml.WriteAttributeString('covered',[Xml.XmlConvert]::ToString($covered)); $xml.WriteEndElement()
            $lcov.Add("DA:$number,$frequency")
        }
        $xml.WriteEndElement()
        $total = $counts[$path].Count
        $lcov.Add("LF:$total"); $lcov.Add("LH:$hits"); $lcov.Add('end_of_record')
        $summary.Add([pscustomobject]@{source=$path;covered=$hits;lines=$total})
    }
    $xml.WriteEndElement(); $xml.WriteEndDocument()
} finally { $xml.Dispose() }
[IO.File]::WriteAllLines((Join-Path $out 'lcov.info'),$lcov,[Text.UTF8Encoding]::new($false))
$summary | ConvertTo-Json | Set-Content -Encoding UTF8 (Join-Path $out 'summary.json')
$summary | Format-Table -AutoSize
