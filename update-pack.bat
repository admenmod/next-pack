<# :
@echo off
chcp 65001 > nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression ([System.IO.File]::ReadAllText('%~f0', [System.Text.Encoding]::UTF8))"
exit /b
#>

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
if (-not $ScriptDir) { $ScriptDir = Get-Location }

$ConfigFile = Join-Path $ScriptDir "packwiz-updater.conf.json"
$BootstrapJar = "packwiz-installer-bootstrap.jar"

$GhHost = "https://github.com"
$BootstrapPath = "/packwiz/packwiz-installer-bootstrap/releases/latest/download/packwiz-installer-bootstrap.jar"
$BootstrapUrl = "$GhHost$BootstrapPath"

Write-Host "=== Packwiz Auto-Updater ===" -ForegroundColor Green

if (Test-Path $ConfigFile) {
    $Config = Get-Content $ConfigFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $PackUrl = $Config.PackUrl
    $GameDir = $Config.GameDir
} else {
    Write-Host "Первый запуск! Настроим параметры (сохранятся в packwiz-updater.conf.json).`n" -ForegroundColor Yellow
    $PackUrl = (Read-Host "1. Вставь прямую (Raw) ссылку на pack.toml").Trim()
    
    Write-Host "`n2. Укажи папку сборки (можно просто перетащить папку в это окно мышкой)" -ForegroundColor Cyan
    $GameDir = (Read-Host "Путь к папке (или нажми Enter, если скрипт уже лежит в папке сборки)").Trim(' "''')
    
    if ([string]::IsNullOrWhiteSpace($GameDir)) {
        $GameDir = $ScriptDir
    }

    $Config = @{
        PackUrl = $PackUrl
        GameDir = $GameDir
    }
    $Config | ConvertTo-Json | Set-Content $ConfigFile -Encoding UTF8
    Write-Host "Настройки сохранены!`n" -ForegroundColor Green
}

if (-not (Test-Path $GameDir)) {
    New-Item -ItemType Directory -Path $GameDir -Force | Out-Null
}
Set-Location $GameDir

Write-Host "Проверяем метаданные сборки..."
try {
    $TomlContent = (Invoke-WebRequest -Uri $PackUrl -UseBasicParsing).Content
} catch {
    Write-Host "Ошибка: не удалось скачать pack.toml. Проверь ссылку или интернет." -ForegroundColor Red
    Read-Host "Нажми Enter для выхода"
    exit 1
}

$PackName = if ($TomlContent -match '(?m)^name\s*=\s*"([^"]+)"') { $Matches[1] } else { "Unknown" }
$McVersion = if ($TomlContent -match '(?m)^minecraft\s*=\s*"([^"]+)"') { $Matches[1] } else { "Unknown" }

Write-Host "Сборка: " -NoNewline
Write-Host $PackName -ForegroundColor Green -NoNewline
Write-Host " | Minecraft: " -NoNewline
Write-Host $McVersion -ForegroundColor Green

$RequiredJava = "17"
if ($McVersion -match '^1\.(20\.[5-9]|21)') {
    $RequiredJava = "21"
} elseif ($McVersion -match '^1\.(16|12)') {
    $RequiredJava = "8"
}

$JavaBin = $null
$SearchPaths = @(
    "$env:APPDATA\.tlauncher\jvms",
    "$env:APPDATA\.minecraftuntime",
    "$env:LOCALAPPDATA\Programs"
)

foreach ($Base in $SearchPaths) {
    if (Test-Path $Base) {
        $Found = Get-ChildItem -Path $Base -Recurse -Filter "java.exe" -ErrorAction SilentlyContinue |
                 Where-Object { $_.FullName -match "($RequiredJava|jre-gamma|jre-delta)" } |
                 Select-Object -First 1
        if ($Found) {
            $JavaBin = $Found.FullName
            break
        }
    }
}

if (-not $JavaBin) {
    $GlobalJava = Get-Command "java" -ErrorAction SilentlyContinue
    if ($GlobalJava) { $JavaBin = $GlobalJava.Source }
}

if (-not $JavaBin) {
    Write-Host "Ошибка: Java $RequiredJava не найдена! Убедись, что Java установлена или ты запускал Minecraft $McVersion в лаунчере." -ForegroundColor Red
    Read-Host "Нажми Enter для выхода"
    exit 1
}

if (-not (Test-Path $BootstrapJar)) {
    Write-Host "Скачиваем $BootstrapJar..."
    Invoke-WebRequest -Uri $BootstrapUrl -OutFile $BootstrapJar -UseBasicParsing
}

Write-Host "Синхронизация модов..." -ForegroundColor Yellow
& $JavaBin -jar $BootstrapJar -g -s client $PackUrl

Write-Host "`nГотово! Сборка актуальна, можно запускать игру." -ForegroundColor Green
Read-Host "Нажми Enter для выхода"
