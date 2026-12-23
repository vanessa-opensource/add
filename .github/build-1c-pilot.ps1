param(
    [ValidateSet('Tests', 'Package')]
    [string]$Scope = 'Tests'
)

$ErrorActionPreference = 'Stop'
$root = (Get-Location).Path
$outputPath = Join-Path $root 'build/1c-pilot'
$cachePath = Join-Path $root 'build/1c-epf-cache'
$logsPath = Join-Path $outputPath 'logs'
$dbPath = Join-Path $env:RUNNER_TEMP 'add-pilot-db'
$compiled = 0
$reused = 0
New-Item -ItemType Directory -Force -Path $logsPath | Out-Null

function Invoke-IbCmd {
    & ibcmd @args 2>&1 | Tee-Object -FilePath (Join-Path $logsPath 'ibcmd.log') -Append
    if ($LASTEXITCODE -ne 0) {
        throw "ibcmd завершился с кодом $LASTEXITCODE."
    }
}

function Install-TestExtension {
    param([string]$Source, [string]$Name)

    $stage = Join-Path $env:RUNNER_TEMP $Name
    Copy-Item -LiteralPath $Source -Destination $stage -Recurse
    try {
        Invoke-IbCmd infobase config extension create "--db-path=$dbPath" "--name=$Name" "--name-prefix=${Name}_" --purpose=customization
        Invoke-IbCmd infobase config extension update "--db-path=$dbPath" "--name=$Name" --safe-mode=no --unsafe-action-protection=no
        Invoke-IbCmd infobase config import "--db-path=$dbPath" "--extension=$Name" $stage
        Invoke-IbCmd infobase config apply "--db-path=$dbPath" "--extension=$Name" --force
    } finally {
        Remove-Item -LiteralPath $stage -Recurse -Force
    }
}

function Get-SourceHash {
    param([System.IO.FileInfo[]]$Files)

    $entries = $Files | Sort-Object FullName -CaseSensitive | ForEach-Object {
        "$([IO.Path]::GetRelativePath($root, $_.FullName)) $((Get-FileHash -LiteralPath $_.FullName).Hash)"
    }
    $bytes = [Text.Encoding]::UTF8.GetBytes($entries -join [Environment]::NewLine)
    [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes))
}

function Copy-Binary {
    param([string]$Source, [string]$Destination)

    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Destination) | Out-Null
    Copy-Item -LiteralPath $Source -Destination $Destination -Force
}

function Build-Processing {
    param([System.IO.FileInfo]$Source, [string]$RelativeOutput)

    $sourceDirectory = Join-Path $Source.DirectoryName $Source.BaseName
    $sourceFiles = @($Source)
    $sourceFiles += @(Get-ChildItem -LiteralPath $sourceDirectory -Recurse -File)
    $hash = "$baseHash/$(Get-SourceHash $sourceFiles)"
    $cachedBinary = Join-Path $cachePath $RelativeOutput
    $cachedHash = "$cachedBinary.sha256"

    if ((Test-Path -LiteralPath $cachedHash) -and
        (Get-Content -LiteralPath $cachedHash -TotalCount 1) -ceq $hash -and
        (Test-Path -LiteralPath $cachedBinary) -and
        (Get-Item -LiteralPath $cachedBinary).Length -gt 0) {
        Write-Host "Из кэша $RelativeOutput"
        $script:reused++
    } else {
        Write-Host "Сборка $RelativeOutput"
        # ibcmd на Windows искажает кириллицу в путях из командной строки.
        $stage = New-Item -ItemType Directory -Path (Join-Path $env:RUNNER_TEMP "add-epf-$([guid]::NewGuid().ToString('N'))")
        $stagedSource = Join-Path $stage.FullName 'source.xml'
        $batchPath = Join-Path $stage.FullName "processing.$($RelativeOutput.Split('.')[-1])"
        try {
            Copy-Item -LiteralPath $Source.FullName -Destination $stagedSource
            Copy-Item -LiteralPath $sourceDirectory -Destination (Join-Path $stage.FullName 'source') -Recurse
            Invoke-IbCmd infobase config import "--db-path=$dbPath" "--out=$batchPath" $stagedSource
            if ((Get-Item -LiteralPath $batchPath).Length -eq 0) {
                throw "Пустая обработка $RelativeOutput."
            }
            Copy-Binary $batchPath $cachedBinary
            Set-Content -LiteralPath $cachedHash -Value $hash
            $script:compiled++
        } finally {
            Remove-Item -LiteralPath $stage.FullName -Recurse -Force
        }
    }

    Copy-Binary $cachedBinary (Join-Path $root $RelativeOutput)
    Copy-Binary $cachedBinary (Join-Path $outputPath "binaries/$RelativeOutput")
}

