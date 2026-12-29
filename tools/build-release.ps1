param(
    [Parameter(Mandatory)][ValidatePattern('^\d+\.\d+\.\d+$')][string]$Version
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$name = "document-ingest-v$Version"
$zip = Join-Path $dist "$name.zip"
$sum = Join-Path $dist "$name.sha256"
if ((Test-Path -LiteralPath $zip) -or (Test-Path -LiteralPath $sum)) {
    throw "Release files already exist for $Version"
}
$changes = git -C $root status --porcelain
if ($LASTEXITCODE -ne 0 -or $changes) { throw 'Build from a clean Git checkout' }
git -C $root archive --format=zip --prefix=document-ingest/ "--output=$zip" HEAD -- SKILL.md scripts README.md LICENSE
if ($LASTEXITCODE -ne 0) { throw 'git archive failed' }
$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
[IO.File]::WriteAllText($sum, "$hash  $name.zip`n", [Text.Encoding]::ASCII)
Write-Output $zip, $sum
