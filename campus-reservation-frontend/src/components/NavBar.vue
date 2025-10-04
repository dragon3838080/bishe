<!-- 顶部导航栏组件 -->
<template>
  <el-header class="navbar">
    <div class="nav-container">
      <!-- 左侧Logo和标题 -->
      <div class="nav-left">
        <el-icon class="logo"><School /></el-icon>
        <span class="title">校园空间预约系统</span>
      </div>
      
      <!-- 中间导航菜单 -->
      <div class="nav-center">
        <el-menu
          :default-active="activeMenu"
          mode="horizontal"
          background-color="transparent"
          text-color="#fff"
          active-text-color="#ffd04b"
          class="nav-menu"
          @select="handleMenuSelect"
        >
          <el-menu-item index="/home">
            <el-icon><House /></el-icon>
            <span>首页</span>
          </el-menu-item>
          <el-menu-item index="/spaces">
            <el-icon><OfficeBuilding /></el-icon>
            <span>空间列表</span>
          </el-menu-item>
          <el-menu-item index="/reservations">
            <el-icon><Calendar /></el-icon>
            <span>我的预约</span>
          </el-menu-item>
          <el-menu-item index="/create-reservation">
            <el-icon><Plus /></el-icon>
            <span>创建预约</span>
          </el-menu-item>
          <!-- 签到功能 -->
          <el-menu-item index="/check-in">
            <el-icon><CircleCheck /></el-icon>
            <span>签到</span>
          </el-menu-item>
        </el-menu>
      </div>
      
      <!-- 右侧用户信息 -->
      <div class="nav-right">
        <el-dropdown @command="handleUserCommand">
          <span class="user-dropdown">
            <el-avatar 
              :size="32" 
              :src="authStore.user?.avatarUrl" 
              @error="() => true"
            >
              <el-icon><UserFilled /></el-icon>
            </el-avatar>
            <span class="username">{{ authStore.user?.realName || authStore.user?.username }}</span>
            <el-icon class="dropdown-icon"><ArrowDown /></el-icon>
          </span>
          <template #dropdown>
            <el-dropdown-menu>
              <el-dropdown-item command="profile">
                <el-icon><User /></el-icon>
                个人中心
              </el-dropdown-item>
              <el-dropdown-item v-if="authStore.user?.role === 'ADMIN'" command="admin">
                <el-icon><Tools /></el-icon>
                管理员页面
              </el-dropdown-item>
              <el-dropdown-item v-if="authStore.user?.role === 'ADMIN'" command="admin-qr">
                <el-icon><CircleCheck /></el-icon>
                签到码管理
              </el-dropdown-item>
              <el-dropdown-item divided command="logout">
                <el-icon><SwitchButton /></el-icon>
                退出登录
              </el-dropdown-item>
            </el-dropdown-menu>
          </template>
        </el-dropdown>
      </div>
    </div>
  </el-header>
</template>

<script setup lang="ts">
import { computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  School,
  House,
  OfficeBuilding,
  Calendar,
  CircleCheck,
  UserFilled,
  User,
  Tools,
  SwitchButton,
  ArrowDown,
  Plus
} from '@element-plus/icons-vue'

const router = useRouter()
const route = useRoute()
const authStore = useAuthStore()

// 当前激活的菜单项
const activeMenu = computed(() => route.path)

// 菜单选择处理
const handleMenuSelect = (index: string) => {
  if (index !== route.path) {
    router.push(index)
  }
}

// 用户下拉菜单处理
const handleUserCommand = async (command: string) => {
  switch (command) {
    case 'profile':
      router.push('/profile')
      break
    case 'admin':
      router.push('/admin')
      break
    case 'admin-qr':
      router.push('/admin/qr-codes')
      break
    case 'logout':
      try {
        await ElMessageBox.confirm(
          '确定要退出登录吗？',
          '退出确认',
          {
            confirmButtonText: '确定退出',
            cancelButtonText: '取消',
            type: 'warning'
          }
        )
        
        await authStore.logout()
        ElMessage.success('已退出登录')
        router.push('/login')
      } catch (error) {
        if (error !== 'cancel') {
          console.error('退出登录失败:', error)
        }
      }
      break
  }
}
</script>

<style scoped>
.navbar {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-bottom: none;
  box-shadow: 0 4px 20px rgba(102, 126, 234, 0.3);
  height: 60px;
  padding: 0;
  position: relative;
  backdrop-filter: blur(10px);
}

.navbar::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(255,255,255,0.1) 0%, rgba(255,255,255,0.05) 100%);
  pointer-events: none;
}

.nav-container {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 100%;
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 20px;
}

.nav-left {
  display: flex;
  align-items: center;
  gap: 12px;
  color: white;
}

.logo {
  font-size: 28px;
  filter: drop-shadow(0 2px 4px rgba(0, 0, 0, 0.1));
  transition: transform 0.3s ease;
}

.logo:hover {
  transform: scale(1.1) rotate(5deg);
}

.title {
  font-size: 18px;
  font-weight: 700;
  white-space: nowrap;
  text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
  letter-spacing: 0.5px;
}

.nav-center {
  flex: 1;
  display: flex;
  justify-content: center;
}

.nav-menu {
  border-bottom: none;
  position: relative;
  z-index: 1;
}

.nav-menu .el-menu-item {
  border-radius: 8px !important;
  margin: 0 4px !important;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1) !important;
  position: relative;
  overflow: hidden;
}

.nav-menu .el-menu-item::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(255, 255, 255, 0.1);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.nav-menu .el-menu-item:hover::before {
  opacity: 1;
}

.nav-menu .el-menu-item:hover {
  transform: translateY(-1px);
}

.nav-menu .el-menu-item.is-active {
  background: rgba(255, 255, 255, 0.15) !important;
  backdrop-filter: blur(10px);
}

.nav-right {
  display: flex;
  align-items: center;
}

.user-dropdown {
  display: flex;
  align-items: center;
  gap: 8px;
  color: white;
  cursor: pointer;
  padding: 8px 16px;
  border-radius: 12px;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  position: relative;
  overflow: hidden;
  backdrop-filter: blur(10px);
}

.user-dropdown::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(255, 255, 255, 0.15);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.user-dropdown:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
}

.user-dropdown:hover::before {
  opacity: 1;
}

.username {
  font-size: 14px;
  max-width: 100px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.dropdown-icon {
  font-size: 12px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .nav-container {
    padding: 0 16px;
  }
  
  .title {
    display: none;
  }
  
  .nav-center {
    flex: auto;
  }
  
  .username {
    display: none;
  }
}

@media (max-width: 480px) {
  .nav-left .logo {
    font-size: 24px;
  }
  
  .nav-menu .el-menu-item span {
    display: none;
  }
}
</style>