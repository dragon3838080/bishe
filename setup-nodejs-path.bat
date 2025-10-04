@echo off
chcp 65001 > nul
echo ================================================
echo 🔧 Node.js 环境变量自动配置工具
echo ================================================
echo.

set "NODE_PATH=D:\桌面\AI"
echo 检测到的Node.js路径: %NODE_PATH%
echo.

REM 验证Node.js是否存在
if not exist "%NODE_PATH%\node.exe" (
    echo ❌ 错误: 在指定路径未找到node.exe
    echo 请确认路径是否正确: %NODE_PATH%
    pause
    exit /b 1
)

echo ✅ 验证Node.js文件存在
echo 版本信息:
"%NODE_PATH%\node.exe" --version
echo.

REM 检查是否已经在环境变量中
echo %PATH% | findstr /i "%NODE_PATH%" >nul
if %errorlevel% equ 0 (
    echo ✅ Node.js路径已经在环境变量中
    echo 测试Node.js命令:
    node --version 2>nul
    if %errorlevel% equ 0 (
        echo ✅ Node.js命令可用
    ) else (
        echo ❌ Node.js命令不可用，可能需要重启命令行
    )
) else (
    echo ⚠️  Node.js路径不在环境变量中
    echo.
    echo 🛠️  添加环境变量的方法:
    echo.
    echo 方法1: 手动添加 (推荐)
    echo --------------------------------
    echo 1. 按 Win+R 打开运行对话框
    echo 2. 输入: sysdm.cpl
    echo 3. 点击"环境变量"按钮
    echo 4. 在"系统变量"中找到"Path"，双击编辑
    echo 5. 点击"新建"，添加路径: %NODE_PATH%
    echo 6. 确定保存所有对话框
    echo 7. 重启命令行或重启电脑
    echo.
    echo 方法2: 临时添加 (本次会话有效)
    echo --------------------------------
    echo 在当前命令行中执行以下命令:
    echo set PATH=%NODE_PATH%;%%PATH%%
    echo.
)

echo.
echo 📋 完成配置后的验证步骤:
echo 1. 重新打开命令行
echo 2. 运行: node --version
echo 3. 运行: npm --version
echo 4. 如果都显示版本号，说明配置成功
echo.

echo 🚀 临时测试 (为本次会话添加路径):
set "PATH=%NODE_PATH%;%PATH%"
echo 当前会话已添加Node.js路径
echo.
echo 测试结果:
node --version 2>nul
if %errorlevel% equ 0 (
    echo ✅ node命令测试成功!
    node --version
) else (
    echo ❌ node命令测试失败
)

npm --version 2>nul
if %errorlevel% equ 0 (
    echo ✅ npm命令测试成功!
    npm --version
) else (
    echo ❌ npm命令测试失败
)

echo.
echo ================================================
echo 🎯 下一步: 请按照上面的"方法1"永久添加环境变量
echo 或者继续使用当前临时配置进行开发
echo ================================================
pause
