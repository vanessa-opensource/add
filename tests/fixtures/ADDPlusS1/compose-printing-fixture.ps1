param(
    [Parameter(Mandatory = $true)]
    [string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
$SourceRoot = [System.IO.Path]::GetFullPath($PSScriptRoot).TrimEnd([System.IO.Path]::DirectorySeparatorChar)
$OutputPath = [System.IO.Path]::GetFullPath($OutputDirectory)
if ($OutputPath.Equals($SourceRoot, [System.StringComparison]::OrdinalIgnoreCase) -or
    $OutputPath.StartsWith($SourceRoot + [System.IO.Path]::DirectorySeparatorChar, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw 'Каталог результата должен находиться вне исходников fixture ADDPlusS1.'
}
if (Test-Path -LiteralPath $OutputPath) {
    throw 'Каталог результата уже существует. Укажите новый отдельный каталог.'
}

Copy-Item -LiteralPath (Join-Path $SourceRoot 'cf') -Destination $OutputPath -Recurse
$OverlayDirectory = Join-Path $SourceRoot 'printing-overlay'
foreach ($SourceFile in Get-ChildItem -LiteralPath $OverlayDirectory -File -Recurse) {
    $RelativePath = $SourceFile.FullName.Substring($OverlayDirectory.Length + 1)
    $TargetFile = Join-Path $OutputPath $RelativePath
    $TargetParent = Split-Path -Parent $TargetFile
    New-Item -ItemType Directory -Path $TargetParent -Force | Out-Null
    Copy-Item -LiteralPath $SourceFile.FullName -Destination $TargetFile -Force
}
Write-Output $OutputPath
