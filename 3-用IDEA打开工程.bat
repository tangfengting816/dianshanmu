@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title 用 IDEA 打开本工程
color 0D
set "ROOT=%~dp0"
set "IDEA="

for /d %%p in ("%LOCALAPPDATA%\Programs\IntelliJ IDEA*") do (
  if not defined IDEA if exist "%%~p\bin\idea64.exe" set "IDEA=%%~p\bin\idea64.exe"
)
for /d %%p in ("%LOCALAPPDATA%\JetBrains\Toolbox\apps\IDEA*") do (
  if not defined IDEA for /d %%q in ("%%~p\*") do (
    if not defined IDEA if exist "%%~q\bin\idea64.exe" set "IDEA=%%~q\bin\idea64.exe"
  )
)
for %%b in ("C:\Program Files\JetBrains" "D:\Program Files\JetBrains" "D:\JetBrains" "C:\JetBrains") do (
  if exist "%%~b" for /d %%p in ("%%~b\*") do (
    if not defined IDEA if exist "%%~p\bin\idea64.exe" set "IDEA=%%~p\bin\idea64.exe"
  )
)

if not defined IDEA (
  echo 没自动找到 IntelliJ IDEA。
  echo 请手动打开 IDEA，点“打开”，选中本文件夹：%ROOT%
  pause
  exit /b 1
)

echo 正在用 IDEA 打开工程：%ROOT%
start "" "%IDEA%" "%ROOT%."
echo.
echo 打开后：等右下角 Maven 依赖加载完 - 选中 DianshanmuApplication - 点绿色三角运行。
echo 注意：工程要求 JDK 21（File - Project Structure - SDK 选 21）。
timeout /t 5 >nul
