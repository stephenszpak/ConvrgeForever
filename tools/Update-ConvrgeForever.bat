@echo off
rem Double-click to update the ConvrgeForever addon to the latest build of main.
rem Downloads tools\Sync-ConvrgeForever.ps1 from GitHub and runs it, so this one
rem file works on its own from anywhere (Desktop, Downloads...). The addon zip it
rem installs has its folder named ConvrgeForever, not ConvrgeForever-main.
rem Your settings live in WTF\ and are kept.

rem Change this if your game is installed somewhere else.
set "ADDON_DIR=C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\ConvrgeForever"

setlocal
rem The addon folder is under Program Files, so ask for admin rights first.
net session >nul 2>&1
if errorlevel 1 (
    echo Asking for administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath \"%~f0\" -Verb RunAs"
    exit /b
)

set "SCRIPT=%TEMP%\Sync-ConvrgeForever.ps1"
echo Downloading the update script...
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = 'Tls12'; Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/stephenszpak/ConvrgeForever/main/tools/Sync-ConvrgeForever.ps1' -OutFile $env:SCRIPT"
if errorlevel 1 (
    echo Could not download the update script. Check your internet connection.
    pause
    exit /b 1
)

echo Updating ConvrgeForever in "%ADDON_DIR%"...
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -AddonDir "%ADDON_DIR%" -Force
if errorlevel 1 (
    echo.
    echo Update failed. See %LOCALAPPDATA%\ConvrgeForever-Sync\sync.log
) else (
    echo.
    echo Done. Type /reload in game, or restart it if the update added new files.
)
pause
