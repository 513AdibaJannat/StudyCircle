@echo off
title StudyCircle - First-time setup
cd /d "%~dp0"
echo ==============================================
echo   StudyCircle - first-time setup (run once)
echo ==============================================
echo.
where node >nul 2>nul
if errorlevel 1 (
  echo ERROR: Node.js is not installed. Install the LTS version from https://nodejs.org then run this file again.
  pause
  exit /b 1
)
echo [1/4] Installing frontend packages...
call npm install
if errorlevel 1 goto fail
echo.
echo [2/4] Installing backend packages...
call npm --prefix server install
if errorlevel 1 goto fail
echo.
echo [3/4] Creating server\.env  (MySQL must already be installed and running)
call npm --prefix server run setup-env
if errorlevel 1 goto fail
echo.
echo [4/4] Creating the database and tables...
call npm --prefix server run db:init
if errorlevel 1 goto fail
echo.
echo ==============================================
echo   Setup complete. Now double-click START_STUDYCIRCLE.bat
echo ==============================================
pause
exit /b 0
:fail
echo.
echo Setup stopped because of an error (see the message above). Fix it and run this file again.
pause
exit /b 1
