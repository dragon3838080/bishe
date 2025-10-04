<template>
  <div class="register-container">
    <!-- 调试信息 -->
    <div style="position: fixed; top: 50px; left: 10px; background: green; color: white; padding: 10px; z-index: 9999; border-radius: 5px; font-size: 12px;">
      RegisterView 组件已加载! 🚀
    </div>
    
    <div class="register-box">
      <div class="register-header">
        <div class="system-logo">
          <el-icon class="logo-icon"><School /></el-icon>
        </div>
        <h1 class="system-title">用户注册</h1>
        <p class="system-subtitle">智能校园空间预约平台</p>
      </div>
      
      <el-form
        ref="registerFormRef"
        :model="registerForm"
        :rules="registerRules"
        class="register-form"
        @submit.prevent="handleRegister"
      >
        <el-form-item prop="username">
          <el-input
            v-model="registerForm.username"
            placeholder="请输入用户名"
            size="large"
            prefix-icon="User"
            clearable
          />
        </el-form-item>
        
        <el-form-item prop="realName">
          <el-input
            v-model="registerForm.realName"
            placeholder="请输入真实姓名"
            size="large"
            prefix-icon="User"
            clearable
          />
        </el-form-item>
        
        <el-form-item prop="email">
          <el-input
            v-model="registerForm.email"
            placeholder="请输入邮箱"
            size="large"
            prefix-icon="Message"
            clearable
          />
        </el-form-item>
        
        <el-form-item prop="phone">
          <el-input
            v-model="registerForm.phone"
            placeholder="请输入手机号"
            size="large"
            prefix-icon="Phone"
            clearable
          />
        </el-form-item>
        
        <el-form-item prop="studentId">
          <el-input
            v-model="registerForm.studentId"
            placeholder="请输入学号"
            size="large"
            prefix-icon="CreditCard"
            clearable
          />
        </el-form-item>
        
        <el-form-item prop="password">
          <el-input
            v-model="registerForm.password"
            type="password"
            placeholder="请输入密码"
            size="large"
            prefix-icon="Lock"
            show-password
            clearable
          />
        </el-form-item>
        
        <el-form-item prop="confirmPassword">
          <el-input
            v-model="registerForm.confirmPassword"
            type="password"
            placeholder="请确认密码"
            size="large"
            prefix-icon="Lock"
            show-password
            clearable
          />
        </el-form-item>
        
        <el-form-item>
          <el-button
            type="primary"
            size="large"
            class="register-button"
            :loading="loading"
            @click="handleRegister"
          >
            注册
          </el-button>
        </el-form-item>
        
        <el-form-item>
          <div class="login-link">
            已有账号？
            <el-link type="primary" @click="goToLogin">立即登录</el-link>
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
import { School } from '@element-plus/icons-vue'
import type { FormInstance, FormRules } from 'element-plus'
import { useAuthStore } from '@/stores/auth'
import type { UserRegisterRequest } from '@/types/auth'

console.log('=== RegisterView.vue Script Setup ===', new Date())

const router = useRouter()
const authStore = useAuthStore()

onMounted(() => {
  console.log('RegisterView mounted successfully!')
})

// 表单引用
const registerFormRef = ref<FormInstance>()

// 加载状态
const loading = ref(false)

// 注册表单数据
const registerForm = reactive({
  username: '',
  realName: '',
  email: '',
  phone: '',
  studentId: '',
  password: '',
  confirmPassword: ''
})

// 确认密码验证器
const validateConfirmPassword = (rule: any, value: any, callback: any) => {
  if (value === '') {
    callback(new Error('请再次输入密码'))
  } else if (value !== registerForm.password) {
    callback(new Error('两次输入密码不一致'))
  } else {
    callback()
  }
}

