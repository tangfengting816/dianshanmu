@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title 停止网站
set "PID="
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3000" ^| findstr "LISTENING"') do set "PID=%%a"
if defined PID (
  taskkill /f /pid %PID% >nul 2>&1
  echo 已停止占用 3000 端口的网站进程（PID %PID%）。
) else (
  echo 当前 3000 端口没有网站在运行。
)
timeout /t 3 >nul
