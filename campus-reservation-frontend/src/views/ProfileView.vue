<template>
  <div class="profile-container">
    <!-- 个人资料卡片 -->
    <el-card class="profile-card">
      <div class="profile-header">
        <div class="avatar-section">
          <AvatarUpload 
            v-model="userAvatar" 
            :size="80" 
            @change="handleAvatarChange"
          />
        </div>
        
        <div class="user-info">
          <h2 class="username">{{ userInfo.realName || userInfo.username }}</h2>
          <div class="user-meta">
            <el-tag :type="getRoleColor(userInfo.role || 'USER')" size="large">
              <el-icon><Star /></el-icon>
              {{ getRoleText(userInfo.role || 'USER') }}
            </el-tag>
            <el-tag type="info" size="large">
              <el-icon><CreditCard /></el-icon>
              学号：{{ userInfo.studentId }}
            </el-tag>
          </div>
          
          <!-- 信誉分显示 -->
          <div class="credit-score">
            <div class="score-label">信誉分</div>
            <div class="score-value" :class="getCreditScoreClass(userInfo.creditScore)">
              {{ userInfo.creditScore }}
            </div>
            <div class="score-level">{{ getCreditLevel(userInfo.creditScore) }}</div>
          </div>
        </div>
        
        <div class="actions">
          <el-button type="primary" @click="editProfile">
            <el-icon><Edit /></el-icon>
            编辑资料
          </el-button>
        </div>
      </div>
    </el-card>

    <!-- 统计卡片 -->
    <div class="stats-grid">
      <el-card class="stat-card">
        <div class="stat-content">
          <div class="stat-icon total-icon">
            <el-icon><DataLine /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-number">{{ stats.totalReservations }}</div>
            <div class="stat-label">总预约次数</div>
          </div>
        </div>
      </el-card>
      
      <el-card class="stat-card">
        <div class="stat-content">
          <div class="stat-icon success-icon">
            <el-icon><CircleCheck /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-number">{{ stats.completedReservations }}</div>
            <div class="stat-label">已完成预约</div>
          </div>
        </div>
      </el-card>
      
      <el-card class="stat-card">
        <div class="stat-content">
          <div class="stat-icon rate-icon">
            <el-icon><TrendCharts /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-number">{{ stats.successRate }}%</div>
            <div class="stat-label">预约成功率</div>
          </div>
        </div>
      </el-card>
      
      <el-card class="stat-card">
        <div class="stat-content">
          <div class="stat-icon week-icon">
            <el-icon><Calendar /></el-icon>
          </div>
          <div class="stat-info">
            <div class="stat-number">{{ stats.thisWeekReservations }}</div>
            <div class="stat-label">本周预约</div>
          </div>
        </div>
      </el-card>
    </div>

    <!-- 标签页内容 -->
    <el-card class="content-card">
      <el-tabs v-model="activeTab" class="profile-tabs">
        <!-- 我的预约列表 -->
        <el-tab-pane label="我的预约" name="reservations">
          <div class="reservation-section">
            <div class="section-header">
              <h3>预约记录</h3>
              <el-button type="primary" @click="goToReservations">查看全部</el-button>
            </div>
            
            <div v-loading="reservationsLoading">
              <div v-if="recentReservations.length === 0" class="empty-state">
                <el-empty description="暂无预约记录">
                  <el-button type="primary" @click="goToSpaces">立即预约</el-button>
                </el-empty>
              </div>
              
              <div v-else class="reservation-list">
                <div 
                  v-for="reservation in recentReservations"
                  :key="reservation.id"
                  class="reservation-item"
                >
                  <div class="reservation-info">
                    <div class="space-name">{{ reservation.space?.name }}</div>
                    <div class="reservation-time">
                      {{ formatDateTime(reservation.startTime) }} - {{ formatTime(reservation.endTime) }}
                    </div>
                    <div class="reservation-purpose">{{ reservation.purpose }}</div>
                  </div>
                  
                  <div class="reservation-status">
                    <el-tag :type="getReservationStatusColor(reservation.status)">
                      {{ getReservationStatusText(reservation.status) }}
                    </el-tag>
                  </div>
                </div>
              </div>
            </div>
          </div>
        </el-tab-pane>

        <!-- 个人信息管理 -->
        <el-tab-pane label="个人信息" name="info">
          <div class="info-section">
            <el-form 
              ref="profileFormRef"
              :model="profileForm"
              :rules="profileRules"
              label-width="100px"
              class="profile-form"
            >
              <el-form-item label="真实姓名" prop="realName">
                <el-input v-model="profileForm.realName" placeholder="请输入真实姓名" />
              </el-form-item>
              
              <el-form-item label="邮箱地址" prop="email">
                <el-input v-model="profileForm.email" placeholder="请输入邮箱地址" />
              </el-form-item>
              
              <el-form-item label="手机号码" prop="phone">
                <el-input v-model="profileForm.phone" placeholder="请输入手机号码" />
              </el-form-item>
              
              <el-form-item label="学号" prop="studentId">
                <el-input v-model="profileForm.studentId" placeholder="请输入学号" disabled />
              </el-form-item>
              
              <el-form-item>
                <el-button type="primary" @click="updateProfile" :loading="updating">
                  保存修改
                </el-button>
                <el-button @click="resetForm">重置</el-button>
              </el-form-item>
            </el-form>
          </div>
        </el-tab-pane>

        <!-- 密码修改 -->
        <el-tab-pane label="安全设置" name="security">
          <div class="security-section">
            <h3>修改密码</h3>
            <el-form 
              ref="passwordFormRef"
              :model="passwordForm"
              :rules="passwordRules"
              label-width="100px"
              class="password-form"
            >
              <el-form-item label="当前密码" prop="currentPassword">
                <el-input 
                  v-model="passwordForm.currentPassword" 
                  type="password" 
                  placeholder="请输入当前密码"
                  show-password
                />
              </el-form-item>
              
              <el-form-item label="新密码" prop="newPassword">
                <el-input 
                  v-model="passwordForm.newPassword" 
                  type="password" 
                  placeholder="请输入新密码"
                  show-password
                />
              </el-form-item>
              
              <el-form-item label="确认密码" prop="confirmPassword">
                <el-input 
                  v-model="passwordForm.confirmPassword" 
                  type="password" 
                  placeholder="请再次输入新密码"
                  show-password
                />
              </el-form-item>
              
              <el-form-item>
                <el-button type="primary" @click="changePassword" :loading="changingPassword">
                  修改密码
                </el-button>
                <el-button @click="resetPasswordForm">重置</el-button>
              </el-form-item>
            </el-form>
          </div>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- 编辑资料对话框 -->
    <el-dialog
      v-model="editDialogVisible"
      title="编辑个人资料"
      width="500px"
    >
      <el-form
        ref="editFormRef"
        :model="editForm"
        :rules="editRules"
        label-width="80px"
      >
        <el-form-item label="真实姓名" prop="realName">
          <el-input v-model="editForm.realName" />
        </el-form-item>
        <el-form-item label="邮箱" prop="email">
          <el-input v-model="editForm.email" />
        </el-form-item>
        <el-form-item label="手机" prop="phone">
          <el-input v-model="editForm.phone" />
        </el-form-item>
      </el-form>
      
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="editDialogVisible = false">取消</el-button>
          <el-button type="primary" @click="saveProfile" :loading="saving">
            保存
          </el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import { useAuthStore } from '@/stores/auth'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import {
  UserFilled,
  Camera,
  Star,
  CreditCard,
  Edit,
  DataLine,
  CircleCheck,
  TrendCharts,
  Calendar
} from '@element-plus/icons-vue'
import AvatarUpload from '@/components/AvatarUpload.vue'
import axios from 'axios'
import dayjs from 'dayjs'

