# 🛠️ 前端开发环境完整安装指南

## 📋 当前环境状态
- ✅ Java 1.8.0_221 (已安装)
- ✅ Maven 3.6.3 (已安装) 
- ✅ Git 2.51.0 (已安装)
- ❌ Node.js (需要安装)
- ❌ npm (随Node.js安装)

## 🚀 安装步骤

### 第一步：安装Node.js

#### 1.1 下载Node.js
- 访问官网：https://nodejs.org/zh-cn/
- 选择 **LTS版本** (长期支持版，更稳定)
- 推荐版本：Node.js 18.x 或 20.x

#### 1.2 安装过程
1. 运行下载的 `.msi` 安装文件
2. 安装向导中选择：
   - ✅ 勾选 "Add to PATH environment variable"
   - ✅ 勾选 "Install additional tools for Node.js" (可选)
3. 完成安装后**重启电脑**

#### 1.3 验证安装
```bash
# 打开新的命令行窗口
node --version
npm --version

# 如果显示版本号，说明安装成功
```

### 第二步：配置npm (可选但推荐)

#### 2.1 设置国内镜像源
```bash
# 设置淘宝镜像源（提升下载速度）
npm config set registry https://registry.npmmirror.com

# 验证配置
npm config get registry
```

#### 2.2 设置全局安装路径 (可选)
```bash
# 查看当前路径
npm config get prefix

# 如果需要更改（可选）
npm config set prefix "D:\nodejs\global"
npm config set cache "D:\nodejs\cache"
```

### 第三步：安装IDEA插件

#### 3.1 打开插件管理
```
IDEA → File → Settings → Plugins → Marketplace
```

#### 3.2 搜索并安装插件
1. **Node.js** - 搜索 "Node.js"，安装官方插件
2. **Vue.js** - 搜索 "Vue.js"，安装官方插件
3. **ESLint** - 搜索 "ESLint"，安装代码检查插件
4. **Prettier** - 搜索 "Prettier"，安装代码格式化插件

#### 3.3 重启IDEA
安装完成后重启IDEA使插件生效

### 第四步：配置IDEA

#### 4.1 配置Node.js
```
Settings → Languages & Frameworks → Node.js and NPM
- Node interpreter: 选择Node.js安装路径 (通常在 C:\Program Files\nodejs\node.exe)
- Package manager: npm
```

#### 4.2 配置Vue.js
```
Settings → Languages & Frameworks → JavaScript → Frameworks → Vue.js
- 勾选 "Enable Vue.js support"
```

### 第五步：创建前端项目

#### 5.1 在项目根目录创建前端项目
```bash
# 在当前目录(D:\桌面\Organization optimization)执行
npm create vue@latest campus-reservation-frontend

# 配置选项推荐：
✔ Add TypeScript? › Yes
✔ Add JSX Support? › No  
✔ Add Vue Router? › Yes
✔ Add Pinia? › Yes
✔ Add Vitest? › Yes
✔ Add ESLint? › Yes
✔ Add Prettier? › Yes
```

#### 5.2 安装项目依赖
```bash
cd campus-reservation-frontend
npm install
```

#### 5.3 安装额外的UI库
```bash
# 安装Element Plus UI组件库
npm install element-plus

# 安装图标库
npm install @element-plus/icons-vue

# 安装HTTP客户端
npm install axios

# 安装时间处理库
npm install dayjs

# 安装QR码处理库
npm install qrcode
```

#### 5.4 启动开发服务器
```bash
npm run dev

# 成功后会显示类似：
# Local:   http://localhost:5173/
# 在浏览器中访问该地址
```

### 第六步：在IDEA中打开前端项目

#### 6.1 打开项目
```
IDEA → File → Open → 选择 campus-reservation-frontend 文件夹
```

#### 6.2 配置运行脚本
```
Run → Edit Configurations → + → npm

Name: Frontend Dev Server
package.json: campus-reservation-frontend/package.json
Scripts: dev
```

## 🔧 故障排除

### 常见问题1：Node.js命令不识别
**解决方案：**
1. 确认安装时勾选了 "Add to PATH"
2. 重启命令行或重启电脑
3. 手动添加环境变量：
   - 系统属性 → 环境变量 → PATH
   - 添加：C:\Program Files\nodejs\

### 常见问题2：npm安装依赖失败
**解决方案：**
```bash
# 清除npm缓存
npm cache clean --force

# 使用淘宝镜像
npm install --registry https://registry.npmmirror.com

# 或者使用cnpm
npm install -g cnpm --registry=https://registry.npmmirror.com
cnpm install
```

### 常见问题3：IDEA识别不了Vue文件
**解决方案：**
1. 确认Vue.js插件已安装
2. 重启IDEA
3. 重新导入项目：File → Invalidate Caches and Restart

### 常见问题4：端口冲突
**解决方案：**
```bash
# 查看端口占用
netstat -ano | findstr :5173

# 杀死进程
taskkill /PID [进程ID] /F

# 或更改端口
npm run dev -- --port 3000
```

## ✅ 验证清单

安装完成后，确认以下项目都正常：

- [ ] `node --version` 显示版本号
- [ ] `npm --version` 显示版本号  
- [ ] IDEA中能识别.vue文件并高亮
- [ ] 能够创建Vue项目
- [ ] 能够启动开发服务器
- [ ] 浏览器能访问 http://localhost:5173

## 🎯 下一步

完成环境安装后，我们可以开始：
1. 创建登录页面
2. 创建空间列表页面
3. 创建预约管理页面
4. 集成QR码功能
5. 对接后端API

---

💡 **提示：** 如果安装过程中遇到问题，可以运行 `verify-nodejs.bat` 脚本来验证安装状态。
