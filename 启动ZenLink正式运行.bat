@echo off
chcp 65001 >nul 2>&1
cd /d "%~dp0"
title 汽水音乐自动领取 - Agent 接管中
echo.
echo =============================================
echo   汽水音乐自动领取 - 正式模式
echo =============================================
echo   Ctrl+Alt+F12  紧急停止
echo   Esc           停止
echo   Ctrl+Alt+F11  暂停/恢复
echo.
echo 请保持 ZenLink 和汽水音乐福利中心打开。
echo 启动后不要移动鼠标或遮挡 ZenLink。
echo.
if exist ".venv\Scripts\python.exe" (
    call ".venv\Scripts\python.exe" -X utf8 qishui_ad_watcher.py --window ZenLink --debug
) else (
    python -X utf8 qishui_ad_watcher.py --window ZenLink --debug
)
echo.
echo 脚本已结束，按任意键关闭窗口。
pause >nul
