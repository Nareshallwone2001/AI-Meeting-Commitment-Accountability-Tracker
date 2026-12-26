@echo off
setlocal
cd /d "%~dp0"
set "ROOT=%CD%"
title Meeting Tracker Launcher
if not exist "backend\main.py" goto wrongfolder
if not exist "frontend\package.json" goto wrongfolder
if not exist ".venv\Scripts\python.exe" goto missingpython
".venv\Scripts\python.exe" -c "import uvicorn, fastapi" >nul 2>&1
if errorlevel 1 goto missingpython
if not exist "frontend\node_modules" goto missingnode
where npm.cmd >nul 2>&1
if errorlevel 1 goto missingnode
echo Checking Ollama...
call :probe http://127.0.0.1:11434/api/tags
if errorlevel 1 (
  where ollama >nul 2>&1
  if errorlevel 1 goto missingollama
  start "Meeting Tracker - Ollama" cmd /k ollama serve
)
call :waitfor http://127.0.0.1:11434/api/tags
if errorlevel 1 goto failed
echo Checking FastAPI...
call :probe http://127.0.0.1:8000/openapi.json
if errorlevel 1 start "Meeting Tracker - Backend" /D "%ROOT%" cmd /k .venv\Scripts\python.exe -m uvicorn backend.main:app --host 127.0.0.1 --port 8000
call :waitfor http://127.0.0.1:8000/openapi.json
if errorlevel 1 goto failed
echo FastAPI is ready.
echo Checking React...
call :probe http://127.0.0.1:5173/
if errorlevel 1 start "Meeting Tracker - Frontend" /D "%ROOT%\frontend" cmd /k npm.cmd run dev -- --host 127.0.0.1 --port 5173 --strictPort
call :waitfor http://127.0.0.1:5173/
if errorlevel 1 goto failed
echo React is ready.
start "" "http://127.0.0.1:5173/"
echo Application launched. Keep service windows open.
exit /b 0
:probe
curl.exe --noproxy "*" -fsS --connect-timeout 2 --max-time 5 "%~1" >nul 2>&1
exit /b %errorlevel%
:waitfor
for /l %%i in (1,1,30) do (
  call :probe "%~1"
  if not errorlevel 1 exit /b 0
  echo Waiting for %~1 ...
  timeout /t 1 /nobreak >nul
)
echo Service did not respond: %~1
exit /b 1
:wrongfolder
echo Place this file in the meeting_tracker folder beside backend and frontend.
goto failed
:missingpython
echo Project virtual environment or dependencies missing.
echo Run: .venv\Scripts\python.exe -m pip install -r backend\requirements.txt
goto failed
:missingnode
echo Node.js or frontend dependencies missing. Check Node.js installation and run npm.cmd install in frontend.
goto failed
:missingollama
echo Ollama not found. Open Ollama from the Start menu and retry.
:failed
echo Startup failed. Check the service terminal for errors.
pause
exit /b 1