const router = useRouter()
const authStore = useAuthStore()

// 响应式数据
const activeTab = ref('reservations')
const reservationsLoading = ref(false)
const updating = ref(false)
const changingPassword = ref(false)
const editDialogVisible = ref(false)
const saving = ref(false)

// 表单引用
const profileFormRef = ref<FormInstance>()
const passwordFormRef = ref<FormInstance>()
const editFormRef = ref<FormInstance>()

// 用户信息
const userInfo = computed(() => ({
  ...authStore.user,
  avatar: authStore.user?.avatarUrl || '',
  creditScore: authStore.user?.creditScore || 100
}))

// 用户头像
const userAvatar = ref('')

// 统计数据
const stats = reactive({
  totalReservations: 0,
  completedReservations: 0,
  successRate: 0,
  thisWeekReservations: 0
})

// 最近预约
const recentReservations = ref<any[]>([])

// 个人信息表单
const profileForm = reactive({
  realName: '',
  email: '',
  phone: '',
  studentId: ''
})

// 密码表单
const passwordForm = reactive({
  currentPassword: '',
  newPassword: '',
  confirmPassword: ''
})

// 编辑表单
const editForm = reactive({
  realName: '',
  email: '',
  phone: ''
})

// 验证规则
const profileRules: FormRules = {
  realName: [
    { required: true, message: '请输入真实姓名', trigger: 'blur' }
  ],
  email: [
    { required: true, message: '请输入邮箱地址', trigger: 'blur' },
    { type: 'email', message: '请输入正确的邮箱地址', trigger: 'blur' }
  ],
  phone: [
    { required: true, message: '请输入手机号码', trigger: 'blur' },
    { pattern: /^[1][3-9][0-9]{9}$/, message: '手机号格式不正确', trigger: 'blur' }
  ]
}

