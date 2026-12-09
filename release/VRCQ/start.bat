@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
title VRCQ-Server
cd /d "%~dp0"

echo ============================================================
echo   VRCQ 群消息推送控制台
echo ============================================================
echo.

set "APP_HOME=%~dp0"
set "APP_JAR=%APP_HOME%VRCQ.jar"

if not exist "%APP_JAR%" (
    echo [错误] 未找到 VRCQ.jar，请确认它和本脚本在同一个目录。
    echo.
    pause
    exit /b 1
)

rem ---- 1. 优先使用包内自带的 Java 运行环境，无需用户预装 Java ----
set "JAVA_EXE="
if exist "%APP_HOME%jre\bin\java.exe" set "JAVA_EXE=%APP_HOME%jre\bin\java.exe"
if not defined JAVA_EXE if defined JAVA_HOME if exist "%JAVA_HOME%\bin\java.exe" set "JAVA_EXE=%JAVA_HOME%\bin\java.exe"
if not defined JAVA_EXE (
    for /f "delims=" %%i in ('where java 2^>nul') do (
        if not defined JAVA_EXE set "JAVA_EXE=%%i"
    )
)
if not defined JAVA_EXE (
    echo [错误] 未检测到可用的 Java 运行环境。
    echo        正常情况下本目录应包含 jre 子目录（自带 Java），请确认解压完整。
    echo        也可以自行安装 Java 8 及以上版本，或设置 JAVA_HOME 环境变量。
    echo.
    pause
    exit /b 1
)

rem ---- 2. 端口占用检查（默认 9091，可在 config\application.yml 中修改）----
netstat -ano | findstr ":9091" | findstr "LISTENING" >nul 2>&1
if not errorlevel 1 (
    echo [提示] 端口 9091 已被占用，服务可能已经在运行。
    echo        可直接访问 http://localhost:9091/ ，或先运行 stop.bat 关闭旧进程。
    echo        如需换端口，修改 config\application.yml 中的 server.port。
    echo.
    pause
    exit /b 1
)

rem ---- 3. 加载外置配置目录，修改配置无需重新打包 ----
set "SPRING_ARGS="
if exist "%APP_HOME%config\application.yml" (
    set "SPRING_ARGS=--spring.config.additional-location=file:./config/"
)

echo 使用 Java : %JAVA_EXE%
echo 配置文件  : %APP_HOME%config\application.yml
echo 启动中，稍后会自动打开浏览器 http://localhost:9091/
echo 关闭本窗口或运行 stop.bat 可停止服务。
echo.

rem ---- 4. 延迟打开浏览器（传 /nb 参数可跳过自动打开）----
if /i not "%~1"=="/nb" (
    start "" /b cmd /c "ping -n 15 127.0.0.1 >nul & start "" http://localhost:9091/"
)

rem ---- 5. 前台启动，日志直接显示在本窗口 ----
"%JAVA_EXE%" -Dfile.encoding=UTF-8 -Dconsole.encoding=UTF-8 -Djava.awt.headless=true -jar "%APP_JAR%" %SPRING_ARGS%

echo.
echo 服务已退出，按任意键关闭窗口。
pause >nul
endlocal
