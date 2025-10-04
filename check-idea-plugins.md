# 🔧 IDEA插件检查清单

## 如何检查IDEA插件安装情况

### 1. 打开插件管理界面
```
File → Settings → Plugins
```

### 2. 必需插件检查清单

#### ✅ 前端开发必需插件
- [ ] **Node.js** - Node.js集成支持
- [ ] **Vue.js** - Vue框架支持和语法高亮
- [ ] **JavaScript and TypeScript** - JS/TS语言支持（通常已内置）
- [ ] **HTML Tools** - HTML语言增强
- [ ] **CSS Support** - CSS语言支持（通常已内置）

#### 📋 代码质量插件
- [ ] **ESLint** - JavaScript代码规范检查
- [ ] **Prettier** - 代码格式化工具
- [ ] **SonarLint** - 代码质量检查

#### 🎨 开发体验插件
- [ ] **GitToolBox** - Git工具增强
- [ ] **Rainbow Brackets** - 彩色括号匹配
- [ ] **Translation** - 翻译插件
- [ ] **CodeGlance** - 代码缩略图

### 3. 插件安装方法

#### 在线安装（推荐）
1. 在插件界面点击 "Marketplace" 标签
2. 搜索插件名称
3. 点击 "Install" 按钮
4. 重启IDEA

#### 离线安装
1. 下载插件文件(.zip或.jar)
2. 在插件界面点击齿轮图标 → "Install Plugin from Disk"
3. 选择下载的插件文件
4. 重启IDEA

### 4. 插件配置检查

#### Node.js配置
```
Settings → Languages & Frameworks → Node.js and NPM
检查项：
✅ Node interpreter: 指向正确的Node.js安装路径
✅ Package manager: npm (或yarn)
✅ Coding assistance for Node.js: 已启用
```

#### Vue.js配置
```
Settings → Languages & Frameworks → JavaScript → Frameworks → Vue.js
检查项：
✅ Vue.js support: 已启用
✅ Template language: HTML (default)
```

#### ESLint配置
```
Settings → Languages & Frameworks → JavaScript → Code Quality Tools → ESLint
检查项：
✅ Automatic ESLint configuration: 已启用
✅ Run eslint --fix on save: 已启用（可选）
```

#### Prettier配置
```
Settings → Languages & Frameworks → JavaScript → Prettier
检查项：
✅ Prettier package: 选择项目中的prettier
✅ Run on save: 已启用（可选）
✅ Run on 'Reformat Code' action: 已启用
```

### 5. 快速验证方法

创建一个简单的Vue文件测试：
```vue
<template>
  <div class="hello">
    <h1>{{ msg }}</h1>
  </div>
</template>

<script>
export default {
  name: 'HelloWorld',
  data() {
    return {
      msg: 'Hello IDEA!'
    }
  }
}
</script>

<style scoped>
.hello {
  color: #42b983;
}
</style>
```

检查是否有：
- ✅ 语法高亮
- ✅ 代码自动完成
- ✅ 错误提示
- ✅ 代码格式化

### 6. 性能优化设置

#### 内存设置
```
Help → Edit Custom VM Options
添加：
-Xms2048m
-Xmx4096m
-XX:ReservedCodeCacheSize=1024m
```

#### 排除目录
```
Settings → Directories
将以下目录标记为 Excluded：
- node_modules
- dist
- .git
- target (后端编译目录)
```

### 7. 故障排除

#### 常见问题：
1. **插件安装失败**
   - 检查网络连接
   - 尝试重启IDEA
   - 清除插件缓存

2. **Vue语法不高亮**
   - 确认Vue.js插件已安装并启用
   - 检查文件扩展名是否为.vue

3. **ESLint不工作**
   - 确认项目中有.eslintrc配置文件
   - 检查ESLint插件配置
   - 重启IDEA

4. **自动完成不工作**
   - 确认Node.js插件配置正确
   - 检查项目依赖是否安装
   - 重建项目索引：File → Invalidate Caches and Restart
