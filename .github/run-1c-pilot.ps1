$ErrorActionPreference = 'Stop'

$root = (Get-Location).Path
$outputPath = Join-Path $root 'build/1c-pilot'
$logsPath = Join-Path $outputPath 'logs'
$dbPath = Join-Path $env:RUNNER_TEMP 'add-pilot-db'
$eventLogPath = Join-Path $logsPath 'event-log'
$connectionPort = 8314
$connectionArguments = @('/WS', "http://127.0.0.1:$connectionPort")
$serverArguments = @("--db-path=""$dbPath""", "--log-data=""$eventLogPath""", '--http-address=127.0.0.1')

function Invoke-ThinClient {
    param([string]$Name, [string]$Parameters, [string[]]$Options, [int]$TimeoutSeconds)

    $startInfo = [System.Diagnostics.ProcessStartInfo]::new((Get-Command 1cv8c).Source)
    $startInfo.UseShellExecute = $false
    $arguments = @('ENTERPRISE') + $connectionArguments + @(
        '/Lru', '/VLru',
        '/DisableStartupDialogs', '/DisableStartupMessages', '/DisableUnrecoverableErrorMessage',
        '/Out', (Join-Path $logsPath "$Name.log")
    ) + $Options

    if ($IsWindows) {
        $quotedArguments = $arguments | ForEach-Object {
            if ($_ -match '\s') { '"' + $_ + '"' } else { $_ }
        }
        $startInfo.Arguments = ($quotedArguments -join ' ') + ' /C "' + $Parameters.Replace('"', '""') + '"'
    } else {
        foreach ($argument in ($arguments + "/C$Parameters")) {
            $startInfo.ArgumentList.Add($argument)
        }
    }

    $client = [System.Diagnostics.Process]::Start($startInfo)
    try {
        if (-not $client.WaitForExit($TimeoutSeconds * 1000)) {
            throw "$Name не завершился за $TimeoutSeconds сек. Заголовок окна «$($client.MainWindowTitle)»."
        }
        if ($client.ExitCode -ne 0) {
            throw "$Name завершился с кодом $($client.ExitCode)."
        }
    } finally {
        if (-not $client.HasExited) {
            $client.Kill($true)
            $client.WaitForExit()
        }
        $client.Dispose()
    }
}

