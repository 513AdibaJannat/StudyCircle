@echo off
title StudyCircle Launcher
cd /d "%~dp0"
if not exist "server\.env" (
  echo server\.env was not found. Run SETUP_FIRST_TIME.bat first.
  pause
  exit /b 1
)
if not exist "node_modules" (
  echo Frontend packages are missing. Run SETUP_FIRST_TIME.bat first.
  pause
  exit /b 1
)
if not exist "server\node_modules" (
  echo Backend packages are missing. Run SETUP_FIRST_TIME.bat first.
  pause
  exit /b 1
)
echo Starting StudyCircle backend and frontend...
start "StudyCircle Backend (port 5000)" cmd /k "cd /d ""%~dp0server"" && npm run dev"
timeout /t 3 /nobreak >nul
start "StudyCircle Frontend (port 5173)" cmd /k "cd /d ""%~dp0"" && npm run dev"
timeout /t 4 /nobreak >nul
start "" http://localhost:5173
echo.
echo Two windows were opened. Keep both open while you use the project.
echo Website:       http://localhost:5173
echo Backend check: http://localhost:5000/api/health
pause