function Get-ProcessingSources {
    param([string]$Path)

    Get-ChildItem -LiteralPath $Path -Recurse -File -Filter '*.xml' | Where-Object {
        (Test-Path -LiteralPath (Join-Path $_.DirectoryName $_.BaseName) -PathType Container) -and
        (Select-String -LiteralPath $_.FullName -Pattern '<External(DataProcessor|Report) uuid=' -Quiet)
    }
}

function Build-ProcessingTree {
    param([string]$Path, [string]$PackagePath)

    foreach ($source in Get-ProcessingSources $Path) {
        $stagedSource = $source
        $sourceRoot = $root
        if ($PackagePath) {
            $sourceRoot = $PackagePath
            $relativeSource = [IO.Path]::GetRelativePath($PackagePath, $stagedSource.FullName)
            $source = Get-Item -LiteralPath (Join-Path $root $relativeSource)
        }
        $extension = 'epf'
        if (Select-String -LiteralPath $source.FullName -SimpleMatch '<ExternalReport uuid=' -Quiet) {
            $extension = 'erf'
        }
        $binary = Join-Path $stagedSource.Directory.Parent.FullName "$($source.BaseName).$extension"
        $relativeOutput = [IO.Path]::GetRelativePath($sourceRoot, $binary)
        Build-Processing $source $relativeOutput
        if ($PackagePath) {
            Copy-Binary (Join-Path $cachePath $relativeOutput) $binary
            $stagedMetadata = Join-Path $stagedSource.DirectoryName $stagedSource.BaseName
            Remove-Item -LiteralPath $stagedSource.FullName, $stagedMetadata -Recurse -Force
        }
    }
}

$configDir = 'lib/CF/83xddNoSync'
$testExtensions = [ordered]@{
    CIMock = 'lib/cfe/МокТестирование'
    CIMockTests = 'lib/cfe/ТестМоков'
}
$metadataDirs = @($configDir) + @($testExtensions.Values)
$baseHash = Get-SourceHash (Get-ChildItem -LiteralPath $metadataDirs -Recurse -File)
if ($Scope -eq 'Tests') {
    Invoke-IbCmd infobase create "--db-path=$dbPath" --create-database --apply --force
    Invoke-IbCmd infobase config import "--db-path=$dbPath" (Resolve-Path $configDir).Path
    Invoke-IbCmd infobase config apply "--db-path=$dbPath" --force
    foreach ($extension in $testExtensions.GetEnumerator()) {
        Install-TestExtension $extension.Value $extension.Key
    }

    Build-Processing (Get-Item 'epf/xddTestRunner/xddTestRunner.xml') 'xddTestRunner.epf'
    foreach ($path in 'plugins', 'tests/xunit', 'tests/smoke', 'tests/fixtures', 'fixtures') {
        Build-ProcessingTree $path
    }
} else {
    $packagePath = Join-Path $env:RUNNER_TEMP 'add-onec-package'
    $settings = Get-Content -LiteralPath 'ospx/settings.json' -Raw | ConvertFrom-Json
    foreach ($path in $settings.opm_build) {
        $destination = Join-Path $packagePath $path
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $destination) | Out-Null
        Copy-Item -LiteralPath $path -Destination $destination -Recurse
    }
    foreach ($path in $settings.opm_build_exclude) {
        $excluded = Join-Path $packagePath $path
        if (Test-Path -LiteralPath $excluded) {
            Remove-Item -LiteralPath $excluded -Recurse -Force
        }
    }
    foreach ($path in $settings.opm_build) {
        Build-ProcessingTree (Join-Path $packagePath $path) -PackagePath $packagePath
    }
    foreach ($name in 'xddTestRunner', 'bddRunner') {
        Build-Processing (Get-Item -LiteralPath "epf/$name/$name.xml") "$name.epf"
        Copy-Binary (Join-Path $cachePath "$name.epf") (Join-Path $packagePath "$name.epf")
    }
}
Write-Host "${Scope}. Собрано $compiled. Взято из кэша $reused."
