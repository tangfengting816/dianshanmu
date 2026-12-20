@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title 滇山牧腊味特产网 - 一键连接数据库
color 0B
set "ROOT=%~dp0"

set "DBPWD=123456"
set "DBUSER=root"
if exist "%ROOT%db-password.txt" (
  set "L1="
  for /f "usebackq delims=" %%i in ("%ROOT%db-password.txt") do (
    if not defined L1 set "L1=%%i"
  )
  if defined L1 set "DBPWD=!L1!"
)

echo ============================================================
echo    一键连接数据库（dianshanmu）
echo    账号 %DBUSER%   密码 %DBPWD%
echo ============================================================
echo.

REM ---- 找 mysql 客户端 ----
set "MYSQLEXE="
for /d %%p in ("%USERPROFILE%\Desktop\MySQL*") do (
  if not defined MYSQLEXE if exist "%%~p\MySQL8.0\bin\mysql.exe" set "MYSQLEXE=%%~p\MySQL8.0\bin\mysql.exe"
  if not defined MYSQLEXE for /d %%q in ("%%~p\*") do (
    if not defined MYSQLEXE if exist "%%~q\bin\mysql.exe" set "MYSQLEXE=%%~q\bin\mysql.exe"
  )
)
for /d %%p in ("C:\Program Files\MySQL\MySQL Server*" "D:\Program Files\MySQL\MySQL Server*") do (
  if not defined MYSQLEXE if exist "%%~p\bin\mysql.exe" set "MYSQLEXE=%%~p\bin\mysql.exe"
)

REM ---- 找 Navicat ----
set "NAV="
for /d %%p in ("%USERPROFILE%\Desktop\Navicat*") do (
  if not defined NAV if exist "%%~p\Navicat for MySQL\navicat.exe" set "NAV=%%~p\Navicat for MySQL\navicat.exe"
  if not defined NAV if exist "%%~p\navicat.exe" set "NAV=%%~p\navicat.exe"
  if not defined NAV for /d %%q in ("%%~p\*") do (
    if not defined NAV if exist "%%~q\navicat.exe" set "NAV=%%~q\navicat.exe"
    if not defined NAV if exist "%%~q\Navicat for MySQL\navicat.exe" set "NAV=%%~q\Navicat for MySQL\navicat.exe"
  )
)
for /d %%p in ("C:\Program Files\PremiumSoft\Navicat*" "D:\Program Files\PremiumSoft\Navicat*" "C:\Program Files (x86)\PremiumSoft\Navicat*") do (
  if not defined NAV if exist "%%~p\navicat.exe" set "NAV=%%~p\navicat.exe"
)

if defined NAV (
  echo 正在打开 Navicat：%NAV%
  start "" "%NAV%"
) else (
  echo [!] 没自动找到 navicat.exe，请手动打开 Navicat。
)

if defined MYSQLEXE (
  start "dianshanmu 数据库命令行" "%MYSQLEXE%" -h127.0.0.1 -P3306 -u%DBUSER% -p%DBPWD% dianshanmu
) else (
  echo [!] 没找到 mysql.exe，只打开了 Navicat。
)

echo.
echo ---------------- Navicat 里怎么看 ----------------
echo 1. 左侧双击连接项（之前建的那个），图标变亮后会展开数据库列表
echo 2. 找到 dianshanmu，【双击】它（只单击看不到表）
echo 3. 左侧出现“表”，点开是 tb_user、tb_product、tb_order 等 12 张表
echo 4. 右键 tb_product - 打开表，能看到 14 条商品
echo.
echo ---------------- 命令行窗口里可以输入 ----------------
echo    show tables;                        看 12 张表
echo    select * from tb_product limit 5;   看前 5 个商品
echo    exit                                退出
echo.
pause
