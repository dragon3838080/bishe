# 🏫 校园空间预约系统 - 多端解决方案

[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Spring Boot](https://img.shields.io/badge/Spring%20Boot-3.2.1-brightgreen.svg)](https://spring.io/projects/spring-boot)
[![React Native](https://img.shields.io/badge/React%20Native-0.72.6-blue.svg)](https://reactnative.dev/)
[![WeChat Mini Program](https://img.shields.io/badge/WeChat-Mini%20Program-green.svg)](https://developers.weixin.qq.com/miniprogram/dev/framework/)

> 🎓 **毕业设计项目** - 完整的多端校园空间预约管理系统，支持微信小程序、Android、iOS三端同步使用

## 📱 支持平台
- ✅ **微信小程序** - 基于原生小程序开发，无框架依赖
- ✅ **Android应用** - React Native跨平台开发
- ✅ **iOS应用** - React Native跨平台开发
- ✅ **Web管理后台** - Vue.js响应式管理界面
- ✅ **后端API** - Spring Boot RESTful服务

## 🎯 核心功能
- 🏢 **空间管理** - 会议室、图书馆、实验室等多类型空间预约
- 👥 **用户管理** - 学生、教师、管理员三级权限控制
- 📅 **预约管理** - 实时预约、修改、取消、续约功能
- 📱 **扫码签到** - 动态二维码生成与扫描验证
- 📊 **数据统计** - 使用率分析、热门空间、用户行为报表
- 🔔 **消息通知** - 预约提醒、状态变更、系统公告推送
- 🔍 **智能搜索** - 多条件筛选、地理位置、时间段查询
- 💰 **费用管理** - 免费/付费空间、在线支付集成

## 📁 项目结构
```
campus-reservation-system/
├── 📱 miniprogram/          # 微信小程序（原生开发）
│   ├── pages/              # 页面文件
│   ├── components/         # 自定义组件
│   ├── utils/              # 工具函数
│   └── images/             # 图片资源
├── 📲 mobile-app/           # React Native移动应用
│   ├── src/screens/        # 页面组件
│   ├── src/components/     # 通用组件
│   ├── src/services/       # API服务
│   └── src/styles/         # 样式主题
├── 🌐 web-admin/           # Web管理后台
│   ├── src/views/          # 页面视图
│   ├── src/components/     # Vue组件
│   └── src/api/            # 接口管理
├── ⚙️ backend/             # Spring Boot后端
│   ├── src/main/java/      # Java源码
│   ├── src/main/resources/ # 配置文件
│   └── src/test/           # 测试代码
├── 🔧 shared/              # 共享配置和工具
│   ├── api-config.js       # API接口配置
│   └── constants.js        # 常量定义
├── 📚 docs/               # 项目文档
│   ├── DEPLOYMENT.md       # 部署指南
│   ├── API.md              # API文档
│   └── DEVELOPMENT.md      # 开发指南
└── 🚀 scripts/            # 启动脚本
    ├── start-all.sh        # Linux/Mac启动脚本
    └── start-all.bat       # Windows启动脚本
```

## ⚡ 一键启动

### Windows用户
```bash
# 双击运行或在命令行执行
scripts\start-all.bat
```

### Linux/Mac用户
```bash
# 给脚本执行权限并运行
chmod +x scripts/start-all.sh
./scripts/start-all.sh
```

### 手动启动各服务

#### 1. 📱 微信小程序
```bash
# 使用微信开发者工具打开 miniprogram 目录
# 选择测试号，点击导入即可
```

#### 2. 📲 移动应用 (React Native)
```bash
cd mobile-app
npm install

# Android开发
npx react-native run-android

# iOS开发
npx react-native run-ios
```

#### 3. 🌐 Web管理后台
```bash
cd web-admin
npm install
npm run dev
```

#### 4. ⚙️ 后端服务
```bash
cd backend
mvn clean compile
mvn spring-boot:run
```

## 🔧 开发环境要求

### 必需软件
- **Java**: OpenJDK 17+ (推荐使用 Amazon Corretto)
- **Node.js**: 16.x+ (推荐使用 LTS 版本)
- **Maven**: 3.8+ (用于后端构建)
- **MySQL**: 8.0+ (数据库)

### 开发工具
- **微信开发者工具**: 最新稳定版
- **Android Studio**: 用于Android开发和模拟器
- **Xcode**: 用于iOS开发 (仅Mac)
- **VS Code**: 推荐的代码编辑器

### 可选工具
- **Redis**: 6.0+ (用于缓存，可选)
- **Nginx**: 1.18+ (用于生产环境)
- **Docker**: 用于容器化部署

## 🌟 功能特色

### 🎨 用户界面
- **现代化设计**: 渐变色彩、圆角卡片、毛玻璃效果
- **响应式布局**: 适配不同屏幕尺寸和设备
- **暗黑模式**: 支持系统主题切换
- **无障碍访问**: 符合WCAG 2.1标准

### 🚀 技术亮点
- **微服务架构**: 模块化设计，易于扩展
- **RESTful API**: 标准化接口，支持多端调用
- **JWT认证**: 无状态身份验证
- **Redis缓存**: 提升系统性能
- **实时通信**: WebSocket消息推送
- **二维码技术**: 动态生成与验证

### 📊 数据分析
- **使用统计**: 空间利用率、用户活跃度
- **热力图**: 可视化空间使用情况
- **预测分析**: 基于历史数据的需求预测
- **报表导出**: Excel、PDF格式报表

## 🔐 安全特性
- **数据加密**: 敏感信息AES加密存储
- **SQL注入防护**: MyBatis参数化查询
- **XSS防护**: 输入输出过滤
- **CSRF防护**: Token验证机制
- **访问控制**: 基于角色的权限管理
- **审计日志**: 完整的操作记录

## 📱 平台特性对比

| 功能 | 微信小程序 | Android | iOS | Web管理 |
|------|-----------|---------|-----|---------|
| 空间预约 | ✅ | ✅ | ✅ | ✅ |
| 扫码签到 | ✅ | ✅ | ✅ | ❌ |
| 消息推送 | ✅ | ✅ | ✅ | ✅ |
| 离线缓存 | ✅ | ✅ | ✅ | ✅ |
| 地理定位 | ✅ | ✅ | ✅ | ❌ |
| 数据统计 | 📊 基础 | 📊 基础 | 📊 基础 | 📈 完整 |
| 用户管理 | ❌ | ❌ | ❌ | ✅ |
| 系统配置 | ❌ | ❌ | ❌ | ✅ |

## 📞 技术支持

### 开发团队
- **项目负责人**: 毕业设计小组
- **技术架构**: Full Stack Team
- **UI/UX设计**: Design Team

### 版本信息
- **当前版本**: v1.0.0
- **发布日期**: 2025年1月
- **更新周期**: 持续迭代

### 联系方式
- **技术交流**: campus-tech@example.com
- **问题反馈**: [GitHub Issues](https://github.com/campus-reservation/issues)
- **项目文档**: [在线文档](https://docs.campus-reservation.com)

## 📄 开源协议
本项目采用 [MIT License](LICENSE) 开源协议，欢迎学习和使用。
