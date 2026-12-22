@echo off
setlocal
title AR Academy - One Click Install
set "DEST=%APPDATA%\Adobe\CEP\extensions\com.aracademy.text"
set "BASE=https://raw.githubusercontent.com/AR-Academy372/ar-academy-updates/main"
echo ============================================
echo   AR Academy for Premiere Pro - Installing
echo ============================================
echo.
for %%v in (9 10 11 12 13) do reg add "HKCU\Software\Adobe\CSXS.%%v" /v PlayerDebugMode /t REG_SZ /d 1 /f >nul 2>&1
if not exist "%DEST%" mkdir "%DEST%"

rem If extension files sit beside this installer, install offline from them.
if exist "%~dp0index.html" if exist "%~dp0CSXS\manifest.xml" goto :offline

echo Downloading latest AR Academy from GitHub...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop';" ^
  "$v=Invoke-RestMethod '%BASE%/version.json';" ^
  "Write-Host ('Latest version: '+$v.version);" ^
  "$zip=Join-Path $env:TEMP 'ar-academy-latest.zip';" ^
  "Invoke-WebRequest $v.zipUrl -OutFile $zip;" ^
  "Expand-Archive -Force -Path $zip -DestinationPath '%DEST%';" ^
  "Remove-Item $zip -Force"
if errorlevel 1 goto :fail
goto :done

:offline
echo Installing from files beside this installer...
xcopy /E /I /Y "%~dp0CSXS" "%DEST%\CSXS" >nul
xcopy /E /I /Y "%~dp0css" "%DEST%\css" >nul
xcopy /E /I /Y "%~dp0js" "%DEST%\js" >nul
xcopy /E /I /Y "%~dp0host" "%DEST%\host" >nul
if exist "%~dp0sounds" xcopy /E /I /Y "%~dp0sounds" "%DEST%\sounds" >nul
if exist "%~dp0presets" xcopy /E /I /Y "%~dp0presets" "%DEST%\presets" >nul
copy /Y "%~dp0index.html" "%DEST%\index.html" >nul

:done
echo.
echo Done! AR Academy installed.
echo Restart Premiere Pro, then: Window ^> Extensions ^> AR Academy
echo Future updates arrive inside the panel - one click, no file needed.
pause
exit /b 0

:fail
echo.
echo Download failed. Check internet connection and run this file again.
pause
exit /b 1
