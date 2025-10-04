# 🏫 校园空间动态预约系统 - API测试指南

## 🚀 项目启动

### 1. 数据库准备
```sql
-- 执行根目录下的数据库脚本
mysql -u root -p < database_setup.sql
```

### 2. 启动应用
```bash
mvn spring-boot:run
```

### 3. 验证启动
应用成功启动后，访问：`http://localhost:8081/campus/v1`

---

## 📋 API接口测试

### 用户管理模块

#### 1. 用户注册
- **URL**: `POST http://localhost:8081/campus/v1/user/register`
- **请求体**:
```json
{
    "username": "student001",
    "password": "123456",
    "realName": "张三",
    "email": "zhangsan@student.edu",
    "phone": "13800138001",
    "studentId": "20240001"
}
```

#### 2. 用户登录
- **URL**: `POST http://localhost:8081/campus/v1/user/login`
- **请求体**:
```json
{
    "username": "student001",
    "password": "123456"
}
```

#### 3. 查询用户信息
- **URL**: `GET http://localhost:8081/campus/v1/user/1`

#### 4. 更新用户信息
- **URL**: `PUT http://localhost:8081/campus/v1/user/update`
- **请求体**:
```json
{
    "id": 1,
    "realName": "张三（更新）",
    "email": "zhangsan_new@student.edu"
}
```

#### 5. 查询用户列表
- **URL**: `GET http://localhost:8081/campus/v1/user/list?page=1&size=10`

---

### 空间管理模块

#### 1. 添加空间
- **URL**: `POST http://localhost:8081/campus/v1/space/add`
- **请求体**:
```json
{
    "name": "会议室A-101",
    "location": "教学楼A栋1楼101室",
    "type": "MEETING_ROOM",
    "capacity": 20,
    "description": "配备投影仪的会议室",
    "equipment": "投影仪,音响,白板"
}
```

#### 2. 查询所有空间
- **URL**: `GET http://localhost:8081/campus/v1/space/all`

#### 3. 查询可用空间
- **URL**: `GET http://localhost:8081/campus/v1/space/available?startTime=2024-01-20 09:00:00&endTime=2024-01-20 11:00:00`

#### 4. 分页查询空间
- **URL**: `GET http://localhost:8081/campus/v1/space/list?page=1&size=5&keyword=会议室`

#### 5. 根据类型查询空间
- **URL**: `GET http://localhost:8081/campus/v1/space/type/MEETING_ROOM`

---

### 预约管理模块

#### 1. 创建预约
- **URL**: `POST http://localhost:8081/campus/v1/reservation/create`
- **请求体**:
```json
{
    "userId": 1,
    "spaceId": 1,
    "startTime": "2024-01-20T09:00:00",
    "endTime": "2024-01-20T11:00:00",
    "purpose": "小组学习讨论",
    "participantsCount": 5
}
```

#### 2. 查询用户预约
- **URL**: `GET http://localhost:8081/campus/v1/reservation/user/1`

#### 3. 查询空间预约
- **URL**: `GET http://localhost:8081/campus/v1/reservation/space/1`

#### 4. 用户签到
- **URL**: `POST http://localhost:8081/campus/v1/reservation/1/check-in`

#### 5. 用户签退
- **URL**: `POST http://localhost:8081/campus/v1/reservation/1/check-out`

#### 6. 取消预约
- **URL**: `POST http://localhost:8081/campus/v1/reservation/1/cancel`
- **请求体**:
```json
{
    "userId": 1
}
```

#### 7. 查询预约详情
- **URL**: `GET http://localhost:8081/campus/v1/reservation/1/details`

---

## 🔧 测试场景

### 完整测试流程

1. **用户注册** → 创建测试用户
2. **用户登录** → 验证用户凭据
3. **添加空间** → 创建测试空间
4. **查询可用空间** → 验证空间可用性
5. **创建预约** → 预约空间
6. **用户签到** → 确认到达
7. **用户签退** → 完成预约
8. **查询预约历史** → 验证记录

### 边界测试

1. **时间冲突测试**：
   - 创建重叠时间的预约
   - 验证系统拒绝冲突预约

2. **权限测试**：
   - 尝试取消他人预约
   - 验证权限控制

3. **状态流转测试**：
   - 测试预约状态变化
   - 验证状态逻辑正确

---

## 📊 数据验证

### 数据库检查
```sql
-- 检查用户数据
SELECT * FROM t_user;

-- 检查空间数据
SELECT * FROM t_space;

-- 检查预约数据
SELECT * FROM t_reservation;

-- 查询预约详情（关联查询）
SELECT 
    r.id as reservation_id,
    u.username,
    s.name as space_name,
    r.start_time,
    r.end_time,
    r.status
FROM t_reservation r
JOIN t_user u ON r.user_id = u.id
JOIN t_space s ON r.space_id = s.id;
```

---

## ❗ 常见问题

### 1. 数据库连接失败
- 检查MySQL服务是否启动
- 验证数据库配置信息
- 确认数据库 `campus_reservation` 已创建

### 2. 404错误
- 检查URL路径是否正确
- 确认应用已正常启动
- 验证端口8081是否可用

### 3. 参数错误
- 检查JSON格式是否正确
- 确认必填字段已提供
- 验证数据类型匹配

### 4. 时间格式错误
- 使用标准格式：`yyyy-MM-dd HH:mm:ss`
- 或ISO格式：`yyyy-MM-ddTHH:mm:ss`

---

## 🎯 成功标准

✅ 所有API接口返回正确的HTTP状态码  
✅ 数据库记录正确插入和更新  
✅ 业务逻辑验证正常工作  
✅ 错误处理机制有效  
✅ 日志信息完整记录  

---

*校园空间动态预约系统测试指南 v1.0*
