@echo off
rem EasyH3 Image - double-click to install / start
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0system\easyh3.ps1"
