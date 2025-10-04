import { defineStore } from 'pinia'
import { ref, computed } from 'vue'
import axios from 'axios'
import type { UserLoginRequest, UserLoginResponse, User, UserRegisterRequest } from '@/types/auth'

// 配置axios基础URL - 使用相对路径，通过vite代理转发
const API_BASE_URL = '/api'

export const useAuthStore = defineStore('auth', () => {
  // 状态
  const user = ref<User | null>(null)
  const token = ref<string | null>(null)  // 不要在初始化时立即读取localStorage
  const loading = ref(false)
  const initialized = ref(false)  // 添加初始化状态标志

  // 计算属性
  const isAuthenticated = computed(() => initialized.value && !!token.value && !!user.value)
  const userRole = computed(() => user.value?.role || null)
  const isAdmin = computed(() => userRole.value === 'ADMIN')
  const isTeacher = computed(() => userRole.value === 'TEACHER')
  const isStudent = computed(() => userRole.value === 'STUDENT')

  // 设置认证头
  const setAuthHeader = (authToken: string) => {
    axios.defaults.headers.common['Authorization'] = `Bearer ${authToken}`
  }

  // 清除认证头
  const clearAuthHeader = () => {
    delete axios.defaults.headers.common['Authorization']
  }

  // 登录
  const login = async (credentials: UserLoginRequest): Promise<void> => {
    try {
      loading.value = true
      
      console.log('🔄 登录请求开始:', credentials.username)
      console.log('🔗 API URL:', `${API_BASE_URL}/auth/login`)
      
      const response = await axios.post<{
        success: boolean
        data: UserLoginResponse
        message: string
      }>(`${API_BASE_URL}/auth/login`, credentials)

      console.log('📥 登录响应:', response.data)

      if (response.data.success) {
        const responseData = response.data.data
        console.log('📋 响应数据结构:', responseData)
        
        if (!responseData) {
          throw new Error('服务器返回数据为空')
        }
        
        // 后端返回的是UserLoginResponse平级结构，直接解构
        const { token: authToken, userId, username, realName, email, role, creditScore } = responseData
        
        if (!authToken || !userId) {
          console.error('❌ 响应数据缺少必要字段:', { authToken: !!authToken, userId: !!userId })
          throw new Error('登录响应数据格式错误')
        }
        
        // 构造用户对象
        const userData: User = {
          id: userId,
          username,
          realName,
          email,
          role,
          creditScore: creditScore || 100,
          loginCount: 0,
          isEmailVerified: false,
          isPhoneVerified: false,
          status: 1,
          createdTime: new Date().toISOString(),
          updatedTime: new Date().toISOString()
        }
        
        // 保存用户信息和token
        user.value = userData
        token.value = authToken
        
        // 设置认证头
        setAuthHeader(authToken)
        
        // 保存到localStorage
        localStorage.setItem('access_token', authToken)
        localStorage.setItem('user_info', JSON.stringify(userData))
        
        // 记住用户名（如果选择了记住密码）
        if (credentials.rememberMe) {
          localStorage.setItem('remembered_username', credentials.username)
        } else {
          localStorage.removeItem('remembered_username')
        }
        
        console.log('✅ 登录成功!', { 
          user: userData.username || userData.realName || 'Unknown', 
          role: userData.role || 'Unknown',
          token: authToken.substring(0, 20) + '...'
        })
      } else {
        throw new Error(response.data.message || '登录失败')
      }
    } catch (error: any) {
      console.error('❌ 登录失败:', error)
      if (error.response) {
        console.error('响应错误:', error.response.status, error.response.data)
        if (error.response.data?.message) {
          throw new Error(error.response.data.message)
        }
      }
      if (error.message) {
        throw new Error(error.message)
      } else {
        throw new Error('网络错误，请稍后重试')
      }
    } finally {
      loading.value = false
    }
  }

  // 注册
  const register = async (userInfo: UserRegisterRequest): Promise<void> => {
    try {
      loading.value = true
      
      console.log('🔄 注册请求开始:', {
        username: userInfo.username,
        realName: userInfo.realName,
        email: userInfo.email,
        phone: userInfo.phone,
        studentId: userInfo.studentId
      })
      console.log('🔗 API URL:', `${API_BASE_URL}/auth/register`)
      
      const response = await axios.post<{
        success: boolean
        data: User
        message: string
      }>(`${API_BASE_URL}/auth/register`, userInfo)

      console.log('📥 注册响应:', response.data)

      if (response.data.success) {
        console.log('✅ 注册成功!', { user: response.data.data?.username || 'Unknown' })
      } else {
        throw new Error(response.data.message || '注册失败')
      }
    } catch (error: any) {
      console.error('❌ 注册失败:', error)
      if (error.response) {
        console.error('响应错误:', error.response.status, error.response.data)
        if (error.response.data?.message) {
          throw new Error(error.response.data.message)
        }
      }
      if (error.message) {
        throw new Error(error.message)
      } else {
        throw new Error('网络错误，请稍后重试')
      }
    } finally {
      loading.value = false
    }
  }

  // 登出
  const logout = (): void => {
    user.value = null
    token.value = null
    
    // 清除localStorage
    localStorage.removeItem('access_token')
    localStorage.removeItem('user_info')
    
    // 清除认证头
    clearAuthHeader()
  }

  // 获取用户信息
  const fetchUserInfo = async (): Promise<void> => {
    if (!token.value) return
    
    try {
      const response = await axios.get<{
        success: boolean
        data: User
      }>(`${API_BASE_URL}/users/info`)
      
      if (response.data.success) {
        user.value = response.data.data
        localStorage.setItem('user_info', JSON.stringify(response.data.data))
      }
    } catch (error) {
      console.error('获取用户信息失败:', error)
      logout()
    }
  }

  // 初始化（从localStorage恢复状态）
  const initialize = async (): Promise<void> => {
    try {
      const savedToken = localStorage.getItem('access_token')
      const savedUser = localStorage.getItem('user_info')
      
      console.log('🔄 Auth store 初始化:', { savedToken: !!savedToken, savedUser })
      
      if (savedToken && savedUser && savedUser !== 'undefined') {
        try {
          const parsedUser = JSON.parse(savedUser)
          token.value = savedToken
          user.value = parsedUser
          setAuthHeader(savedToken)
          
          console.log('✅ Auth store 状态恢复成功', { user: parsedUser.username })
          
          // 验证token有效性
          try {
            await fetchUserInfo()
          } catch (error) {
            console.warn('⚠️ Token验证失败，清除认证状态')
            logout()
          }
        } catch (parseError) {
          console.error('❌ 解析用户信息失败:', parseError)
          // 清除损坏的数据
          localStorage.removeItem('user_info')
          localStorage.removeItem('access_token')
        }
      } else {
        console.log('💡 无有效的认证信息，保持游客状态')
      }
    } catch (error) {
      console.error('❌ Auth store 初始化失败:', error)
      // 清除所有认证相关数据
      logout()
    } finally {
      // 无论成功还是失败，都标记为已初始化
      initialized.value = true
      console.log('✅ Auth store 初始化完成')
    }
  }

  // 更新用户信息
  const updateUserInfo = (newUserInfo: Partial<User>): void => {
    if (user.value) {
      user.value = { ...user.value, ...newUserInfo }
      localStorage.setItem('user_info', JSON.stringify(user.value))
    }
  }

  return {
    // 状态
    user,
    token,
    loading,
    initialized,

    // 计算属性
    isAuthenticated,
    userRole,
    isAdmin,
    isTeacher,
    isStudent,

    // 方法
    login,
    register,
    logout,
    fetchUserInfo,
    initialize,
    updateUserInfo
  }
})
