# 🚀 校园空间预约系统 - 部署指南

## 📋 系统要求

### 服务器环境
- **操作系统**: Ubuntu 20.04+ / CentOS 8+ / Windows Server 2019+
- **CPU**: 2核心以上
- **内存**: 4GB以上
- **存储**: 50GB以上
- **网络**: 公网IP，开放80、443、8080端口

### 软件依赖
- **Java**: OpenJDK 17+
- **Node.js**: 16.x+
- **MySQL**: 8.0+
- **Nginx**: 1.18+
- **Redis**: 6.0+ (可选，用于缓存)

## 🗄️ 数据库部署

### 1. 安装MySQL
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install mysql-server-8.0

# CentOS/RHEL
sudo yum install mysql-server
sudo systemctl start mysqld
sudo systemctl enable mysqld
```

### 2. 创建数据库
```sql
CREATE DATABASE campus_reservation CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER 'campus_user'@'%' IDENTIFIED BY 'your_password';
GRANT ALL PRIVILEGES ON campus_reservation.* TO 'campus_user'@'%';
FLUSH PRIVILEGES;
```

### 3. 导入初始数据
```bash
mysql -u campus_user -p campus_reservation < database/init.sql
```

## 🖥️ 后端部署

### 1. 构建应用
```bash
cd backend
mvn clean package -DskipTests
```

### 2. 配置文件
编辑 `application-prod.yml`:
```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/campus_reservation
    username: campus_user
    password: your_password
  
server:
  port: 8080

jwt:
  secret: your-jwt-secret-key
```

### 3. 启动服务
```bash
# 方式1: 直接运行
java -jar -Dspring.profiles.active=prod target/reservation-system-1.0.0.jar

# 方式2: 使用systemd服务
sudo cp scripts/campus-reservation.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl start campus-reservation
sudo systemctl enable campus-reservation
```

## 📱 微信小程序部署

### 1. 配置小程序
编辑 `miniprogram/app.js`:
```javascript
globalData: {
  baseUrl: 'https://your-domain.com/api'
}
```

### 2. 上传代码
1. 使用微信开发者工具打开 `miniprogram` 目录
2. 点击"上传"按钮
3. 填写版本号和项目备注
4. 提交审核

### 3. 发布小程序
1. 登录微信公众平台
2. 进入版本管理
3. 提交审核通过后发布

## 📲 移动应用部署

### 1. Android打包
```bash
cd mobile-app
npm install
npx react-native bundle --platform android --dev false --entry-file index.js --bundle-output android/app/src/main/assets/index.android.bundle
cd android
./gradlew assembleRelease
```

### 2. iOS打包
```bash
cd mobile-app
npm install
cd ios
pod install
# 使用Xcode打开项目进行Archive
```

### 3. 应用商店发布
- **Android**: 上传到Google Play Store或其他应用商店
- **iOS**: 上传到App Store Connect

## 🌐 Web管理后台部署

### 1. 构建前端
```bash
cd web-admin
npm install
npm run build
```

### 2. Nginx配置
```nginx
server {
    listen 80;
    server_name your-domain.com;
    
    # 前端静态文件
    location / {
        root /var/www/campus-reservation/web-admin/dist;
        try_files $uri $uri/ /index.html;
    }
    
    # API代理
    location /api/ {
        proxy_pass http://localhost:8080/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

## 🔒 HTTPS配置

### 1. 申请SSL证书
```bash
# 使用Let's Encrypt
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d your-domain.com
```

### 2. 自动续期
```bash
sudo crontab -e
# 添加以下行
0 12 * * * /usr/bin/certbot renew --quiet
```

## 📊 监控配置

### 1. 应用监控
```yaml
# application-prod.yml
management:
  endpoints:
    web:
      exposure:
        include: health,info,metrics,prometheus
  endpoint:
    health:
      show-details: always
```

### 2. 日志配置
```yaml
logging:
  level:
    com.campus.reservation: INFO
  file:
    name: /var/log/campus-reservation/app.log
  logback:
    rollingpolicy:
      max-file-size: 100MB
      max-history: 30
```

## 🔧 性能优化

### 1. 数据库优化
```sql
-- 创建索引
CREATE INDEX idx_reservation_user_id ON t_reservation(user_id);
CREATE INDEX idx_reservation_space_id ON t_reservation(space_id);
CREATE INDEX idx_reservation_time ON t_reservation(start_time, end_time);
```

### 2. 缓存配置
```yaml
spring:
  cache:
    type: redis
  redis:
    host: localhost
    port: 6379
    timeout: 2000ms
```

### 3. 连接池优化
```yaml
spring:
  datasource:
    hikari:
      maximum-pool-size: 20
      minimum-idle: 5
      connection-timeout: 30000
      idle-timeout: 600000
```

## 🛡️ 安全配置

### 1. 防火墙设置
```bash
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

### 2. 数据库安全
```bash
mysql_secure_installation
```

### 3. 应用安全
- 定期更新依赖包
- 使用强密码
- 启用访问日志
- 配置限流策略

## 📝 部署检查清单

- [ ] 数据库连接正常
- [ ] 后端服务启动成功
- [ ] API接口可访问
- [ ] 微信小程序配置正确
- [ ] 移动应用打包成功
- [ ] Web管理后台部署完成
- [ ] HTTPS证书配置
- [ ] 监控系统运行
- [ ] 备份策略制定
- [ ] 安全配置完成

## 🆘 故障排除

### 常见问题
1. **数据库连接失败**: 检查数据库服务状态和连接配置
2. **API接口404**: 检查Nginx配置和后端服务状态
3. **小程序无法访问**: 检查域名配置和HTTPS证书
4. **移动应用闪退**: 检查API地址和网络连接

### 日志查看
```bash
# 应用日志
tail -f /var/log/campus-reservation/app.log

# Nginx日志
tail -f /var/log/nginx/access.log
tail -f /var/log/nginx/error.log

# 系统服务日志
sudo journalctl -u campus-reservation -f
```

## 📞 技术支持

- **文档**: [项目Wiki](https://github.com/campus-reservation/wiki)
- **问题反馈**: [GitHub Issues](https://github.com/campus-reservation/issues)
- **技术交流**: campus-tech@example.com
