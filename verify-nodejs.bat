@echo off
chcp 65001 > nul
echo ================================================
echo 🔍 Node.js安装验证脚本
echo ================================================
echo.

echo 正在检查Node.js安装...
echo.

REM 检查Node.js
echo ✅ 检查Node.js版本:
node --version 2>nul
if %errorlevel% equ 0 (
    echo    ✓ Node.js安装成功!
    node --version
) else (
    echo    ❌ Node.js未安装或环境变量未配置
    echo    💡 请重启命令行或重启电脑后再试
    goto :end
)
echo.

REM 检查npm
echo ✅ 检查npm版本:
npm --version 2>nul
if %errorlevel% equ 0 (
    echo    ✓ npm安装成功!
    npm --version
) else (
    echo    ❌ npm未安装
    goto :end
)
echo.

REM 检查npm全局安装路径
echo ✅ 检查npm配置:
echo    全局安装路径:
npm config get prefix
echo    当前镜像源:
npm config get registry
echo.

REM 创建测试项目验证
echo ✅ 创建测试Vue项目:
echo    即将创建测试项目来验证环境...
echo    按任意键继续，或按Ctrl+C取消
pause > nul

echo    正在创建Vue测试项目...
npm create vue@latest test-vue-project --yes
if %errorlevel% equ 0 (
    echo    ✓ Vue项目创建成功!
    echo.
    echo    📁 进入项目目录安装依赖:
    cd test-vue-project
    npm install
    if %errorlevel% equ 0 (
        echo    ✓ 依赖安装成功!
        echo.
        echo    🚀 环境验证完成! 
        echo    💡 可以运行 'npm run dev' 启动开发服务器
    ) else (
        echo    ❌ 依赖安装失败
    )
) else (
    echo    ❌ Vue项目创建失败
)

:end
echo.
echo 验证完成!
pause
