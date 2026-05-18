@echo off
set "__SCRIPT_PATH=%~f0"
powershell -WindowStyle Hidden -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath $env:__SCRIPT_PATH -Verb RunAs"
echo DONE
