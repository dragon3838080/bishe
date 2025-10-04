<template>
  <div style="min-height: 100vh; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); display: flex; align-items: center; justify-content: center;">
    <!-- 调试信息 -->
    <div style="position: fixed; top: 50px; left: 10px; background: orange; color: white; padding: 10px; z-index: 9999; border-radius: 5px; font-size: 12px;">
      LoginView 组件已加载! 🚀
    </div>
    
    <div style="background: rgba(255, 255, 255, 0.95); border-radius: 24px; padding: 60px; width: 100%; max-width: 600px; box-shadow: 0 24px 50px rgba(0, 0, 0, 0.15); backdrop-filter: blur(20px);">
      <div style="text-align: center; margin-bottom: 40px;">
        <h1 style="font-size: 32px; font-weight: 700; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text; margin: 0 0 16px 0; letter-spacing: 1px;">校园空间动态预约系统</h1>
        <p style="color: #666; font-size: 18px; margin: 0; font-weight: 500;">智能校园空间预约平台</p>
      </div>
      
      <el-form ref="loginFormRef" :model="loginForm" :rules="loginRules">
        <el-form-item prop="username" style="margin-bottom: 24px;">
          <el-input v-model="loginForm.username" placeholder="请输入用户名" size="large" clearable style="height: 56px; font-size: 18px; border-radius: 12px;" />
        </el-form-item>
        
        <el-form-item prop="password" style="margin-bottom: 24px;">
          <el-input v-model="loginForm.password" type="password" placeholder="请输入密码" size="large" show-password clearable @keyup.enter="handleLogin" style="height: 56px; font-size: 18px; border-radius: 12px;" />
        </el-form-item>
        
        <el-form-item prop="captcha" style="margin-bottom: 24px;">
          <CaptchaInput 
            v-model="loginForm.captcha" 
            ref="captchaRef"
            placeholder="请输入验证码" 
            size="large"
            :show-error="captchaError"
            :error-message="captchaErrorMessage"
            @captcha-change="handleCaptchaChange"
            @enter="handleLogin"
          />
        </el-form-item>
        
        <el-form-item style="margin-bottom: 32px;">
          <el-checkbox v-model="loginForm.rememberMe" style="font-size: 16px;">记住密码</el-checkbox>
        </el-form-item>
        
        <el-form-item style="margin-bottom: 28px;">
          <el-button type="primary" size="large" :loading="loading" @click="handleLogin" style="width: 100%; height: 56px; font-size: 20px; font-weight: 600; margin-top: 8px; border-radius: 12px; letter-spacing: 2px;">登录</el-button>
        </el-form-item>
        
        <el-form-item>
          <div style="text-align: center; color: #666; font-size: 18px; margin-top: 24px;">
            还没有账号？ <el-link type="primary" @click="goToRegister" style="font-size: 18px; font-weight: 600;">立即注册</el-link>
          </div>
        </el-form-item>
      </el-form>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import { useAuthStore } from '@/stores/auth'
import CaptchaInput from '@/components/CaptchaInput.vue'

console.log('=== LoginView.vue Script Setup ===', new Date())

const router = useRouter()
const authStore = useAuthStore()

onMounted(() => {
  console.log('LoginView mounted successfully!')
  
  // 从 localStorage 恢复记住的用户名
  try {
    const rememberUser = localStorage.getItem('remembered_username')
    if (rememberUser && rememberUser !== 'undefined') {
      console.log('💾 恢复记住的用户名:', rememberUser)
      loginForm.username = rememberUser
      loginForm.rememberMe = true
    }
  } catch (error) {
    console.error('⚠️ 恢复用户名失败:', error)
  }
})

// 表单引用
const loginFormRef = ref<FormInstance>()
const captchaRef = ref<InstanceType<typeof CaptchaInput>>()

// 加载状态
const loading = ref(false)

// 验证码相关状态
const captchaError = ref(false)
const captchaErrorMessage = ref('')
const currentCaptchaCode = ref('')

// 登录表单数据
const loginForm = reactive({
  username: '', // 清空预设账号
  password: '', // 清空预设密码
  captcha: '', // 验证码
  rememberMe: false
})

// 表单验证规则
const loginRules: FormRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 3, max: 20, message: '用户名长度在 3 到 20 个字符', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, max: 20, message: '密码长度在 6 到 20 个字符', trigger: 'blur' }
  ],
  captcha: [
    { required: true, message: '请输入验证码', trigger: 'blur' },
    { min: 4, max: 4, message: '验证码为4位字符', trigger: 'blur' }
  ]
}

// 验证码变化处理
const handleCaptchaChange = (captcha: string) => {
  currentCaptchaCode.value = captcha
  // 清除之前的错误状态
  captchaError.value = false
  captchaErrorMessage.value = ''
}

