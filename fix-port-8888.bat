@echo off
echo =====================================================
echo 🔧 端口8888占用问题修复脚本
echo =====================================================

echo.
echo 正在检查8888端口占用情况...
echo.

:: 检查8888端口占用
for /f "tokens=5" %%a in ('netstat -ano ^| findstr :8888') do (
    if "%%a" neq "" (
        echo 🔍 发现占用8888端口的进程: %%a
        
        :: 获取进程信息
        for /f "tokens=1" %%b in ('tasklist /fi "PID eq %%a" /fo csv ^| findstr /v "PID"') do (
            echo 📋 进程信息: %%b
        )
        
        echo.
        echo ⚠️  准备停止进程 %%a ...
        taskkill /F /PID %%a
        
        if !errorlevel! == 0 (
            echo ✅ 进程 %%a 已成功停止
        ) else (
            echo ❌ 停止进程 %%a 失败
        )
        echo.
    )
)

:: 再次检查端口状态
echo 🔍 再次检查8888端口状态...
netstat -ano | findstr :8888
if %errorlevel% == 1 (
    echo ✅ 端口8888已释放，可以启动后端服务了！
) else (
    echo ⚠️  端口8888仍被占用，可能需要手动处理
)

echo.
echo =====================================================
echo 🚀 后端启动建议
echo =====================================================
echo 1. 在IDEA中直接运行 CampusReservationApplication.java
echo 2. 或在终端中运行: mvn spring-boot:run
echo 3. 启动成功后访问: http://localhost:8888/campus/v1
echo =====================================================

pause
