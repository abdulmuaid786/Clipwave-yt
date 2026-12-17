@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Clipwave
cd /d "%~dp0"
if not exist "runtime\desktop.cjs" goto missing
if not exist "dist\index.html" goto missing
if not defined LOCALAPPDATA goto failed
set "CLIPWAVE_BIN=%LOCALAPPDATA%\Clipwave\tools-v2"
if not exist "%CLIPWAVE_BIN%" mkdir "%CLIPWAVE_BIN%"
if not exist "%CLIPWAVE_BIN%" goto failed
set "CW_NODE=%CLIPWAVE_BIN%\node.exe"
set "CW_HASH=48d1892809ac34d21aed7b21b3fbf6d6a4273b34a6637215e02f2d8fcefcb38e"
echo Starting Clipwave
echo First use downloads Node.js, yt-dlp and FFmpeg for Windows x64.
echo Please keep this window open.
echo.
if not exist "%CW_NODE%" goto getnode
call :verify
if not errorlevel 1 goto launch
:getnode
echo Downloading Node.js 24.24.0 ...
"%SystemRoot%\System32\curl.exe" -fL --retry 2 --connect-timeout 30 --proto "=https" --proto-redir "=https" --progress-bar -o "%CW_NODE%.part" "https://nodejs.org/dist/v24.24.0/win-x64/node.exe"
if errorlevel 1 goto failed
move /y "%CW_NODE%.part" "%CW_NODE%" >nul
if errorlevel 1 goto failed
call :verify
if errorlevel 1 goto failed
:launch
set "NODE_USE_SYSTEM_CA=1"
set "NODE_USE_ENV_PROXY=1"
set "NO_PROXY=127.0.0.1,localhost"
"%CW_NODE%" "runtime\desktop.cjs"
if errorlevel 1 goto failed
exit /b 0
:verify
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; if ((Get-FileHash -LiteralPath $env:CW_NODE -Algorithm SHA256).Hash -ne $env:CW_HASH) {exit 1} else {exit 0}"
exit /b %errorlevel%
:missing
echo Choose Extract All on the ZIP, then open Start-Clipwave.cmd in the extracted folder.
pause
exit /b 1
:failed
echo.
echo Clipwave could not start. Check your internet connection and disk space.
echo Use a current 64-bit Windows 10 or 11 PC and run the launcher again.
pause
exit /b 1
