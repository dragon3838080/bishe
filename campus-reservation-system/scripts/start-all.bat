@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: 校园空间预约系统 - Windows一键启动脚本
:: 支持微信小程序、Android、iOS多端开发环境

echo.
echo 🏫 校园空间预约系统 - 多端开发环境启动
echo ================================================
echo.

:: 检查是否在项目根目录
if not exist "README.md" (
    echo ❌ 请在项目根目录运行此脚本
    pause
    exit /b 1
)

if not exist "miniprogram" (
    echo ❌ 微信小程序目录不存在
    pause
    exit /b 1
)

if not exist "backend" (
    echo ❌ 后端项目目录不存在
    pause
    exit /b 1
)

:: 检查Java环境
echo 🔍 检查Java环境...
java -version >nul 2>&1
if errorlevel 1 (
    echo ❌ Java未安装或未配置环境变量
    echo 请安装Java 17+并配置JAVA_HOME环境变量
    pause
    exit /b 1
) else (
    echo ✅ Java环境正常
)

:: 检查Maven环境
echo 🔍 检查Maven环境...
mvn -version >nul 2>&1
if errorlevel 1 (
    echo ❌ Maven未安装或未配置环境变量
    echo 请安装Maven并配置PATH环境变量
    pause
    exit /b 1
) else (
    echo ✅ Maven环境正常
)

:: 检查Node.js环境
echo 🔍 检查Node.js环境...
node -v >nul 2>&1
if errorlevel 1 (
    echo ❌ Node.js未安装或未配置环境变量
    echo 请安装Node.js 16+并配置PATH环境变量
    pause
    exit /b 1
) else (
    echo ✅ Node.js环境正常
)

:: 检查端口占用
echo 🔍 检查端口占用...
netstat -an | findstr ":8080" >nul
if not errorlevel 1 (
    echo ⚠️  端口8080已被占用，请先停止占用该端口的进程
    echo 可以使用命令: netstat -ano | findstr :8080 查看占用进程
    pause
    exit /b 1
) else (
    echo ✅ 端口8080可用
)

netstat -an | findstr ":8081" >nul
if not errorlevel 1 (
    echo ⚠️  端口8081已被占用，请先停止占用该端口的进程
    pause
    exit /b 1
) else (
    echo ✅ 端口8081可用
)

echo.
echo 🚀 开始启动服务...
echo.

:: 启动后端服务
echo 📦 启动后端服务...
cd backend
echo 正在编译后端项目...
call mvn clean compile -q
if errorlevel 1 (
    echo ❌ 后端编译失败
    cd ..
    pause
    exit /b 1
)

echo ✅ 后端编译成功
echo 🚀 启动Spring Boot应用...
start "Campus Backend" cmd /k "mvn spring-boot:run"
cd ..

:: 等待后端启动
echo ⏳ 等待后端服务启动...
timeout /t 10 /nobreak >nul

:: 启动React Native开发服务器
if exist "mobile-app" (
    echo 📱 启动React Native开发服务器...
    cd mobile-app
    
    echo 📦 安装依赖...
    call npm install --silent
    if errorlevel 1 (
        echo ❌ 依赖安装失败
        cd ..
        goto :show_miniprogram
    )
    
    echo ✅ 依赖安装成功
    echo 🚀 启动Metro服务器...
    start "React Native Metro" cmd /k "npx react-native start"
    cd ..
    
    echo ✅ React Native开发服务器启动成功
) else (
    echo ⚠️  React Native项目目录不存在，跳过启动
)

:show_miniprogram
:: 显示微信小程序启动说明
echo.
echo 📱 微信小程序启动说明
echo ================================================
echo 1. 打开微信开发者工具
echo 2. 选择 '导入项目'
echo 3. 项目目录选择: %CD%\miniprogram
echo 4. AppID选择: 测试号
echo 5. 点击 '导入' 按钮
echo 6. 等待项目加载完成
echo ✅ 微信小程序开发环境配置完成
echo.

:: 等待服务完全启动
echo ⏳ 等待所有服务完全启动...
timeout /t 15 /nobreak >nul

:: 检查服务状态
echo 📊 检查服务状态...
echo ================================================

:: 检查后端服务
curl -s http://localhost:8080/api/system/health >nul 2>&1
if not errorlevel 1 (
    echo ✅ 后端服务运行正常
) else (
    echo ❌ 后端服务未响应，请检查控制台输出
)

:: 显示访问地址
echo.
echo 🌐 访问地址
echo ================================================
echo 后端API:        http://localhost:8080/api
echo API文档:        http://localhost:8080/swagger-ui.html
echo React Native:   http://localhost:8081
echo 微信小程序:     使用微信开发者工具打开 miniprogram 目录
echo.

:: 显示开发提示
echo 💡 开发提示
echo ================================================
echo • 后端代码修改后会自动重启
echo • React Native支持热重载
echo • 微信小程序需要手动刷新
echo • 数据库连接配置在 backend\src\main\resources\application.yml
echo • API接口文档: http://localhost:8080/swagger-ui.html
echo • 按任意键打开API文档页面
echo.

echo 🎉 多端开发环境启动完成！
echo.
echo 提示：
echo - 关闭此窗口将不会停止已启动的服务
echo - 如需停止服务，请关闭对应的命令行窗口
echo - 或者使用任务管理器结束相关进程
echo.

:: 询问是否打开API文档
set /p choice="是否打开API文档页面？(y/n): "
if /i "%choice%"=="y" (
    start http://localhost:8080/swagger-ui.html
)

:: 询问是否打开微信开发者工具
set /p choice="是否需要打开微信开发者工具？(y/n): "
if /i "%choice%"=="y" (
    echo 请手动打开微信开发者工具并导入项目
    echo 项目路径: %CD%\miniprogram
)

echo.
echo 开发环境已准备就绪！
pause
