# 🏫 校园空间动态预约系统

## 项目概述
基于Spring Boot + MyBatis + JPA的校园空间动态预约系统，支持用户预约各类校园空间（教室、会议室、实验室等）。

## 🚀 快速启动指南

### 1. 数据库准备
执行根目录下的 `database_setup.sql` 文件：
```bash
mysql -u root -p < database_setup.sql
```

### 2. 配置检查
确认 `src/main/resources/application.properties` 中的数据库配置：
```properties
spring.datasource.url=jdbc:mysql://localhost:3306/campus_reservation
spring.datasource.username=root
spring.datasource.password=123456
```

### 3. 启动应用
```bash
mvn spring-boot:run
```

### 4. 访问地址
- 应用访问：http://localhost:8081/campus/v1
- API文档基础路径：http://localhost:8081/campus/v1

## 📊 数据库设计

### 核心表结构
1. **t_user** - 用户表（管理员/普通用户）
2. **t_space** - 空间表（教室、会议室等）
3. **t_reservation** - 预约表（预约记录）

### 主要字段
- 用户：username, password, role, credit_score
- 空间：name, location, type, capacity, status
- 预约：user_id, space_id, start_time, end_time, status

## 🏗️ 项目结构

```
src/main/java/com/qf/
├── entity/           # 实体类
│   ├── User.java
│   ├── Space.java
│   └── Reservation.java
├── dao/              # 数据访问层（MyBatis）
├── service/          # 业务逻辑层
├── controller/       # 控制器层
└── CampusReservationApplication.java  # 启动类
```

## 🔧 技术栈
- **框架**: Spring Boot 2.2.2
- **数据访问**: MyBatis + JPA/Hibernate
- **数据库**: MySQL 8.0+
- **构建工具**: Maven
- **开发语言**: Java 8+

## 📋 功能模块

### 用户管理
- 用户注册/登录
- 角色权限管理（ADMIN/USER）
- 信誉分系统

### 空间管理
- 空间信息维护
- 空间类型分类
- 空间状态管理

### 预约管理
- 预约申请/审核
- 预约状态跟踪
- 签到/签退功能

## 🎯 API接口设计

### 基础路径
`http://localhost:8081/campus/v1`

### 主要接口
- POST `/user/register` - 用户注册
- POST `/user/login` - 用户登录
- GET `/space/list` - 空间列表
- POST `/reservation/create` - 创建预约
- GET `/reservation/my` - 我的预约

## 🔐 默认账户
```
管理员：admin / admin123
测试用户1：student001 / student123
测试用户2：student002 / student123
```

## 📝 开发计划

### 第一阶段 ✅
- [x] 数据库设计与创建
- [x] 实体类定义
- [x] 项目基础架构

### 第二阶段 🚧
- [ ] 用户管理功能
- [ ] 空间管理功能
- [ ] 基础预约功能

### 第三阶段 📋
- [ ] 预约审核流程
- [ ] 信誉分系统
- [ ] 通知提醒功能

## 🛠️ 开发环境要求
- JDK 8+
- Maven 3.6+
- MySQL 8.0+
- IDE（推荐IntelliJ IDEA）

## 📞 联系方式
如有问题，请联系开发团队。

---
*校园空间动态预约系统 v1.0*
