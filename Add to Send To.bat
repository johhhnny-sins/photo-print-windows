@echo off
rem Adds "Photo Print" to the right-click "Send to" menu. To remove it: photo-print.ps1 -SendTo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0photo-print.ps1" -SendTo on
pause
