@echo off
chcp 65001 >nul
title 停止 VRCQ
cd /d "%~dp0"

echo 正在查找并停止 VRCQ 服务...
echo.

set "KILLED=0"
for /f "delims=" %%p in ('powershell -NoProfile -ExecutionPolicy Bypass -Command "(Get-CimInstance Win32_Process | Where-Object { $_.Name -eq 'java.exe' -and $_.CommandLine -match 'VRCQ[.]jar' }).ProcessId" 2^>nul') do (
    echo 停止进程 PID=%%p
    taskkill /PID %%p /T /F >nul 2>&1
    set "KILLED=1"
)

if "%KILLED%"=="0" (
    echo 未发现正在运行的 VRCQ 服务。
) else (
    echo.
    echo VRCQ 服务已停止。
)

echo.
pause
