@echo off
rem Usage: bin\data.bat path\to\map.html
cd /d "%~dp0.."
if "%~1"=="" ( echo Pass the HTML path: bin\data.bat path\to\map.html & exit /b 1 )
node tool\extract_data.mjs "%~1" assets\data
