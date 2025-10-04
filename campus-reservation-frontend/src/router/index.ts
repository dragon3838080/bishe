import { createRouter, createWebHistory } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { ElMessage } from 'element-plus'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/login',
      name: 'login',
      component: () => import('../views/LoginView.vue'),
      meta: { requiresGuest: true }
    },
    {
      path: '/register',
      name: 'register',
      component: () => import('../views/RegisterView.vue'),
      meta: { requiresGuest: true }
    },
    {
      path: '/',
      name: 'root',
      redirect: () => {
        // 这里会在路由守卫中处理具体的重定向逻辑
        return '/home'
      }
    },
    {
      path: '/home',
      name: 'home',
      component: () => import('../views/HomeView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/spaces',
      name: 'spaces',
      component: () => import('../views/SpaceListView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/reservations',
      name: 'reservations',
      component: () => import('../views/ReservationListView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/create-reservation',
      name: 'create-reservation',
      component: () => import('../views/CreateReservationView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/reservation',
      redirect: '/reservations'
    },
    {
      path: '/check-in',
      name: 'check-in',
      component: () => import('../views/CheckInView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/profile',
      name: 'profile',
      component: () => import('../views/ProfileView.vue'),
      meta: { requiresAuth: true }
    },
    {
      path: '/admin',
      name: 'admin',
      component: () => import('../views/AdminView.vue'),
      meta: { requiresAuth: true, requiresAdmin: true }
    },
    {
      path: '/admin/qr-codes',
      name: 'admin-qr-codes',
      component: () => import('../views/AdminQRCodeView.vue'),
      meta: { requiresAuth: true, requiresAdmin: true }
    },
    {
      path: '/notifications',
      name: 'notifications',
      component: () => import('../views/NotificationView.vue'),
      meta: { requiresAuth: true }
    },
    {
      // 404页面
      path: '/:pathMatch(.*)*',
      name: 'notFound',
      component: () => import('../views/NotFoundView.vue')
    }
  ],
})

// 路由守卫
router.beforeEach(async (to, from, next) => {
  console.log('🔀 路由守卫:', from.path, '->', to.path)
  const authStore = useAuthStore()
  
  // 初始化认证状态（仅在首次访问时）
  if (!authStore.isAuthenticated && localStorage.getItem('access_token')) {
    console.log('🔄 初始化认证状态...')
    try {
      await authStore.initialize()
    } catch (error) {
      console.error('❌ 认证状态初始化失败:', error)
      // 初始化失败时清理损坏的数据
      localStorage.removeItem('access_token')
      localStorage.removeItem('user_info')
    }
  }
  

  
  // 处理根路径的智能重定向
  if (to.path === '/' || to.name === 'root') {
    if (authStore.isAuthenticated) {
      console.log('✅ 已登录用户访问根路径，重定向到首页')
      next('/home')
    } else {
      console.log('❌ 未登录用户访问根路径，重定向到登录页')
      next('/login')
    }
    return
  }
  
  // 检查是否需要认证
  if (to.meta.requiresAuth) {
    if (!authStore.isAuthenticated) {
      console.log('⚠️ 访问受保护页面但未登录，重定向到登录页')
      ElMessage.warning('请先登录')
      next('/login')
      return
    }
    
    // 检查是否需要管理员权限
    if (to.meta.requiresAdmin && !authStore.isAdmin) {
      console.log('⚠️ 访问管理员页面但权限不足')
      ElMessage.error('权限不足')
      next('/home')
      return
    }
  }
  
  // 检查是否需要游客状态（已登录用户不能访问登录/注册页）
  // 但在登录和注册页面之间切换是完全允许的
  if (to.meta.requiresGuest) {
    if (authStore.isAuthenticated) {
      // 如果目标是登录或注册页面，直接允许通过（用于退出登录等情况）
      if (to.path === '/login' || to.path === '/register') {
        console.log('🔄 已登录用户访问登录/注册页面，允许通过')
      } else {
        console.log('⚠️ 已登录用户尝试访问其他游客页面，重定向到首页')
        next('/home')
        return
      }
    } else {
      console.log('🚶 游客用户访问登录/注册页面，允许通过')
    }
  }
  
  console.log('✅ 路由守卫通过')
  next()
})

export default router
