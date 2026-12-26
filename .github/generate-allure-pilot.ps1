$ErrorActionPreference = 'Stop'
$outputPath = Join-Path (Get-Location) 'build/1c-pilot'
$results = @(foreach ($suite in 'xunit', 'smoke') {
    $suitePath = Join-Path $outputPath "allure-results/$suite"
    if ((Test-Path -LiteralPath $suitePath) -and (Get-ChildItem -LiteralPath $suitePath -Filter '*-result.json' -File)) {
        $suitePath
    }
})
if ($results.Count -eq 0) {
    throw 'Для Allure нет результатов тестирования.'
}

$version = '2.46.1'
$archive = Join-Path $env:RUNNER_TEMP 'allure.zip'
$hash = 'd25c519bbde940dc953cff8901130ce18b73013dc19a8f8b90b8b4b1c5eb252f'
Invoke-WebRequest -Uri "https://github.com/allure-framework/allure2/releases/download/$version/allure-$version.zip" -OutFile $archive
if ((Get-FileHash -LiteralPath $archive).Hash -ne $hash) {
    throw 'Контрольная сумма дистрибутива Allure не совпадает.'
}
Expand-Archive -LiteralPath $archive -DestinationPath $env:RUNNER_TEMP
$allure = Join-Path $env:RUNNER_TEMP "allure-$version/bin/allure"
if ($IsWindows) {
    $allure += '.bat'
} else {
    & chmod +x $allure
}
$reportPath = Join-Path $outputPath 'allure-report'
& $allure generate @results --single-file --output $reportPath
$reportFile = Join-Path $reportPath 'index.html'
if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $reportFile) -or (Get-Item -LiteralPath $reportFile).Length -eq 0) {
    throw 'Не удалось собрать статический отчёт Allure.'
}
$summary = @('', 'Отчёт Allure можно открыть в браузере из `allure-report/index.html` в артефакте.')
$summary | Add-Content -LiteralPath (Join-Path $outputPath 'test-summary.md')
if ($env:GITHUB_STEP_SUMMARY) {
    $summary | Add-Content -LiteralPath $env:GITHUB_STEP_SUMMARY
}
