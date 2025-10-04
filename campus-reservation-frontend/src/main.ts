import './assets/main.css'

import { createApp } from 'vue'
import { createPinia } from 'pinia'
import ElementPlus from 'element-plus'
import 'element-plus/dist/index.css'
import * as ElementPlusIconsVue from '@element-plus/icons-vue'
import zhCn from 'element-plus/es/locale/lang/zh-cn'

import App from './App.vue'
import router from './router'

console.log('=== main.ts 开始执行 ===', new Date())

// 清理可能损坏的localStorage数据
try {
  const userInfo = localStorage.getItem('user_info')
  if (userInfo === 'undefined' || userInfo === 'null') {
    console.warn('⚠️ 检测到损坏的localStorage数据，清理中...')
    localStorage.removeItem('user_info')
    localStorage.removeItem('access_token')
  } else if (userInfo) {
    // 尝试解析数据以验证有效性
    JSON.parse(userInfo)
    console.log('✅ localStorage数据格式正常')
  }
} catch (error) {
  console.warn('⚠️ localStorage数据格式错误，清理中...', error)
  localStorage.removeItem('user_info')
  localStorage.removeItem('access_token')
}

const app = createApp(App)
console.log('Vue应用实例创建完成')

// 注册Element Plus图标
for (const [key, component] of Object.entries(ElementPlusIconsVue)) {
  app.component(key, component)
}
console.log('Element Plus图标注册完成')

app.use(createPinia())
console.log('Pinia状态管理注册完成')

app.use(router)
console.log('路由注册完成')

app.use(ElementPlus, {
  locale: zhCn,
})
console.log('Element Plus注册完成（中文语言包）')

console.log('准备挂载应用到 #app 元素...')
app.mount('#app')
console.log('=== Vue应用挂载完成 ===', new Date())
