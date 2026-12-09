@echo off
chcp 65001 >nul
title 清空 VRCQ 本地缓存
cd /d "%~dp0"

echo ============================================================
echo   VRCQ 清空本地缓存
echo ============================================================
echo.

if exist "%~dp0cache" (
    rmdir /s /q "%~dp0cache"
    echo 已删除缓存目录：%~dp0cache
) else (
    echo 未发现缓存目录，无需清理。
)

echo.
echo 提示：缓存包含 VRChat 会话 Cookie 以及 QQ 机器人 AppID/AppSecret、
echo       群 OpenID、VRChat 群组 ID。清空后需重新登录并重新填写这些信息。
echo.
pause
