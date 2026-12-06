$ErrorActionPreference = 'Stop'
$Repo = if ($env:DONUT_REPO) { $env:DONUT_REPO } else { 'https://github.com/NotIND/donut-manager-v27.git' }
$Root = Join-Path $HOME 'donut-manager'
function Refresh-Path { $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User') + ';' + $env:Path }
if (-not (Get-Command git -ErrorAction SilentlyContinue)) { winget install --id Git.Git -e --accept-package-agreements --accept-source-agreements; if ($LASTEXITCODE -ne 0) { throw 'Git installation failed.' }; Refresh-Path }
if (-not (Get-Command node -ErrorAction SilentlyContinue) -or [int]((node --version).TrimStart('v').Split('.')[0]) -lt 24) { winget install --id OpenJS.NodeJS.LTS -e --accept-package-agreements --accept-source-agreements; if ($LASTEXITCODE -ne 0) { throw 'Node installation failed.' }; Refresh-Path }
if (Test-Path (Join-Path $Root '.git')) { $Origin = git -C $Root remote get-url origin; if ($LASTEXITCODE -ne 0 -or $Origin -ne $Repo) { throw 'Unexpected Git origin; inspect manually.' }; git -C $Root pull --ff-only } elseif (Test-Path $Root) { throw "$Root already exists and is not a Git checkout. Rename it privately first." } else { git clone $Repo $Root }
if ($LASTEXITCODE -ne 0) { throw 'Git operation failed.' }
Set-Location $Root
& (Join-Path $Root 'start.cmd')
exit $LASTEXITCODE
