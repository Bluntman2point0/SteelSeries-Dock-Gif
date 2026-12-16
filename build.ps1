<#
    Builds a self-contained "OLED Studio.exe".

    Requirements: PowerShell 5+ and internet access on first run (to fetch the
    portable AutoHotkey 1.1 toolchain and, if missing, FFmpeg/FFprobe).
    Everything is downloaded into .build-tools / the project folder and is never
    installed system-wide.
#>
$ErrorActionPreference = 'Stop'

$Root      = Split-Path -Parent $MyInvocation.MyCommand.Path
$Tools     = Join-Path $Root '.build-tools'
$AhkDir    = Join-Path $Tools 'ahk'
$AhkZip    = Join-Path $Tools 'AutoHotkey_1.1.37.02.zip'
$Ahk2Exe   = Join-Path $AhkDir 'Compiler\Ahk2Exe.exe'
$Base      = Join-Path $AhkDir 'Compiler\Unicode 64-bit.bin'
$OutDir    = Join-Path $Root 'dist'
$Out       = Join-Path $OutDir 'OLED Studio.exe'

New-Item -ItemType Directory -Force -Path $Tools, $OutDir | Out-Null

# --- Portable AutoHotkey 1.1.37.02 (official zip, hash verified) ----------------
if (-not (Test-Path $Ahk2Exe)) {
    Write-Host 'Downloading portable AutoHotkey 1.1.37.02 ...'
    Invoke-WebRequest -Uri 'https://www.autohotkey.com/download/1.1/AutoHotkey_1.1.37.02.zip' -OutFile $AhkZip -UseBasicParsing
    $hash = (Get-FileHash $AhkZip -Algorithm SHA256).Hash
    if ($hash -ne '6F3663F7CDD25063C8C8728F5D9B07813CED8780522FD1F124BA539E2854215F') {
        throw "AutoHotkey zip hash mismatch: $hash"
    }
    Expand-Archive -Path $AhkZip -DestinationPath $AhkDir -Force
}

# --- FFmpeg / FFprobe ----------------------------------------------------------
foreach ($tool in 'ffmpeg.exe', 'ffprobe.exe') {
    $dest = Join-Path $Root $tool
    if (Test-Path $dest) { continue }
    if (-not (Test-Path (Join-Path $Tools 'ffmpeg.zip'))) {
        Write-Host 'Downloading FFmpeg (essentials build) ...'
        Invoke-WebRequest -Uri 'https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip' -OutFile (Join-Path $Tools 'ffmpeg.zip') -UseBasicParsing
        Expand-Archive -Path (Join-Path $Tools 'ffmpeg.zip') -DestinationPath (Join-Path $Tools 'ffmpeg') -Force
    }
    $found = Get-ChildItem -Path (Join-Path $Tools 'ffmpeg') -Filter $tool -Recurse | Select-Object -First 1
    if (-not $found) { throw "Could not find $tool in the downloaded FFmpeg archive" }
    Copy-Item $found.FullName $dest
}

# --- Sanity checks -------------------------------------------------------------
foreach ($need in 'OLED Studio.ahk', 'ggoled.exe', 'webp2gif.exe', 'ffmpeg.exe', 'ffprobe.exe', 'original_icon.ico') {
    if (-not (Test-Path (Join-Path $Root $need))) { throw "Missing required file: $need" }
}

# --- Compile -------------------------------------------------------------------
Write-Host 'Compiling OLED Studio.exe ...'
& $Ahk2Exe /in (Join-Path $Root 'OLED Studio.ahk') /out $Out /base $Base /icon (Join-Path $Root 'original_icon.ico') /silent verbose
if ($LASTEXITCODE -ne 0) { throw "Ahk2Exe failed with exit code $LASTEXITCODE" }
Write-Host "Done: $Out ($([math]::Round((Get-Item $Out).Length / 1MB, 1)) MB)"

# --- Verify --------------------------------------------------------------------
$log = Join-Path $env:TEMP 'oled_studio_selftest.txt'
Remove-Item $log -Force -ErrorAction SilentlyContinue
Start-Process -FilePath $Out -ArgumentList '--selftest' -Wait -WindowStyle Hidden
if (Test-Path $log) {
    Write-Host 'Self-test report:'
    Get-Content $log
} else {
    throw 'Self-test did not produce a report'
}
