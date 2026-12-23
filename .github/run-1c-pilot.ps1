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
    param([string]$Suite)

    $suitePath = Join-Path $root "tests/$Suite"
    $junitPath = Join-Path $outputPath "junit/$Suite"
    $allurePath = Join-Path $outputPath "allure-results/$Suite"
    New-Item -ItemType Directory -Force -Path $junitPath, $allurePath | Out-Null

    $logPath = Join-Path $logsPath "$Suite-tests.log"
    $profile = if ($Suite -eq 'smoke') { 'xUnitParams-83xdd.json' } else { 'xUnitParams.json' }
    $config = Get-Content -LiteralPath "tools/JSON/$profile" -Raw | ConvertFrom-Json -AsHashtable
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
        'xddTestClient ::47001'
        "xddRun ЗагрузчикКаталога $pathQuote$suitePath$pathQuote"
        "xddReport ГенераторОтчетаJUnitXML $pathQuote$junitReport$pathQuote"
        "xddReport ГенераторОтчетаAllureXMLВерсия2 $pathQuote$allurePath$pathQuote"
        "xddExitCodePath ГенерацияКодаВозврата $pathQuote$exitCodePath$pathQuote"
        'xddShutdown'
    ) -join ';'

    Write-Host "Тесты tests/$Suite. Профиль $profile."
    $options = @('/NAdmin', '/TestManager', '/DisplayAllFunctions', '/iTaxi',
        '/Execute', (Join-Path $root 'xddTestRunner.epf'))
    Invoke-ThinClient -Name $Suite -Parameters "$parameters;" -Options $options -TimeoutSeconds 420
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
    foreach ($suite in 'xunit', 'smoke') {
        try {
            Invoke-TestSuite $suite
        } catch {
            $failedSuites += $suite
            Write-Warning $_
        }
    }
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