const passwordRules: FormRules = {
  currentPassword: [
    { required: true, message: '请输入当前密码', trigger: 'blur' }
  ],
  newPassword: [
    { required: true, message: '请输入新密码', trigger: 'blur' },
    { min: 6, max: 20, message: '密码长度在 6 到 20 个字符', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, message: '请确认新密码', trigger: 'blur' },
    {
      validator: (rule, value, callback) => {
        if (value !== passwordForm.newPassword) {
          callback(new Error('两次输入密码不一致'))
        } else {
          callback()
        }
      },
      trigger: 'blur'
    }
  ]
}

const editRules: FormRules = {
  realName: [
    { required: true, message: '请输入真实姓名', trigger: 'blur' }
  ],
  email: [
    { required: true, message: '请输入邮箱地址', trigger: 'blur' },
    { type: 'email', message: '请输入正确的邮箱地址', trigger: 'blur' }
  ],
  phone: [
    { required: true, message: '请输入手机号码', trigger: 'blur' },
    { pattern: /^[1][3-9][0-9]{9}$/, message: '手机号格式不正确', trigger: 'blur' }
  ]
}

// 工具函数
const getRoleColor = (role: string) => {
  const colorMap: Record<string, string> = {
    ADMIN: 'danger',
    TEACHER: 'warning',
    STUDENT: 'primary'
  }
  return colorMap[role] || 'info'
}

const getRoleText = (role: string) => {
  const textMap: Record<string, string> = {
    ADMIN: '管理员',
    TEACHER: '教师',
    STUDENT: '学生'
  }
  return textMap[role] || '用户'
}

const getCreditScoreClass = (score: number) => {
  if (score >= 90) return 'excellent'
  if (score >= 80) return 'good'
  if (score >= 70) return 'fair'
  return 'poor'
}

const getCreditLevel = (score: number) => {
  if (score >= 90) return '优秀'
  if (score >= 80) return '良好'
  if (score >= 70) return '中等'
  return '较差'
}

const getReservationStatusColor = (status: string) => {
  const colorMap: Record<string, string> = {
    PENDING: 'warning',
    ACTIVE: 'success',
    CANCELLED: 'danger',
    COMPLETED: 'info',
    OVERDUE: 'danger'
  }
  return colorMap[status] || 'default'
}

