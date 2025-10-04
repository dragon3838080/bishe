@echo off
echo 正在检查并清理8888端口占用的进程...

:: 查找占用8888端口的进程
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :8888') do (
    if "%%a" neq "" (
        echo 发现占用8888端口的进程: %%a
        taskkill /F /PID %%a
        echo 已停止进程 %%a
    )
)

echo 8888端口清理完成！
pause
