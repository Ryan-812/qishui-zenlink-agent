param(
    [switch]$InstallPython,
    [switch]$DownloadZenLink
)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

function Find-Python {
    if (Get-Command py -ErrorAction SilentlyContinue) { return 'py' }
    if (Get-Command python -ErrorAction SilentlyContinue) { return 'python' }
    return $null
}

$python = Find-Python
if (-not $python -and $InstallPython -and (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host '正在通过 winget 安装 Python 3.12（用户范围）...'
    winget install --id Python.Python.3.12 --exact --scope user --accept-source-agreements --accept-package-agreements
    $python = Find-Python
}

if (-not $python) {
    throw '未找到 Python。请安装 Python 3.11-3.13 后重新运行，或使用：.\install.ps1 -InstallPython'
}

if (-not (Test-Path -LiteralPath '.venv\Scripts\python.exe')) {
    Write-Host '正在创建虚拟环境...'
    & $python -m venv .venv
}

$venvPython = Join-Path $PSScriptRoot '.venv\Scripts\python.exe'
Write-Host '正在升级 pip...'
& $venvPython -m pip install --upgrade pip
Write-Host '正在安装项目依赖...'
& $venvPython -m pip install -r requirements.txt

if ($DownloadZenLink) {
    $zenlinkDir = Join-Path $PSScriptRoot 'tools\ZenLink'
    New-Item -ItemType Directory -Force -Path $zenlinkDir | Out-Null
    Write-Host '正在读取 ZenLink 官方最新 Release...'
    $release = Invoke-RestMethod -Uri 'https://api.github.com/repos/zenvyzenshiro/zenlink/releases/latest' -Headers @{ 'User-Agent' = 'qishui-zenlink-agent-installer' }
    $asset = $release.assets | Where-Object { $_.name -match 'Portable\.exe$' } | Select-Object -First 1
    if (-not $asset) {
        throw '未在 ZenLink 最新 Release 中找到 Portable.exe，请打开官方发布页手动下载。'
    }
    $zenlinkPath = Join-Path $zenlinkDir $asset.name
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zenlinkPath -UseBasicParsing
    $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $zenlinkPath).Hash
    Write-Host ('ZenLink 已下载：' + $zenlinkPath) -ForegroundColor Green
    Write-Host ('ZenLink SHA-256：' + $hash)
    Write-Host '首次运行前请查看 SmartScreen 提示，并确认文件来自官方 Release。'
}

$appleService = Get-Service -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName -match 'Apple Mobile Device|Apple Devices' -or $_.Name -match 'AppleMobileDevice' } |
    Select-Object -First 1

Write-Host ''
Write-Host '安装完成。'
if ($appleService) {
    Write-Host ('已发现 Apple 设备服务：' + $appleService.DisplayName) -ForegroundColor Green
} else {
    Write-Warning '未发现 Apple 设备服务；iPhone 用户请先安装 Microsoft Store 的 Apple Devices，并在 ZenLink 中重新连接。'
}
Write-Host '下一步：先运行 --test，再运行 --dry-run，确认无误后再正式运行。'
