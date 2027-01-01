@echo off
cd /d "%~dp0frontend"
if not exist node_modules\vite (
  echo Installing frontend packages. This may take a few minutes...
  call npm.cmd install
  if errorlevel 1 (
    echo Frontend package installation failed. See the error above.
    pause
    exit /b 1
  )
)
echo Web app starting at http://localhost:5173
call npm.cmd run dev
pause
