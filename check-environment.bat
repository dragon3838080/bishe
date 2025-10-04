@echo off
chcp 65001 > nul
echo ================================================
echo 🔍 校园预约系统 - 前端开发环境检查工具
echo ================================================
echo.

echo 📋 正在检查开发环境...
echo.

REM 检查Java环境
echo ✅ 检查Java环境:
java -version 2>nul
if %errorlevel% equ 0 (
    echo    ✓ Java已安装
) else (
    echo    ❌ Java未安装或未配置环境变量
)
echo.

REM 检查Maven
echo ✅ 检查Maven:
mvn -version 2>nul
if %errorlevel% equ 0 (
    echo    ✓ Maven已安装
) else (
    echo    ❌ Maven未安装或未配置环境变量
)
echo.

REM 检查Node.js
echo ✅ 检查Node.js:
node --version 2>nul
if %errorlevel% equ 0 (
    echo    ✓ Node.js已安装
    node --version
) else (
    echo    ❌ Node.js未安装
    echo    📥 请从 https://nodejs.org/zh-cn/ 下载安装
)
echo.

REM 检查npm
echo ✅ 检查npm:
npm --version 2>nul
if %errorlevel% equ 0 (
    echo    ✓ npm已安装
    npm --version
) else (
    echo    ❌ npm未安装
)
echo.

REM 检查Git
echo ✅ 检查Git:
git --version 2>nul
if %errorlevel% equ 0 (
    echo    ✓ Git已安装
    git --version
) else (
    echo    ❌ Git未安装
    echo    📥 请从 https://git-scm.com/downloads 下载安装
)
echo.

REM 检查Vue CLI (可选)
echo ✅ 检查Vue CLI (可选):
vue --version 2>nul
if %errorlevel% equ 0 (
    echo    ✓ Vue CLI已安装
    vue --version
) else (
    echo    ⚠️  Vue CLI未安装 (可选)
    echo    💡 如需安装: npm install -g @vue/cli
)
echo.

REM 检查端口占用
echo ✅ 检查端口占用情况:
echo    检查后端端口 8888:
netstat -an | findstr :8888 > nul
if %errorlevel% equ 0 (
    echo    ⚠️  端口8888已被占用
    netstat -ano | findstr :8888
) else (
    echo    ✓ 端口8888可用
)

echo    检查前端端口 5173:
netstat -an | findstr :5173 > nul
if %errorlevel% equ 0 (
    echo    ⚠️  端口5173已被占用
    netstat -ano | findstr :5173
) else (
    echo    ✓ 端口5173可用
)
echo.

REM 检查MySQL服务
echo ✅ 检查MySQL服务:
sc query mysql 2>nul | findstr "RUNNING" > nul
if %errorlevel% equ 0 (
    echo    ✓ MySQL服务正在运行
) else (
    echo    ❌ MySQL服务未运行
    echo    💡 请启动MySQL服务
)
echo.

REM 检查项目文件
echo ✅ 检查项目文件:
if exist "pom.xml" (
    echo    ✓ 后端项目文件存在 (pom.xml)
) else (
    echo    ❌ 后端项目文件不存在
)

if exist "campus-reservation-frontend" (
    echo    ✓ 前端项目目录存在
) else (
    echo    ⚠️  前端项目目录不存在
    echo    💡 需要创建前端项目
)
echo.

echo ================================================
echo 📊 环境检查完成
echo ================================================
echo.
echo 💡 根据检查结果：
echo    1. 如果显示 ❌ 的项目，请先安装对应软件
echo    2. 如果显示 ⚠️  的项目，建议处理但不是必需的
echo    3. 如果显示 ✓ 的项目，说明环境正常
echo.
echo 🚀 下一步操作建议：
if not exist "campus-reservation-frontend" (
    echo    1. 创建前端项目: npm create vue@latest campus-reservation-frontend
    echo    2. 进入项目目录: cd campus-reservation-frontend
    echo    3. 安装依赖: npm install
    echo    4. 启动开发服务器: npm run dev
)
echo.
pause
