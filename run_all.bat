@echo off
cd /d "%~dp0"
python -B src/run.py %*
exit /b %errorlevel%
