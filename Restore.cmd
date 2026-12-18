@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0TE2-JA.ps1" -Action Restore
set "RESULT=%ERRORLEVEL%"
if not "%RESULT%"=="0" echo See README.md. If Windows blocked this downloaded ZIP, see step 1.
pause
exit /b %RESULT%
