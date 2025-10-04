<script setup lang="ts">
import { RouterView } from 'vue-router'
import { onMounted, computed } from 'vue'
import { useAuthStore } from '@/stores/auth'
import { useRoute } from 'vue-router'
import NavBar from '@/components/NavBar.vue'

const authStore = useAuthStore()
const route = useRoute()

// 判断是否需要显示导航栏
const showNavBar = computed(() => {
  const publicPages = ['/login', '/register', '/debug', '/test']
  // 只有在认证初始化完成后才显示NavBar
  const shouldShow = authStore.initialized && !publicPages.includes(route.path) && authStore.isAuthenticated
  console.log('🔍 NavBar显示检查:', {
    currentPath: route.path,
    isPublicPage: publicPages.includes(route.path),
    initialized: authStore.initialized,
    isAuthenticated: authStore.isAuthenticated,
    shouldShow
  })
  return shouldShow
})

// 应用初始化时恢复认证状态
onMounted(async () => {
  console.log('🚀 Vue应用已挂载，初始化认证状态...')
  try {
    await authStore.initialize()
    console.log('✅ 认证状态初始化完成')
  } catch (error) {
    console.error('❌ 认证状态初始化失败:', error)
  }
})
</script>

<template>
  <div id="app">
    <!-- 粒子背景效果 -->
    <div class="particle-bg"></div>
    
    <!-- 导航栏（仅在需要时显示） -->
    <NavBar v-if="showNavBar" />
    
    <!-- 主内容区域 -->
    <div class="main-content" :class="{ 'with-navbar': showNavBar }">
      <RouterView />
    </div>
  </div>
</template>

<style>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

body {
  font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
  line-height: 1.6;
  color: #333;
}

#app {
  width: 100%;
  min-height: 100vh;
  background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
  position: relative;
  overflow-x: hidden;
}

.main-content {
  min-height: 100vh;
  transition: padding-top 0.3s ease;
}

.main-content.with-navbar {
  padding-top: 60px;
}

/* Element Plus 样式覆盖 */
.el-header {
  padding: 0 !important;
}
</style>
