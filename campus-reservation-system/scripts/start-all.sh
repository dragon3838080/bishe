#!/bin/bash

# 校园空间预约系统 - 一键启动脚本
# 支持微信小程序、Android、iOS多端开发环境

echo "🏫 校园空间预约系统 - 多端开发环境启动"
echo "================================================"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查命令是否存在
check_command() {
    if ! command -v $1 &> /dev/null; then
        echo -e "${RED}❌ $1 未安装，请先安装 $1${NC}"
        return 1
    else
        echo -e "${GREEN}✅ $1 已安装${NC}"
        return 0
    fi
}

# 检查端口是否被占用
check_port() {
    if lsof -Pi :$1 -sTCP:LISTEN -t >/dev/null ; then
        echo -e "${YELLOW}⚠️  端口 $1 已被占用${NC}"
        return 1
    else
        echo -e "${GREEN}✅ 端口 $1 可用${NC}"
        return 0
    fi
}

# 启动后端服务
start_backend() {
    echo -e "${BLUE}🚀 启动后端服务...${NC}"
    
    if [ ! -f "backend/pom.xml" ]; then
        echo -e "${RED}❌ 后端项目不存在${NC}"
        return 1
    fi
    
    cd backend
    
    # 检查Maven
    if ! check_command "mvn"; then
        return 1
    fi
    
    # 检查Java
    if ! check_command "java"; then
        return 1
    fi
    
    # 检查端口
    if ! check_port 8080; then
        echo -e "${YELLOW}请先停止占用8080端口的进程${NC}"
        return 1
    fi
    
    echo "📦 编译后端项目..."
    mvn clean compile -q
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ 后端编译成功${NC}"
        echo "🚀 启动Spring Boot应用..."
        mvn spring-boot:run &
        BACKEND_PID=$!
        echo "后端服务PID: $BACKEND_PID"
        sleep 5
        echo -e "${GREEN}✅ 后端服务启动成功 - http://localhost:8080${NC}"
    else
        echo -e "${RED}❌ 后端编译失败${NC}"
        return 1
    fi
    
    cd ..
}

# 启动React Native开发服务器
start_react_native() {
    echo -e "${BLUE}📱 启动React Native开发服务器...${NC}"
    
    if [ ! -f "mobile-app/package.json" ]; then
        echo -e "${RED}❌ React Native项目不存在${NC}"
        return 1
    fi
    
    cd mobile-app
    
    # 检查Node.js
    if ! check_command "node"; then
        return 1
    fi
    
    # 检查npm
    if ! check_command "npm"; then
        return 1
    fi
    
    # 检查端口
    if ! check_port 8081; then
        echo -e "${YELLOW}请先停止占用8081端口的进程${NC}"
        return 1
    fi
    
    echo "📦 安装依赖..."
    npm install --silent
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ 依赖安装成功${NC}"
        echo "🚀 启动Metro服务器..."
        npx react-native start &
        RN_PID=$!
        echo "React Native服务PID: $RN_PID"
        sleep 3
        echo -e "${GREEN}✅ React Native开发服务器启动成功 - http://localhost:8081${NC}"
    else
        echo -e "${RED}❌ 依赖安装失败${NC}"
        return 1
    fi
    
    cd ..
}

# 显示微信小程序启动说明
show_miniprogram_guide() {
    echo -e "${BLUE}📱 微信小程序启动说明${NC}"
    echo "================================================"
    echo "1. 打开微信开发者工具"
    echo "2. 选择 '导入项目'"
    echo "3. 项目目录选择: $(pwd)/miniprogram"
    echo "4. AppID选择: 测试号"
    echo "5. 点击 '导入' 按钮"
    echo "6. 等待项目加载完成"
    echo -e "${GREEN}✅ 微信小程序开发环境配置完成${NC}"
    echo ""
}

# 显示系统状态
show_status() {
    echo -e "${BLUE}📊 系统状态检查${NC}"
    echo "================================================"
    
    # 检查后端服务
    if curl -s http://localhost:8080/api/system/health > /dev/null; then
        echo -e "${GREEN}✅ 后端服务运行正常${NC}"
    else
        echo -e "${RED}❌ 后端服务未响应${NC}"
    fi
    
    # 检查React Native服务
    if curl -s http://localhost:8081/status > /dev/null; then
        echo -e "${GREEN}✅ React Native服务运行正常${NC}"
    else
        echo -e "${YELLOW}⚠️  React Native服务状态未知${NC}"
    fi
    
    echo ""
}

# 显示访问地址
show_urls() {
    echo -e "${BLUE}🌐 访问地址${NC}"
    echo "================================================"
    echo -e "后端API:        ${GREEN}http://localhost:8080/api${NC}"
    echo -e "API文档:        ${GREEN}http://localhost:8080/swagger-ui.html${NC}"
    echo -e "React Native:   ${GREEN}http://localhost:8081${NC}"
    echo -e "微信小程序:     ${GREEN}使用微信开发者工具打开 miniprogram 目录${NC}"
    echo ""
}

# 显示开发提示
show_dev_tips() {
    echo -e "${BLUE}💡 开发提示${NC}"
    echo "================================================"
    echo "• 后端代码修改后会自动重启"
    echo "• React Native支持热重载"
    echo "• 微信小程序需要手动刷新"
    echo "• 数据库连接配置在 backend/src/main/resources/application.yml"
    echo "• API接口文档: http://localhost:8080/swagger-ui.html"
    echo ""
}

# 主函数
main() {
    echo -e "${GREEN}开始启动多端开发环境...${NC}"
    echo ""
    
    # 检查基础环境
    echo -e "${BLUE}🔍 检查开发环境...${NC}"
    
    # 启动后端服务
    if start_backend; then
        echo ""
    else
        echo -e "${RED}❌ 后端服务启动失败${NC}"
        exit 1
    fi
    
    # 启动React Native
    if start_react_native; then
        echo ""
    else
        echo -e "${YELLOW}⚠️  React Native启动失败，但不影响其他服务${NC}"
        echo ""
    fi
    
    # 显示微信小程序说明
    show_miniprogram_guide
    
    # 等待服务启动
    echo "⏳ 等待服务完全启动..."
    sleep 10
    
    # 显示状态
    show_status
    
    # 显示访问地址
    show_urls
    
    # 显示开发提示
    show_dev_tips
    
    echo -e "${GREEN}🎉 多端开发环境启动完成！${NC}"
    echo -e "${YELLOW}按 Ctrl+C 停止所有服务${NC}"
    
    # 等待用户中断
    trap 'echo -e "\n${YELLOW}正在停止所有服务...${NC}"; kill $BACKEND_PID $RN_PID 2>/dev/null; exit 0' INT
    
    while true; do
        sleep 1
    done
}

# 检查是否在项目根目录
if [ ! -f "README.md" ] || [ ! -d "miniprogram" ] || [ ! -d "backend" ]; then
    echo -e "${RED}❌ 请在项目根目录运行此脚本${NC}"
    exit 1
fi

# 运行主函数
main