// 表单验证规则
const registerRules: FormRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' },
    { min: 3, max: 50, message: '用户名长度在 3 到 50 个字符', trigger: 'blur' },
    { pattern: /^[a-zA-Z0-9_]+$/, message: '用户名只能包含字母、数字和下划线', trigger: 'blur' }
  ],
  realName: [
    { required: true, message: '请输入真实姓名', trigger: 'blur' },
    { min: 2, max: 50, message: '真实姓名长度在 2 到 50 个字符', trigger: 'blur' }
  ],
  email: [
    { required: true, message: '请输入邮箱', trigger: 'blur' },
    { type: 'email', message: '请输入正确的邮箱格式', trigger: 'blur' },
    { max: 100, message: '邮箱长度不能超过100个字符', trigger: 'blur' }
  ],
  phone: [
    { required: true, message: '请输入手机号', trigger: 'blur' },
    { pattern: /^[1][3-9][0-9]{9}$/, message: '手机号格式不正确', trigger: 'blur' }
  ],
  studentId: [
    { required: true, message: '请输入学号', trigger: 'blur' },
    { min: 5, max: 30, message: '学号长度在 5 到 30 个字符', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, max: 20, message: '密码长度在 6 到 20 个字符', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, validator: validateConfirmPassword, trigger: 'blur' }
  ]
}

// 处理泣册
const handleRegister = async () => {
  console.log('🚀 开始处理注册...')
  console.log('📋 表单数据:', {
    username: registerForm?.username,
    realName: registerForm?.realName,
    email: registerForm?.email,
    phone: registerForm?.phone,
    studentId: registerForm?.studentId,
    password: registerForm?.password ? '***' : '(空)',
    confirmPassword: registerForm?.confirmPassword ? '***' : '(空)'
  })
  
  if (!registerFormRef.value) {
    console.error('❌ 表单引用不存在')
    return
  }
  
  try {
    const valid = await registerFormRef.value.validate()
    if (!valid) {
      console.warn('⚠️ 表单验证失败')
      return
    }
    
    loading.value = true
    console.log('⏳ 开始调用注册 API...')
    
    // 检查密码一致性
    if (registerForm.password !== registerForm.confirmPassword) {
      throw new Error('两次输入的密码不一致')
    }
    
    // 构造注册请求数据
    const registerData: UserRegisterRequest = {
      username: registerForm.username,
      password: registerForm.password,
      confirmPassword: registerForm.confirmPassword,
      realName: registerForm.realName,
      email: registerForm.email,
      phone: registerForm.phone,
      studentId: registerForm.studentId
    }
    
    console.log('📤 注册参数:', {
      username: registerData.username,
      realName: registerData.realName,
      email: registerData.email,
      phone: registerData.phone,
      studentId: registerData.studentId,
      password: registerData.password ? '***('+registerData.password.length+' chars)' : '(空值)',
      confirmPassword: registerData.confirmPassword ? '***(confirmed)' : '(空值)'
    })
    
    // 调用注册 API
    await authStore.register(registerData)
    
    console.log('✅ 注册成功！')
    ElMessage.success('注册成功！请登录')
    
    // 跳转到登录页
    router.push('/login')
    
  } catch (error: any) {
    console.error('❌ 注册失败:', error)
    ElMessage.error(error.message || '注册失败，请稍后重试')
  } finally {
    loading.value = false
  }
}

// 跳转登录页面
const goToLogin = () => {
  console.log('点击立即登录按钮')
  console.log('当前路由:', router.currentRoute.value.path)
  try {
    router.push('/login')
    console.log('路由跳转命令已执行: /login')
  } catch (error) {
    console.error('路由跳转失败:', error)
    ElMessage.error('页面跳转失败，请刷新重试')
  }
}
</script>

<style scoped>
.register-container {
  min-height: 100vh;
  display: flex;
  align-items: center;
  justify-content: center;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  position: relative;
  overflow: hidden;
}

.register-box {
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

.register-header {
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

.register-form {
  margin-top: 20px;
}

.register-button {
  width: 100%;
  height: 45px;
  font-size: 16px;
  font-weight: 500;
}

.login-link {
  text-align: center;
  color: #666;
  font-size: 14px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .register-container {
    padding: 20px;
  }
  
  .register-box {
    padding: 30px 20px;
  }
  
  .system-title {
    font-size: 20px;
  }
}
</style>