// 处理登录
const handleLogin = async () => {
  console.log('🚀 开始处理登录...')
  console.log('📋 表单数据:', { 
    username: loginForm?.username, 
    password: loginForm?.password ? '***' : '(空)',
    captcha: loginForm?.captcha ? '***' : '(空)',
    rememberMe: loginForm?.rememberMe 
  })
  
  if (!loginFormRef.value || !captchaRef.value) {
    console.error('❌ 表单引用不存在')
    return
  }
  
  try {
    // 先验证验证码
    if (!captchaRef.value.validateCaptcha(loginForm.captcha)) {
      captchaError.value = true
      captchaErrorMessage.value = '验证码错误，请重新输入'
      captchaRef.value.refreshCaptcha() // 刷新验证码
      loginForm.captcha = '' // 清空输入
      ElMessage.error('验证码错误')
      return
    }
    
    // 验证表单
    const valid = await loginFormRef.value.validate()
    if (!valid) {
      console.warn('⚠️ 表单验证失败')
      return
    }
    
    loading.value = true
    console.log('⏳ 开始调用登录API...')
    
    // 检查登录参数
    const loginParams = {
      username: loginForm.username,
      password: loginForm.password
    }
    console.log('📤 登录参数:', {
      username: loginParams.username,
      password: loginParams.password ? '***(已填写)' : '(空值)',
      captcha: loginForm.captcha ? '***(已填写)' : '(空值)',
      usernameType: typeof loginParams.username,
      passwordType: typeof loginParams.password
    })
    
    // 调用登录API
    await authStore.login(loginParams)
    
    console.log('✅ 登录成功！')
    ElMessage.success('登录成功！')
    
    // 记住用户名
    if (loginForm.rememberMe) {
      localStorage.setItem('remembered_username', loginForm.username)
    } else {
      localStorage.removeItem('remembered_username')
    }
    
    // 跳转到首页
    router.push('/home')
    
  } catch (error: any) {
    console.error('❌ 登录失败:', error)
    ElMessage.error(error.message || '登录失败，请检查用户名和密码')
    
    // 登录失败时刷新验证码
    captchaRef.value?.refreshCaptcha()
    loginForm.captcha = ''
  } finally {
    loading.value = false
  }
}

// 跳转注册页面
const goToRegister = () => {
  console.log('📝 点击立即注册按钮')
  console.log('🗺️ 当前路由:', router.currentRoute.value.path)
  console.log('🔒 当前认证状态:', {
    isAuthenticated: authStore.isAuthenticated,
    user: authStore.user?.username || 'null',
    token: authStore.token ? authStore.token.substring(0, 20) + '...' : 'null'
  })
  
  try {
    console.log('🚀 开始路由跳转到 /register')
    router.push('/register')
    console.log('✅ 路由跳转命令已执行: /register')
  } catch (error) {
    console.error('❌ 路由跳转失败:', error)
    ElMessage.error('页面跳转失败，请刷新重试')
  }
}
</script>

<style scoped>
.login-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  position: relative;
  overflow: hidden;
}

.login-box {
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(10px);
  border-radius: 20px;
  padding: 40px;
  width: 100%;
  max-width: 420px;
  box-shadow: 0 20px 40px rgba(0, 0, 0, 0.1);
  position: relative;
  z-index: 1;
}

.login-header {
  text-align: center;
  margin-bottom: 30px;
}

.system-logo {
  margin-bottom: 15px;
}

.logo-icon {
  font-size: 48px;
  color: #667eea;
}

.system-title {
  font-size: 24px;
  font-weight: 600;
  color: #333;
  margin: 0 0 8px 0;
}

.system-subtitle {
  color: #666;
  font-size: 14px;
  margin: 0;
}

.login-form {
  margin-top: 20px;
}

.login-options {
  display: flex;
  justify-content: space-between;
  align-items: center;
  width: 100%;
}

.login-button {
  width: 100%;
  height: 45px;
  font-size: 16px;
  font-weight: 500;
}

.register-link {
  text-align: center;
  color: #666;
  font-size: 14px;
}

.system-info {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  margin-top: 20px;
  padding-top: 20px;
  border-top: 1px solid #eee;
}

.info-text {
  color: #999;
  font-size: 12px;
}

/* 背景装饰 */
.background-decoration {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  pointer-events: none;
}

.decoration-circle {
  position: absolute;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.1);
  animation: float 6s ease-in-out infinite;
}

.circle-1 {
  width: 200px;
  height: 200px;
  top: 10%;
  left: 10%;
  animation-delay: 0s;
}

.circle-2 {
  width: 300px;
  height: 300px;
  top: 60%;
  right: 10%;
  animation-delay: 2s;
}

.circle-3 {
  width: 150px;
  height: 150px;
  bottom: 20%;
  left: 20%;
  animation-delay: 4s;
}

@keyframes float {
  0%, 100% {
    transform: translateY(0px) rotate(0deg);
  }
  50% {
    transform: translateY(-20px) rotate(180deg);
  }
}

/* 响应式设计 */
@media (max-width: 768px) {
  .login-container {
    padding: 16px;
  }
  
  .login-box {
    padding: 40px 24px;
    max-width: 85%;
  }
  
  .system-title {
    font-size: 26px;
  }
}

@media (max-width: 480px) {
  .login-box {
    padding: 32px 20px;
    max-width: 92%;
  }
  
  .system-title {
    font-size: 24px;
  }
}
</style>
