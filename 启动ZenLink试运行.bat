@echo off
chcp 65001 >nul 2>&1
cd /d "%~dp0"
title 汽水音乐 ZenLink 试运行
if exist ".venv\Scripts\python.exe" (
    set "PYTHON=.venv\Scripts\python.exe"
) else (
    set "PYTHON=python"
)
echo 正在以试运行模式启动：只识别，不点击。
echo 请先在 ZenLink 中打开 iPhone 上的汽水音乐福利中心。
echo 停止请按 Ctrl+C。
%PYTHON% -X utf8 qishui_ad_watcher.py --window ZenLink --dry-run --debug
pause
