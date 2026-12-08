$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$outputPath = Join-Path $root 'build/1c-pilot'
$packageOutput = Join-Path $outputPath 'package'
$packageLog = Join-Path $outputPath 'logs/opm.log'

$manifest = Get-Content -Raw -Encoding utf8 -LiteralPath (Join-Path $root 'packagedef')
$baseVersion = [regex]::Match($manifest, '(?m)^ВерсияПакета = "(\d+\.\d+\.\d+)";\r?$')
if (!$baseVersion.Success) {
    throw 'В packagedef не найден номер релиза ADD.'
}
$packageVersion = $baseVersion.Groups[1].Value
if ($env:ADD_PACKAGE_SNAPSHOT -eq 'true') {
    $packageVersion += '-SNAPSHOT'
}

$version = '2.2.0'
if ($IsWindows) {
    $distribution = "OneScript-$version-win-x64.zip"
    $hash = 'b12f2c44445e19d5c627f63af5cefd3eb7ad4e36b939bbd49c073e0956928267'
} else {
    $distribution = "OneScript-$version-linux-x64.zip"
    $hash = '3b3b0a96e141d6758b74cbf492d5e5c11823bfd92318caff1aaa19bd500f1df7'
}
$archive = Join-Path $env:RUNNER_TEMP $distribution
$oneScript = Join-Path $env:RUNNER_TEMP 'add-onescript'
Invoke-WebRequest -Uri "https://github.com/EvilBeaver/OneScript/releases/download/v$version/$distribution" -OutFile $archive
if ((Get-FileHash -LiteralPath $archive).Hash -ne $hash) {
    throw 'Контрольная сумма дистрибутива OneScript не совпадает.'
}
Expand-Archive -LiteralPath $archive -DestinationPath $oneScript
$engine = Join-Path $oneScript 'bin/oscript'
if ($IsWindows) {
    $engine += '.exe'
} else {
    & chmod +x $engine
}

$env:ADD_PREBUILT_PACKAGE = Join-Path $env:RUNNER_TEMP 'add-onec-package'
try {
    & $engine (Join-Path $oneScript 'lib/opm/src/cmd/opm.os') build . 2>&1 |
        Tee-Object -FilePath $packageLog
    if ($LASTEXITCODE -ne 0) {
        throw "OPM завершился с кодом $LASTEXITCODE."
    }
} finally {
    Remove-Item Env:ADD_PREBUILT_PACKAGE
}

New-Item -ItemType Directory -Force -Path $packageOutput | Out-Null
foreach ($extension in 'ospx', 'zip') {
    $packages = @(Get-ChildItem -LiteralPath $root -File -Filter "add-*.$extension")
    if ($packages.Count -ne 1) {
        throw "Ожидается один файл add-*.$extension. Найдено $($packages.Count)."
    }
    $package = $packages[0]
    if ($package.BaseName -cne "add-$packageVersion") {
        throw "OPM создал $($package.Name), ожидается add-$packageVersion.$extension."
    }
    Move-Item -LiteralPath $package.FullName -Destination $packageOutput
    $zip = [IO.Compression.ZipFile]::OpenRead((Join-Path $packageOutput $package.Name))
    try {
        $requiredEntries = if ($extension -eq 'ospx') {
            'opm-metadata.xml', 'content.zip'
        } else {
            'xddTestRunner.epf', 'bddRunner.epf', 'tools/JSON/xUnitParams.json'
        }
        foreach ($entryName in $requiredEntries) {
            $entry = $zip.GetEntry($entryName)
            if ($null -eq $entry -or $entry.Length -eq 0) {
                throw "В архиве $($package.Name) отсутствует или пуст файл $entryName."
            }
        }
        if ($extension -eq 'ospx') {
            $stream = $zip.GetEntry('opm-metadata.xml').Open()
            try {
                $metadata = [xml]::new()
                $metadata.Load($stream)
                $rootNode = $metadata.DocumentElement
                if ($rootNode['name', $rootNode.NamespaceURI].InnerText -cne 'add' -or
                    $rootNode['version', $rootNode.NamespaceURI].InnerText -cne $packageVersion) {
                    throw "Имя или версия в opm-metadata.xml не соответствуют $($package.Name)."
                }
                if ($rootNode['repo-address', $rootNode.NamespaceURI].InnerText -notmatch '^https?://') {
                    throw 'Для первой публикации в OpenHub нужен адрес репозитория в opm-metadata.xml.'
                }
            } finally {
                $stream.Dispose()
            }
        }
    } finally {
        $zip.Dispose()
    }
}
