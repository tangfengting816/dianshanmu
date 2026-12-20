@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title 滇山牧腊味特产网 - 一键启动
color 0E
set "ROOT=%~dp0"
set "JAR=%ROOT%app\dianshanmu-mall-1.0.0.jar"

echo ============================================================
echo    滇山牧腊味特产网   一键启动
echo    前台 http://localhost:3000
echo ============================================================
echo.

if not exist "%JAR%" (
  echo [X] 找不到 app\dianshanmu-mall-1.0.0.jar
  echo     请把压缩包完整解压后再运行，不要只拷一部分文件。
  pause
  exit /b 1
)

REM ---------- 1) 读数据库密码 ----------
set "DBPWD=123456"
set "DBUSER=root"
if exist "%ROOT%db-password.txt" (
  set "L1="
  for /f "usebackq delims=" %%i in ("%ROOT%db-password.txt") do (
    if not defined L1 set "L1=%%i"
  )
  if defined L1 set "DBPWD=!L1!"
)
echo [1/5] 数据库：%DBUSER% / %DBPWD%   （可在 db-password.txt 里改）

REM ---------- 2) 找 JDK 21 ----------
set "JAVAEXE="
for /d %%d in ("%USERPROFILE%\.jdks\*21*") do (
  if not defined JAVAEXE if exist "%%~d\bin\java.exe" set "JAVAEXE=%%~d\bin\java.exe"
)
for %%b in ("C:\Program Files\Java" "C:\Program Files (x86)\Java" "D:\Program Files\Java" "D:\Java" "C:\Java") do (
  if exist "%%~b" for /d %%d in ("%%~b\*21*") do (
    if not defined JAVAEXE if exist "%%~d\bin\java.exe" set "JAVAEXE=%%~d\bin\java.exe"
  )
)
if not defined JAVAEXE if defined JAVA_HOME if exist "%JAVA_HOME%\bin\java.exe" set "JAVAEXE=%JAVA_HOME%\bin\java.exe"
if not defined JAVAEXE (
  echo [X] 没找到 JDK 21。
  echo     请先安装 JDK 21，或把 JAVA_HOME 指向 JDK 21 目录后重试。
  pause
  exit /b 1
)
echo [2/5] JDK：%JAVAEXE%

REM ---------- 3) 找 MySQL 客户端 ----------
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
if defined MYSQLEXE (
  echo [3/5] MySQL 客户端：%MYSQLEXE%
) else (
  echo [!] 没找到 mysql.exe，跳过数据库自检，直接启动网站。
  goto STARTAPP
)

REM ---------- 4) 确保 MySQL 在跑、库在 ----------
call :ensuresvc mysql
call :ensuresvc MySQL80
call :ensuresvc MySQL
"%MYSQLEXE%" -h127.0.0.1 -P3306 -u%DBUSER% -p%DBPWD% -e "select 1 from dianshanmu.tb_product limit 1" >nul 2>&1
if errorlevel 1 (
  echo     数据库还不可用，尝试自动建库并导入数据...
  "%MYSQLEXE%" -h127.0.0.1 -P3306 -u%DBUSER% -p%DBPWD% -e "create database if not exists dianshanmu default charset utf8mb4" >nul 2>&1
  if errorlevel 1 (
    echo.
    echo [X] 连不上 MySQL。
    echo     1. 确认已安装 MySQL 且服务名为 mysql（服务里能看到并已启动）
    echo     2. 把真实的 root 密码写进 db-password.txt（一行，不要空格）
    echo     3. 再双击本文件
    pause
    exit /b 1
  )
  "%MYSQLEXE%" -h127.0.0.1 -P3306 -u%DBUSER% -p%DBPWD% dianshanmu < "%ROOT%数据库\dianshanmu.sql" >nul 2>&1
  echo     导入完成（12 张表 / 14 个商品）
) else (
  echo [4/5] 数据库已就绪：dianshanmu
)

:STARTAPP
netstat -ano | findstr ":3000" | findstr "LISTENING" >nul
if not errorlevel 1 (
  echo [5/5] 端口 3000 已有网站在运行，直接打开浏览器
  start "" http://localhost:3000
  timeout /t 3 >nul
  exit /b 0
)

echo [5/5] 正在启动网站...
set "DB_USER=%DBUSER%"
set "DB_PASSWORD=%DBPWD%"
start "滇山牧网站运行窗口（关闭即停止）" "%JAVAEXE%" -jar "%JAR%"
powershell -NoProfile -Command "for($i=0;$i -lt 45;$i++){ try{ $c=New-Object Net.Sockets.TcpClient; $c.Connect('127.0.0.1',3000); $c.Close(); exit 0 }catch{ Start-Sleep -Milliseconds 800 } }"
start "" http://localhost:3000
echo.
echo ============================================================
echo  已启动：http://localhost:3000
echo  前台 /products   商户 /merchant.html   后台 /admin.html
echo  演示账号：xiaoyun/123456    M20240001/123456    admin/admin123
echo  停止网站：关掉弹出的“滇山牧网站运行窗口”，或双击 4-停止网站.bat
echo ============================================================
timeout /t 6 >nul
exit /b 0

:ensuresvc
sc query %1 >nul 2>&1
if errorlevel 1 exit /b 0
sc query %1 | find /i "RUNNING" >nul
if not errorlevel 1 exit /b 0
echo     正在启动数据库服务 %1 ...
net start %1 >nul 2>&1
if errorlevel 1 sc start %1 >nul 2>&1
timeout /t 4 >nul
exit /b 0