const getReservationStatusText = (status: string) => {
  const textMap: Record<string, string> = {
    PENDING: '待确认',
    ACTIVE: '进行中',
    CANCELLED: '已取消',
    COMPLETED: '已完成',
    OVERDUE: '已逾期'
  }
  return textMap[status] || status
}

const formatDateTime = (dateString: string) => {
  return dayjs(dateString).format('YYYY-MM-DD HH:mm')
}

const formatTime = (dateString: string) => {
  return dayjs(dateString).format('HH:mm')
}

// 页面跳转
const goToReservations = () => {
  router.push('/reservations')
}

const goToSpaces = () => {
  router.push('/spaces')
}

// 头像变化处理
const handleAvatarChange = async (avatarUrl: string) => {
  try {
    // 调用API更新用户头像
    const response = await axios.put('/api/users/avatar', {
      avatarUrl: avatarUrl
    })
    
    if (response.data.success) {
      // 更新本地存储的用户信息
      await authStore.fetchUserInfo()
      ElMessage.success('头像更新成功')
    } else {
      ElMessage.error(response.data.message || '头像更新失败')
    }
  } catch (error: any) {
    console.error('头像更新失败:', error)
    ElMessage.error(error.response?.data?.message || '头像更新失败')
  }
}

const editProfile = () => {
  editForm.realName = userInfo.value.realName || ''
  editForm.email = userInfo.value.email || ''
  editForm.phone = userInfo.value.phone || ''
  editDialogVisible.value = true
}

const updateProfile = async () => {
  if (!profileFormRef.value) return
  
  try {
    const valid = await profileFormRef.value.validate()
    if (!valid) return
    
    updating.value = true
    
    const response = await axios.put('/api/users/profile', profileForm)
    
    if (response.data.success) {
      ElMessage.success('个人信息更新成功')
      await authStore.fetchUserInfo()
    } else {
      ElMessage.error(response.data.message || '更新失败')
    }
  } catch (error: any) {
    ElMessage.error(error.response?.data?.message || '更新失败，请稍后重试')
  } finally {
    updating.value = false
  }
}

const changePassword = async () => {
  if (!passwordFormRef.value) return
  
  try {
    const valid = await passwordFormRef.value.validate()
    if (!valid) return
    
    changingPassword.value = true
    
    const response = await axios.put('/api/users/password', {
      currentPassword: passwordForm.currentPassword,
      newPassword: passwordForm.newPassword
    })
    
    if (response.data.success) {
      ElMessage.success('密码修改成功')
      resetPasswordForm()
    } else {
      ElMessage.error(response.data.message || '密码修改失败')
    }
  } catch (error: any) {
    ElMessage.error(error.response?.data?.message || '密码修改失败，请稍后重试')
  } finally {
    changingPassword.value = false
  }
}

const saveProfile = async () => {
  if (!editFormRef.value) return
  
  try {
    const valid = await editFormRef.value.validate()
    if (!valid) return
    
    saving.value = true
    
    const response = await axios.put('/api/users/profile', editForm)
    
    if (response.data.success) {
      ElMessage.success('个人资料保存成功')
      editDialogVisible.value = false
      await authStore.fetchUserInfo()
      initUserInfo()
    } else {
      ElMessage.error(response.data.message || '保存失败')
    }
  } catch (error: any) {
    ElMessage.error(error.response?.data?.message || '保存失败，请稍后重试')
  } finally {
    saving.value = false
  }
}

const resetForm = () => {
  profileFormRef.value?.resetFields()
  initUserInfo()
}

const resetPasswordForm = () => {
  passwordFormRef.value?.resetFields()
  Object.assign(passwordForm, {
    currentPassword: '',
    newPassword: '',
    confirmPassword: ''
  })
}

// 数据获取
const fetchStats = async () => {
  try {
    const response = await axios.get('/api/users/stats')
    if (response.data.success) {
      Object.assign(stats, response.data.data)
    }
  } catch (error) {
    console.error('获取统计数据失败:', error)
  }
}

