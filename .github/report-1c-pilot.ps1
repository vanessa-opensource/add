$ErrorActionPreference = 'Stop'
$outputPath = Join-Path (Get-Location) 'build/1c-pilot'
$statusRows = @()
$issues = [System.Collections.Generic.List[string]]::new()
$failures = [System.Collections.Generic.List[string]]::new()

foreach ($suite in 'xunit', 'smoke') {
    $junitPath = Join-Path $outputPath "junit/$suite"
    $allurePath = Join-Path $outputPath "allure-results/$suite"
    $suiteResults = [xml]'<?xml version="1.0" encoding="UTF-8"?><testsuites><testsuite/></testsuites>'
    $suiteNode = $suiteResults.SelectSingleNode('/testsuites/testsuite')
    $suiteNode.SetAttribute('name', "tests/$suite")
    $passed = $failed = $errors = $skipped = $allureCount = 0

    if (Test-Path -LiteralPath $junitPath) {
        foreach ($file in Get-ChildItem -LiteralPath $junitPath -Filter '*-result.xml' -File) {
            $result = [xml]::new()
            $result.Load($file.FullName)
            $cases = $result.SelectNodes('//testcase')
            if ($cases.Count -eq 0) {
                $issues.Add("tests/$suite. Нет тестов в $($file.Name).")
            }
            foreach ($case in $cases) {
                switch ($case.GetAttribute('status')) {
                    'passed' { $passed++ }
                    'skipped' { $skipped++ }
                    'failure' { $failed++ }
                    default { $errors++ }
                }
                $problem = $case.SelectSingleNode('./failure | ./error')
                if ($null -ne $problem -or $case.GetAttribute('status') -notin 'passed', 'skipped') {
                    $description = if ($null -ne $problem) { $problem.GetAttribute('message') }
                    if (-not $description) { $description = $case.GetAttribute('status') }
                    $failures.Add("tests/$suite / $($case.GetAttribute('classname')) / $($case.GetAttribute('name')) — $description")
                }
                [void]$suiteNode.AppendChild($suiteResults.ImportNode($case, $true))
            }
        }
        foreach ($entry in @{ tests = $suiteNode.ChildNodes.Count; failures = $failed; errors = $errors; skipped = $skipped }.GetEnumerator()) {
            $suiteNode.SetAttribute($entry.Key, [string]$entry.Value)
            $suiteResults.DocumentElement.SetAttribute($entry.Key, [string]$entry.Value)
        }
        $suiteResults.Save((Join-Path $junitPath 'report.xml'))
    }
    if (Test-Path -LiteralPath $allurePath) {
        # The runner writes both streamed and final results with different UUIDs.
        $seen = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
        foreach ($file in Get-ChildItem -LiteralPath $allurePath -Filter '*-result.json' -File) {
            try {
                $result = Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json -AsHashtable
                if (-not $result.name -or -not $result.uuid -or -not $result.status) {
                    throw 'нет имени, UUID или статуса'
                }
                $result.Remove('uuid')
                if (-not $seen.Add(($result | ConvertTo-Json -Depth 100 -Compress))) {
                    Remove-Item -LiteralPath $file.FullName
                    continue
                }
                $allureCount++
                if ($result.status -notin 'passed', 'skipped') {
                    $issues.Add("tests/$suite. Allure $($result.name) ($($result.status)).")
                }
            } catch {
                $issues.Add("tests/$suite. Ошибка обработки Allure $($file.Name) — $_")
            }
        }
    }

    $statusRows += "| tests/$suite | $passed | $failed | $errors | $skipped | $allureCount |"
    if (($passed + $failed + $errors) -eq 0 -or $allureCount -eq 0) {
        $issues.Add("tests/$suite. Нет выполненных тестов в JUnit или Allure.")
    }
    if ($suiteNode.ChildNodes.Count -ne $allureCount) {
        $issues.Add("tests/$suite. Число результатов JUnit и Allure различается.")
    }
    $exitCode = Join-Path $outputPath "logs/$suite-exit-code.txt"
    if (-not (Test-Path -LiteralPath $exitCode) -or [IO.File]::ReadAllText($exitCode).Trim() -ne '0') {
        $issues.Add("tests/$suite. Файл результата 1С отсутствует или содержит ненулевой код.")
    }
    $clientLog = Join-Path $outputPath "logs/$suite.log"
    if ((Test-Path -LiteralPath $clientLog) -and
        (Select-String -LiteralPath $clientLog -SimpleMatch -Pattern 'Не удалось загрузить файл' -Quiet)) {
        $issues.Add("tests/$suite. Есть ошибки загрузки обработок. См. журнал $suite.log.")
    }
}

$header = @(
    '## Тесты Vanessa-ADD'
    ''
    '| Набор | Пройдено | Провалы | Ошибки | Пропущено | Записей Allure |'
    '| --- | ---: | ---: | ---: | ---: | ---: |'
)
$summary = $header + $statusRows
New-Item -ItemType Directory -Force -Path $outputPath | Out-Null
if ($issues.Count -gt 0 -or $failures.Count -gt 0) {
    $problemLog = @($failures) + @($issues)
    $problemLog | Set-Content -LiteralPath (Join-Path $outputPath 'test-errors.txt')
    $summary += @('', '### Ошибки', '')
    foreach ($problem in ($problemLog | Select-Object -First 30)) {
        $description = ($problem -split '\r?\n' | Select-Object -First 2) -join ' '
        $summary += '- ' + [System.Net.WebUtility]::HtmlEncode($description).Replace('[', '\[')
    }
    $summary += @('', 'Полные сообщения находятся в `test-errors.txt` в артефакте.')
}
$summary | Set-Content -LiteralPath (Join-Path $outputPath 'test-summary.md')
if ($env:GITHUB_STEP_SUMMARY) {
    $summary | Add-Content -LiteralPath $env:GITHUB_STEP_SUMMARY
}
$statusRows | Write-Host
if ($issues.Count -gt 0 -or $failures.Count -gt 0) {
    throw 'Есть ошибки тестирования Vanessa-ADD. См. сводку и артефакт.'
}
