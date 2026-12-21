@echo off
setlocal
cd /d "%~dp0"
title SPC Agent System Setup

if exist "CURRENT_EXECUTABLE.txt" set /p VERSIONED_EXE=<"CURRENT_EXECUTABLE.txt"
if defined VERSIONED_EXE if exist "%VERSIONED_EXE%" (
  echo Packaged app found. Python dependencies are already bundled.
  start "SPC Agent System" "%~dp0%VERSIONED_EXE%"
  exit /b 0
)

if exist "SPC_Agent_System.exe" (
  echo Packaged app found. Python dependencies are already bundled.
  start "SPC Agent System" "%~dp0SPC_Agent_System.exe"
  exit /b 0
)

where py >nul 2>nul
if errorlevel 1 (
  echo Python Launcher was not found.
  echo Install Python 3.11 or newer from https://www.python.org/downloads/windows/ and enable the Python Launcher.
  echo Then run this file again.
  pause
  exit /b 1
)

py -3 -c "import sys; raise SystemExit(0 if sys.version_info >= (3,11) else 1)"
if errorlevel 1 (
  echo Python 3.11 or newer is required. Install it from https://www.python.org/downloads/windows/.
  pause
  exit /b 1
)

if not exist ".venv\Scripts\python.exe" (
  echo Creating a reusable private Python environment...
  py -3 -m venv .venv
  if errorlevel 1 goto :failed
)

if not exist ".venv\.spc-dependencies-installed" (
  echo Installing app dependencies once. Keep this window open...
  ".venv\Scripts\python.exe" -m pip install --disable-pip-version-check -r requirements.txt
  if errorlevel 1 goto :failed
  echo ready>".venv\.spc-dependencies-installed"
) else (
  echo Reusing the existing Python environment and installed dependencies.
)

echo Starting the local dashboard...
".venv\Scripts\python.exe" local_dashboard.py
if errorlevel 1 goto :failed
exit /b 0

:failed
echo Setup or startup failed. Review the error above.
pause
exit /b 1