function Invoke-TestSuite {
    param([string]$Suite, [hashtable]$ReadingOptions, [string[]]$ExpectedObjects)

    $suitePath = Join-Path $root "tests/$Suite"
    $junitPath = Join-Path $outputPath "junit/$Suite"
    $allurePath = Join-Path $outputPath "allure-results/$Suite"
    New-Item -ItemType Directory -Force -Path $junitPath, $allurePath | Out-Null

    $logPath = Join-Path $logsPath "$Suite-tests.log"
    $profile = if ($Suite -eq 'xunit') { 'xUnitParams.json' } else { 'xUnitParams-83xdd.json' }
    $config = Get-Content -LiteralPath "tools/JSON/$profile" -Raw | ConvertFrom-Json -AsHashtable
    $loader = 'ЗагрузчикКаталога'
    if ($Suite -eq 'empty') {
        $loader = 'ЗагрузчикФайла'
        $test = 'Тесты_ПроверкаУстаревшихТиповДанных'
        $suitePath = Join-Path $root "tests/smoke/$test.epf"
        $config[$test]['Используется'] = $true
        $config[$test]['ОтборПоПрефиксу'] = $true
        $config[$test]['Префикс'] = 'ADD_НетТакихОбъектов_'
    }
    if ($ReadingOptions) {
        $loader = 'ЗагрузчикФайла'
        $test = 'ПроверкаЧтенияНеАдминистраторами'
        $suitePath = Join-Path $root "tests/smoke/$test.epf"
        $config[$test] = $ReadingOptions
    }
    $config['ИмяФайлаЛогВыполненияСценариев'] = $logPath
    $configPath = Join-Path $env:RUNNER_TEMP "add-$Suite-config.json"
    $config | ConvertTo-Json -Depth 100 | Set-Content -LiteralPath $configPath

    # На GitHub-hosted Ubuntu пути без пробелов. Кавычки внутри /C приводят к отказу входа.
    $pathQuote = if ($IsWindows) { '"' } else { '' }
    $junitReport = Join-Path $junitPath 'report.xml'
    $exitCodePath = Join-Path $logsPath "$Suite-exit-code.txt"
    $parameters = @(
        "workspaceRoot $pathQuote$root$pathQuote"
        "xddConfig $pathQuote$configPath$pathQuote"
        if ($Suite -ne 'empty' -and -not $ReadingOptions) { 'xddTestClient ::47001' }
        "xddRun $loader $pathQuote$suitePath$pathQuote"
        "xddReport ГенераторОтчетаJUnitXML $pathQuote$junitReport$pathQuote"
        "xddReport ГенераторОтчетаAllureXMLВерсия2 $pathQuote$allurePath$pathQuote"
        "xddExitCodePath ГенерацияКодаВозврата $pathQuote$exitCodePath$pathQuote"
        'xddShutdown'
    ) -join ';'

    Write-Host "Тесты $suitePath. Профиль $profile."
    $options = @('/NAdmin', '/TestManager', '/DisplayAllFunctions', '/iTaxi',
        '/Execute', (Join-Path $root 'xddTestRunner.epf'))
    Invoke-ThinClient -Name $Suite -Parameters "$parameters;" -Options $options -TimeoutSeconds 420

    if ($ReadingOptions) {
        if ([IO.File]::ReadAllText($exitCodePath).Trim() -ne '0') {
            throw "$Suite. Проверка чтения должна завершаться с кодом 0."
        }
        if ($ReadingOptions['Используется'] -eq $false) {
            $junit = [xml]::new()
            $junit.Load($junitReport)
            $cases = $junit.SelectNodes('//testcase')
            if ($cases.Count -ne 1 -or -not $junit.SelectSingleNode('//testcase/skipped[contains(@message, "0 тестов")]')) {
                throw "$Suite. Выключенная проверка чтения должна дать пустой набор."
            }
        } else {
            $cases = @(foreach ($file in Get-ChildItem -LiteralPath $junitPath -Filter '*-result.xml' -File) {
                $junit = [xml]::new()
                $junit.Load($file.FullName)
                $junit.SelectNodes('//testcase')
            })
            $names = @($cases | ForEach-Object { $_.GetAttribute('name') })
            $roleChecks = @($names | Where-Object { $_ -like 'Есть роли с полными/администраторскими полномочиями чтения*' })
            $actualObjects = @($names | Where-Object { $_ -notin $roleChecks } | ForEach-Object { $_.Split(':')[0] })
            $failedCases = @($cases | Where-Object { $_.GetAttribute('status') -ne 'passed' })
            $actualList = ($actualObjects | Sort-Object) -join ','
            $expectedList = ($ExpectedObjects | Sort-Object) -join ','
            if ($failedCases.Count -gt 0 -or $roleChecks.Count -ne 1 -or $actualList -cne $expectedList) {
                throw "$Suite. Ожидались объекты $($ExpectedObjects -join ', '). Получены $($actualObjects -join ', ')."
            }
        }
    }

    if ($Suite -eq 'empty') {
        if ([IO.File]::ReadAllText($exitCodePath).Trim() -ne '0') {
            throw 'Пустой набор xUnit должен завершаться с кодом 0.'
        }
        $xmlFiles = @(Get-ChildItem -LiteralPath $junitPath -Filter '*.xml' -File)
        if ($xmlFiles.Count -ne 1) { throw "Для пустого набора в JUnit ожидается один файл, получено $($xmlFiles.Count)." }
        $junit = [xml]::new()
        $junit.Load($junitReport)
        $summary = $junit.SelectSingleNode('/testsuites[@tests="1" and @skipped="1" and @errors="0" and @failures="0"]')
        $skip = $junit.SelectSingleNode('//testcase[@status="skipped"]/skipped[contains(@message, "0 тестов")]')
        if (-not $summary -or $junit.SelectNodes('//testcase').Count -ne 1 -or -not $skip) {
            throw 'Для пустого набора в JUnit ожидается один пропуск с причиной «0 тестов».'
        }
        $files = @(Get-ChildItem -LiteralPath $allurePath -Filter '*-result.json' -File)
        if ($files.Count -ne 1) { throw "Для пустого набора в Allure ожидается один результат, получено $($files.Count)." }
        $result = Get-Content -LiteralPath $files[0].FullName -Raw | ConvertFrom-Json
        if ($result.status -ne 'skipped' -or $result.statusDetails.message -notlike '*0 тестов*') {
            throw 'Для пустого набора в Allure ожидается пропуск с причиной «0 тестов».'
        }
    }
}

