# API连接问题诊断

## 问题分析

从截图可以看出：
1. **400 Bad Request** - 说明请求到达了后端，但参数有问题
2. **AxiosError** - 前端axios请求失败

## 可能的原因

### 1. 认证问题
- JWT Token未正确设置
- Token已过期
- 认证头格式错误

### 2. 请求参数问题
- 分页参数格式错误
- 状态参数不匹配

### 3. 后端验证问题
- @Valid验证失败
- 参数类型不匹配

## 解决方案

### 立即修复步骤：

1. **检查认证状态**
```bash
# 在浏览器控制台执行
console.log('Token:', localStorage.getItem('access_token'))
console.log('User:', localStorage.getItem('user_info'))
```

2. **测试简单的API**
```javascript
// 测试不需要认证的接口
axios.get('/api/spaces/public')
  .then(res => console.log('Public API works:', res))
  .catch(err => console.log('Public API failed:', err))
```

3. **检查认证头**
```javascript
// 检查axios默认头
console.log('Axios headers:', axios.defaults.headers.common)
```

### 代码修复：

1. **简化ReservationController中的参数验证**
2. **添加更详细的错误日志**
3. **确保JWT认证正确工作**

## 快速测试方法

1. 直接访问：http://localhost:8888/campus/v1/api/test
2. 检查后端日志输出
3. 使用Postman测试API

## 下一步行动

1. 重启后端服务
2. 清除浏览器缓存和localStorage
3. 重新登录
4. 测试API连接
