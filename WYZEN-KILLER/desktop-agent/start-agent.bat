@echo off
echo WYZEN CYBER OPS Windows launcher
echo Set WYZEN_CYBER_TOKEN, WYZEN_CYBER_CERT and WYZEN_CYBER_KEY first.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0start-agent.ps1"
