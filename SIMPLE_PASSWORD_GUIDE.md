# 简化密码系统操作指南

## 修改内容总结

已将系统从BCrypt加密密码改为明文密码存储，统一使用 `123456` 作为所有测试用户的密码。

## 修改的文件

### 1. 数据库相关
- `database_enhancement.sql` - 添加了测试用户数据，所有用户密码都是 `123456`
- `test_simple_login.sql` - 新增的密码验证测试脚本
- 删除了 `CREATE_TEST_USERS.sql`（已整合到主数据库脚本中）

### 2. 后端代码
- `AuthServiceImpl.java` - 移除密码加密，改为明文比较
- `UserServiceImpl.java` - 移除所有密码加密逻辑
- `SecurityConfig.java` - 移除PasswordEncoder Bean
- `TestController.java` - 简化密码处理
- `PasswordTestController.java` - 重写为明文密码测试
- `PasswordTest.java` - 简化为明文测试

## 测试用户信息

所有测试用户的密码都是：`123456`

| 用户名 | 密码 | 角色 | 姓名 |
|--------|------|------|------|
| admin | 123456 | ADMIN | 系统管理员 |
| student001 | 123456 | USER | 张三 |
| student002 | 123456 | USER | 李四 |
| teacher001 | 123456 | TEACHER | 王老师 |

## 部署步骤

1. **停止后端服务**
   ```bash
   # 如果后端正在运行，先停止
   kill-backend.bat
   ```

2. **执行数据库脚本**
   ```sql
   -- 在MySQL中执行
   source database_enhancement.sql;
   ```

3. **验证数据库**
   ```sql
   -- 执行测试脚本验证密码
   source test_simple_login.sql;
   ```

4. **重新编译并启动后端**
   ```bash
   mvn clean compile
   mvn spring-boot:run
   ```

5. **测试登录**
   - 访问前端快速登录页面：`http://localhost:5173/quick-login`
   - 使用任意测试用户（如 admin/123456）登录
   - 验证QR码生成和预约功能

## API测试

可以使用以下API进行测试：

```bash
# 登录测试
POST http://localhost:8080/api/auth/login
{
    "username": "student001",
    "password": "123456"
}

# 密码验证测试
POST http://localhost:8080/api/test/verify-password?password1=123456&password2=123456

# 获取测试用户信息
GET http://localhost:8080/api/test/test-users-info
```

## 注意事项

1. 这是为了简化开发和测试而做的修改
2. 生产环境中绝不应该使用明文密码
3. 所有密码相关的加密逻辑都已移除
4. 如需恢复加密，需要重新引入PasswordEncoder并修改相关代码

## 故障排除

如果登录仍然失败：
1. 检查数据库中用户密码是否为 `123456`
2. 检查后端日志是否有异常
3. 使用测试API验证密码比较逻辑
4. 确认JWT token生成和验证正常
