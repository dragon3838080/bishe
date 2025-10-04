@echo off
chcp 65001 > nul
echo ================================================
echo 🔍 Node.js 查找和配置工具
echo ================================================
echo.

echo 正在查找Node.js安装位置...
echo.

REM 检查常见的安装位置
set "locations=D:\桌面\AI有node D:\nodejs C:\Program Files\nodejs C:\nodejs D:\桌面\node D:\桌面\nodejs D:\node"

echo 🔍 检查可能的安装位置:
for %%i in (%locations%) do (
    if exist "%%i\node.exe" (
        echo    ✓ 找到 Node.js: %%i
        echo    版本信息:
        "%%i\node.exe" --version 2>nul
        echo    npm 版本:
        "%%i\npm.cmd" --version 2>nul
        echo.
        echo 💡 找到的Node.js路径: %%i
        echo 📋 添加到环境变量的步骤:
        echo    1. 右键 "此电脑" → "属性"
        echo    2. 点击 "高级系统设置"
        echo    3. 点击 "环境变量"
        echo    4. 在 "系统变量" 中找到 "Path"
        echo    5. 点击 "编辑" → "新建"
        echo    6. 添加路径: %%i
        echo    7. 确定保存，重启命令行
        echo.
        goto :found
    ) else (
        echo    ❌ 未找到: %%i
    )
)

echo.
echo 🔍 在整个D盘搜索node.exe (这可能需要一些时间)...
for /f "delims=" %%i in ('dir /s /b D:\node.exe 2^>nul') do (
    echo    ✓ 找到: %%~dpi
    "%%i" --version 2>nul
    echo.
)

:found
echo.
echo 🛠️  如果上面找到了Node.js，请按照提示添加到环境变量
echo 🔄 添加完成后，重启命令行，然后运行: node --version
echo.
pause