const fetchRecentReservations = async () => {
  try {
    reservationsLoading.value = true
    const response = await axios.get('/api/reservations/my', {
      params: { page: 0, size: 5 }
    })
    
    if (response.data.success) {
      recentReservations.value = response.data.data.content || []
    }
  } catch (error) {
    console.error('获取预约记录失败:', error)
  } finally {
    reservationsLoading.value = false
  }
}

const initUserInfo = () => {
  if (userInfo.value) {
    profileForm.realName = userInfo.value.realName || ''
    profileForm.email = userInfo.value.email || ''
    profileForm.phone = userInfo.value.phone || ''
    profileForm.studentId = userInfo.value.studentId || ''
    userAvatar.value = userInfo.value.avatarUrl || ''
  }
}

// 组件挂载
onMounted(() => {
  console.log('👤 个人中心页面加载')
  initUserInfo()
  fetchStats()
  fetchRecentReservations()
})
</script>

<style scoped>
.profile-container {
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
  background: #f5f7fa;
  min-height: calc(100vh - 60px);
}

.profile-card {
  margin-bottom: 20px;
  border-radius: 12px;
  border: none;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.profile-header {
  display: flex;
  align-items: center;
  gap: 24px;
  padding: 20px;
}

.avatar-section {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 8px;
}

.user-info {
  flex: 1;
}

.username {
  margin: 0 0 12px 0;
  font-size: 24px;
  font-weight: 600;
  color: #333;
}

.user-meta {
  display: flex;
  gap: 12px;
  margin-bottom: 16px;
  flex-wrap: wrap;
}

.credit-score {
  display: flex;
  align-items: center;
  gap: 12px;
}

.score-label {
  font-size: 14px;
  color: #666;
}

.score-value {
  font-size: 32px;
  font-weight: 700;
}

.score-value.excellent {
  color: #67c23a;
}

.score-value.good {
  color: #409eff;
}

.score-value.fair {
  color: #e6a23c;
}

.score-value.poor {
  color: #f56c6c;
}

.score-level {
  font-size: 14px;
  color: #666;
}

.stats-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 16px;
  margin-bottom: 20px;
}

.stat-card {
  border-radius: 12px;
  border: none;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.stat-content {
  display: flex;
  align-items: center;
  gap: 16px;
  padding: 20px;
}

.stat-icon {
  width: 50px;
  height: 50px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
  color: white;
}

.total-icon {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.success-icon {
  background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
}

.rate-icon {
  background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);
}

.week-icon {
  background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
}

.stat-info {
  flex: 1;
}

.stat-number {
  font-size: 28px;
  font-weight: 700;
  color: #333;
  margin-bottom: 4px;
}

.stat-label {
  font-size: 14px;
  color: #666;
}

.content-card {
  border-radius: 12px;
  border: none;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.profile-tabs {
  padding: 20px;
}

.section-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.section-header h3 {
  margin: 0;
  font-size: 18px;
  font-weight: 600;
  color: #333;
}

.empty-state {
  text-align: center;
  padding: 40px;
}

.reservation-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.reservation-item {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 16px;
  background: #f8f9fa;
  border-radius: 8px;
  border-left: 4px solid #409eff;
}

.reservation-info {
  flex: 1;
}

.space-name {
  font-size: 16px;
  font-weight: 600;
  color: #333;
  margin-bottom: 4px;
}

.reservation-time {
  font-size: 14px;
  color: #666;
  margin-bottom: 4px;
}

.reservation-purpose {
  font-size: 14px;
  color: #999;
}

.profile-form,
.password-form {
  max-width: 500px;
  margin-top: 20px;
}

.security-section h3 {
  margin: 0 0 20px 0;
  font-size: 18px;
  font-weight: 600;
  color: #333;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .profile-container {
    padding: 16px;
  }
  
  .profile-header {
    flex-direction: column;
    text-align: center;
    gap: 16px;
  }
  
  .user-info {
    text-align: center;
  }
  
  .credit-score {
    justify-content: center;
  }
  
  .stats-grid {
    grid-template-columns: 1fr;
  }
  
  .reservation-item {
    flex-direction: column;
    align-items: flex-start;
    gap: 12px;
  }
}
</style>