@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build-windows.ps1"
if errorlevel 1 (
  echo.
  echo BUILD FAILED. Read the error above, fix the listed requirement, and run this file again.
  pause
  exit /b 1
)
echo.
echo APK build completed. Check the dist folder.
pause
