@echo off
cd /d "%~dp0backend"
if not exist .venv\Scripts\python.exe (
  echo Creating Python environment...
  py -3 -m venv .venv 2>nul || python -m venv .venv
)
if not exist .venv\Scripts\python.exe (
  echo Python is missing. Install Python 3.11 or newer and try again.
  pause
  exit /b 1
)
echo Checking backend packages...
.venv\Scripts\python.exe -m pip install -r requirements.txt --disable-pip-version-check
if errorlevel 1 (
  echo Backend package installation failed. See the error above.
  pause
  exit /b 1
)
echo API starting at http://localhost:8000/docs
.venv\Scripts\python.exe -m uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
pause
