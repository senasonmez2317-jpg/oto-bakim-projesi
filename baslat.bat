@echo off
start /b cmd /c "timeout /t 2 /nobreak >nul && start http://127.0.0.1:8000"
venv\Scripts\python.exe -m uvicorn backend.main:app --reload