# Настройка действует в новой виртуальной машине runner, где запускаются обработки репозитория.
$platformConf = if ($IsWindows) {
    Join-Path $env:ProgramFiles '1cv8/conf'
} else {
    Join-Path $HOME '.1cv8/1C/1cv8/conf'
}
New-Item -ItemType Directory -Force -Path $platformConf | Out-Null
Add-Content -LiteralPath (Join-Path $platformConf 'conf.cfg') -Encoding utf8NoBOM -Value "`nDisableUnsafeActionProtection=.*"
if (-not $IsWindows) {
    $techLogPath = Join-Path $logsPath 'tech-log'
    @"
<config xmlns="http://v8.1c.ru/v8/tech-log">
  <log location="$techLogPath" history="1">
    <event><eq property="name" value="excp"/></event>
    <property name="all"/>
  </log>
</config>
"@ | Set-Content -LiteralPath (Join-Path $platformConf 'logcfg.xml') -Encoding utf8NoBOM
}

$serverOptions = @{
    ArgumentList = $serverArguments
    RedirectStandardOutput = Join-Path $logsPath 'ibsrv.log'
    RedirectStandardError = Join-Path $logsPath 'ibsrv-errors.log'
}
$server = Start-Process ibsrv -PassThru @serverOptions

try {
    $ready = $false
    for ($attempt = 0; $attempt -lt 30 -and -not $server.HasExited; $attempt++) {
        $connection = [System.Net.Sockets.TcpClient]::new()
        try {
            $connection.Connect('127.0.0.1', $connectionPort)
            $ready = $true
            break
        } catch [System.Net.Sockets.SocketException] {
            Start-Sleep -Seconds 1
        } finally {
            $connection.Dispose()
        }
    }

    if (-not $ready) {
        throw "Автономный сервер 1С не открыл порт $connectionPort. См. журналы ibsrv."
    }

    Invoke-ThinClient -Name 'admin' -Parameters 'AdminCreate' -TimeoutSeconds 60
    $failedSuites = @()
    foreach ($suite in 'xunit', 'smoke', 'empty') {
        try {
            Invoke-TestSuite $suite
        } catch {
            $failedSuites += $suite
            Write-Warning $_
        }
    }
    # ПланСчетов1 попадает в набор как зависимость ПростойСправочник2.
    $readingOptions = @{
        'Используется' = $true
        'ПривилегированныеРоли' = @('ПолныеПрава')
        'ИсключенияПоИмениМетаданных' = @('ПростойСправочник')
        'ПроверятьТолькоЭтиОбъекты' = @{
            'Справочник' = @('ПростойСправочник*')
        }
        'ДополнятьЗависимымиОбъектами' = $true
    }
    Invoke-TestSuite 'reading-legacy' $readingOptions @(
        'Справочник.ПростойСправочник2', 'Справочник.ПростойСправочник3', 'ПланСчетов.ПланСчетов1'
    )
    $readingOptions['ОтборПоПрефиксу'] = $true
    $readingOptions['Префикс'] = 'простойСПРАВОЧНИК2'
    Invoke-TestSuite 'reading-prefix' $readingOptions @('Справочник.ПростойСправочник2')
    $readingOptions['Используется'] = $false
    Invoke-TestSuite 'reading-disabled' $readingOptions
    if ($failedSuites.Count -gt 0) {
        throw "Не завершены наборы тестов $($failedSuites -join ', '). См. журналы 1С."
    }
} finally {
    if (-not $server.HasExited) {
        $server.Kill()
        $server.WaitForExit()
    }
    $server.Dispose()
}
