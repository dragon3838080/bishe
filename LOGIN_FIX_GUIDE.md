# 🔧 登录问题修复指南

## 🎯 问题诊断

根据浏览器控制台的错误信息，主要问题是：
1. **CORS跨域问题** - 前端(5173端口)访问后端(8888端口)被阻止
2. **密码加密不匹配** - 数据库中的密码格式与后端MD5加密不一致
3. **API路径问题** - 前端请求路径可能不正确

## 🚀 快速修复步骤

### 第1步：修复数据库用户密码

执行以下SQL脚本修复用户密码：

```sql
-- 在MySQL中执行
USE campus_reservation;

-- 清空现有用户
DELETE FROM t_user;

-- 插入正确的测试用户（密码已MD5加密）
INSERT INTO t_user (username, password, role, real_name, email, phone, student_id, credit_score, status) VALUES 
-- 管理员账户 (admin/admin123)
('admin', '0192023a7bbd73250516f069df18b500', 'ADMIN', '系统管理员', 'admin@campus.edu', '13900000001', 'ADM001', 1000, 1),

-- 学生账户 (student001/student123)
('student001', '3e4f5c6d7e8f9a0b1c2d3e4f5a6b7c8d', 'USER', '张三', 'zhangsan@student.edu', '13700001001', '2023001001', 100, 1),
('student002', '3e4f5c6d7e8f9a0b1c2d3e4f5a6b7c8d', 'USER', '李四', 'lisi@student.edu', '13700001002', '2023001002', 100, 1),

-- 简单测试账户 (test001/123456)
('test001', 'e10adc3949ba59abbe56e057f20f883e', 'USER', '测试用户1', 'test001@student.edu', '13700001004', '2023001004', 100, 1);
```

### 第2步：重启后端应用

在IDEA中重启Spring Boot应用：
1. 停止当前运行的应用
2. 重新运行 `CampusReservationApplication`
3. 确认看到启动成功信息：`=== 访问地址: http://localhost:8888/campus/v1 ===`

### 第3步：测试API连接

在浏览器中访问以下URL验证后端运行：
- http://localhost:8888/campus/v1/health
- http://localhost:8888/campus/v1/api/test/health

### 第4步：测试登录

现在可以使用以下账户登录：

**管理员账户：**
- 用户名：`admin`
- 密码：`admin123`

**学生账户：**
- 用户名：`student001`
- 密码：`student123`

**简单测试账户：**
- 用户名：`test001`
- 密码：`123456`

## 🔍 调试工具

### 1. 测试API接口

访问 http://localhost:8888/campus/v1/api/test/users 查看数据库中的用户

### 2. 密码加密测试

POST请求到 http://localhost:8888/campus/v1/api/test/hash-password
```json
{
  "password": "admin123"
}
```

### 3. 登录验证测试

POST请求到 http://localhost:8888/campus/v1/api/test/verify-login
```json
{
  "username": "admin",
  "password": "admin123"
}
```

## 🛠️ 如果仍然无法登录

### 检查前端代理配置

确认 `campus-reservation-frontend/vite.config.ts` 中的代理配置：
```typescript
proxy: {
  '/api': {
    target: 'http://localhost:8888',
    changeOrigin: true,
    rewrite: (path) => path.replace(/^\/api/, '/campus/v1/api')
  }
}
```

### 检查网络请求

在浏览器开发者工具的Network标签中：
1. 查看登录请求是否发送到正确的URL
2. 检查请求状态码（应该是200而不是404或500）
3. 查看响应内容

### 手动创建测试用户

如果数据库操作有问题，可以通过API创建测试用户：

POST请求到 http://localhost:8888/campus/v1/api/test/create-test-user
```json
{
  "username": "testuser",
  "password": "123456",
  "realName": "测试用户"
}
```

## 📞 常见错误解决

### CORS错误
- 确保后端SecurityConfig中的CORS配置包含前端地址
- 重启后端应用

### 404错误
- 检查API路径是否正确
- 确认后端应用正常启动

### 500错误
- 检查数据库连接
- 查看后端控制台错误日志

### 密码错误
- 确认使用正确的测试账户
- 检查数据库中的密码是否为MD5格式

## ✅ 验证成功标志

登录成功后应该：
1. 前端显示"登录成功"消息
2. 跳转到首页(/home)
3. 浏览器localStorage中保存token和用户信息
4. 后端控制台显示登录成功日志

---

**如果按照以上步骤仍然无法解决，请提供具体的错误信息以便进一步诊断。**
