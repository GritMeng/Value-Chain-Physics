@echo off
chcp 65001 >nul
cd /d "%~dp0ipc-core-benchmark"
call "%~dp0ipc-core-benchmark\RUN_DEMO.bat" %*

