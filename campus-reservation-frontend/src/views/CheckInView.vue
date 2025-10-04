<template>
  <div class="check-in-container">
    <el-card class="header-card">
      <div class="header-content">
        <h1 class="page-title">空间签到</h1>
        <p class="page-subtitle">扫描二维码或手动输入信息完成签到</p>
      </div>
    </el-card>

    <!-- 签到选项卡 -->
    <el-card class="main-card">
      <el-tabs v-model="activeTab" type="border-card">
        <!-- QR码扫描 -->
        <el-tab-pane label="扫码签到" name="scan">
          <QRScanner
            @scan="handleQRScan"
            @success="handleSignInSuccess"
            @error="handleSignInError"
          />
        </el-tab-pane>

        <!-- 手动签到 -->
        <el-tab-pane label="手动签到" name="manual">
          <div class="manual-signin">
            <el-form
              ref="manualFormRef"
              :model="manualForm"
              :rules="manualRules"
              label-width="120px"
              style="max-width: 500px; margin: 0 auto;"
            >
              <el-form-item label="预约编号" prop="reservationId">
                <el-input
                  v-model="manualForm.reservationId"
                  placeholder="请输入预约编号"
                  type="number"
                  clearable
                />
              </el-form-item>
              
              <el-form-item label="验证码" prop="token">
                <el-input
                  v-model="manualForm.token"
                  placeholder="请输入验证码"
                  show-password
                  clearable
                />
              </el-form-item>
              
              <el-form-item>
                <el-button
                  type="primary"
                  size="large"
                  @click="handleManualSignIn"
                  :loading="signingIn"
                  class="signin-button"
                >
                  <el-icon><Key /></el-icon>
                  确认签到
                </el-button>
              </el-form-item>
            </el-form>

            <el-divider>如何获取验证码？</el-divider>
            
            <div class="help-info">
              <el-alert
                title="获取验证码方法"
                type="info"
                :closable="false"
              >
                <template #default>
                  <ol style="margin: 0; padding-left: 20px;">
                    <li>前往"我的预约"页面</li>
                    <li>找到对应的预约记录</li>
                    <li>点击"签到码"按钮</li>
                    <li>查看二维码下方的验证码信息</li>
                  </ol>
                </template>
              </el-alert>
            </div>
          </div>
        </el-tab-pane>
        
        <!-- 签到记录 -->
        <el-tab-pane label="签到记录" name="history">
          <div class="signin-history">
            <div class="history-filters">
              <el-form :model="historyFilter" inline>
                <el-form-item label="日期范围">
                  <el-date-picker
                    v-model="historyFilter.dateRange"
                    type="daterange"
                    range-separator="至"
                    start-placeholder="开始日期"
                    end-placeholder="结束日期"
                    @change="loadSignInHistory"
                  />
                </el-form-item>
                <el-form-item>
                  <el-button type="primary" @click="loadSignInHistory">
                    <el-icon><Search /></el-icon>
                    搜索
                  </el-button>
                </el-form-item>
              </el-form>
            </div>

            <div v-loading="historyLoading">
              <el-table :data="signInHistory" stripe>
                <el-table-column prop="id" label="签到编号" width="100" />
                <el-table-column label="空间信息" width="200">
                  <template #default="scope">
                    <div>
                      <div class="space-name">{{ scope.row.spaceName }}</div>
                      <div class="space-location">{{ scope.row.spaceLocation }}</div>
                    </div>
                  </template>
                </el-table-column>
                <el-table-column label="预约时间" width="180">
                  <template #default="scope">
                    <div>
                      <div>{{ formatDateTime(scope.row.reservationStart) }}</div>
                      <div class="time-range">{{ formatTime(scope.row.reservationStart) }} - {{ formatTime(scope.row.reservationEnd) }}</div>
                    </div>
                  </template>
                </el-table-column>
                <el-table-column label="签到时间" width="180">
                  <template #default="scope">
                    {{ formatDateTime(scope.row.signInTime) }}
                  </template>
                </el-table-column>
                <el-table-column label="状态" width="100">
                  <template #default="scope">
                    <el-tag
                      :type="scope.row.onTime ? 'success' : 'warning'"
                      size="small"
                    >
                      {{ scope.row.onTime ? '准时' : '迟到' }}
                    </el-tag>
                  </template>
                </el-table-column>
                <el-table-column label="信誉分变化" width="120">
                  <template #default="scope">
                    <span :class="scope.row.creditChange >= 0 ? 'credit-positive' : 'credit-negative'">
                      {{ scope.row.creditChange >= 0 ? '+' : '' }}{{ scope.row.creditChange }}
                    </span>
                  </template>
                </el-table-column>
              </el-table>
              
              <div class="pagination-container">
                <el-pagination
                  v-model:current-page="historyPagination.currentPage"
                  v-model:page-size="historyPagination.pageSize"
                  :total="historyPagination.total"
                  :page-sizes="[5, 10, 15, 20]"
                  layout="total, sizes, prev, pager, next, jumper"
                  @current-change="loadSignInHistory"
                  @size-change="loadSignInHistory"
                />
              </div>
            </div>
          </div>
        </el-tab-pane>
      </el-tabs>
    </el-card>

    <!-- 签到结果对话框 -->
    <el-dialog
      v-model="resultDialogVisible"
      :title="signInResult?.success ? '签到成功' : '签到失败'"
      width="500px"
      :close-on-click-modal="false"
    >
      <div class="result-content">
        <div :class="['result-icon', signInResult?.success ? 'success' : 'error']">
          <el-icon v-if="signInResult?.success" size="64"><SuccessFilled /></el-icon>
          <el-icon v-else size="64"><CircleCloseFilled /></el-icon>
        </div>
        
        <div class="result-message">
          <h3>{{ signInResult?.message }}</h3>
        </div>
        
        <div v-if="signInResult?.success && signInResult.details" class="result-details">
          <el-descriptions :column="1" border>
            <el-descriptions-item label="空间名称">
              {{ signInResult.details.spaceName }}
            </el-descriptions-item>
            <el-descriptions-item label="签到时间">
              {{ signInResult.details.signInTime }}
            </el-descriptions-item>
            <el-descriptions-item label="当前信誉分" v-if="signInResult.details.creditScore">
              <el-tag type="success">{{ signInResult.details.creditScore }}</el-tag>
            </el-descriptions-item>
          </el-descriptions>
        </div>
      </div>
      
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="closeResultDialog">
            {{ signInResult?.success ? '完成' : '重试' }}
          </el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { useRouter, useRoute } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import {
  Key,
  Search,
  SuccessFilled,
  CircleCloseFilled
} from '@element-plus/icons-vue'
import QRScanner from '@/components/QRScanner.vue'
import type { QRCodeData, QRVerificationResponse } from '@/types/qr'
import axios from 'axios'
import dayjs from 'dayjs'

const router = useRouter()
const route = useRoute()

interface SignInResult {
  success: boolean
  message: string
  details?: {
    spaceName?: string
    signInTime?: string
    creditScore?: number
  }
}

interface SignInHistoryItem {
  id: number
  spaceName: string
  spaceLocation: string
  reservationStart: string
  reservationEnd: string
  signInTime: string
  onTime: boolean
  creditChange: number
}

// 响应式数据
const activeTab = ref('scan')
const signingIn = ref(false)
const resultDialogVisible = ref(false)
const signInResult = ref<SignInResult | null>(null)
const historyLoading = ref(false)
const signInHistory = ref<SignInHistoryItem[]>([])

// 表单引用
const manualFormRef = ref<FormInstance>()

// 手动签到表单
const manualForm = reactive({
  reservationId: '',
  token: ''
})

// 表单验证规则
const manualRules: FormRules = {
  reservationId: [
    { required: true, message: '请输入预约编号', trigger: 'blur' },
    { pattern: /^\d+$/, message: '预约编号只能包含数字', trigger: 'blur' }
  ],
  token: [
    { required: true, message: '请输入验证码', trigger: 'blur' },
    { min: 6, message: '验证码至少6位', trigger: 'blur' }
  ]
}

// 历史记录筛选
const historyFilter = reactive({
  dateRange: [] as Date[]
})

// 历史记录分页
const historyPagination = reactive({
  currentPage: 1,
  pageSize: 5,
  total: 0
})

// 处理QR码扫描
const handleQRScan = (qrData: QRCodeData) => {
  console.log('扫描到QR码数据:', qrData)
}

// 处理签到成功
const handleSignInSuccess = (result: any) => {
  const data = result.data || result
  
  signInResult.value = {
    success: true,
    message: data.message || '签到成功！',
    details: {
      spaceName: data.spaceName,
      signInTime: data.checkInTime || dayjs().format('YYYY-MM-DD HH:mm:ss'),
      creditScore: data.creditScore
    }
  }
  
  // 显示详细的签到成功信息
  const message = data.creditRewarded && data.rewardPoints > 0 
    ? `签到成功！获得 ${data.rewardPoints} 信誉分奖励，当前信誉分：${data.creditScore}`
    : `签到成功！当前信誉分：${data.creditScore}`
  
  ElMessage({
    message,
    type: 'success',
    duration: 5000,
    showClose: true
  })
  
  resultDialogVisible.value = true
  
  // 刷新签到历史
  loadSignInHistory()
}

// 处理签到失败
const handleSignInError = (error: string) => {
  signInResult.value = {
    success: false,
    message: error
  }
  
  resultDialogVisible.value = true
}

// 手动签到
const handleManualSignIn = async () => {
  if (!manualFormRef.value) return

  try {
    const valid = await manualFormRef.value.validate()
    if (!valid) return

    signingIn.value = true

    const response = await axios.post('/api/reservations/checkin', {
      reservationId: parseInt(manualForm.reservationId),
      token: manualForm.token
    })

    if (response.data.success) {
      handleSignInSuccess(response.data)
      
      // 清空表单
      manualForm.reservationId = ''
      manualForm.token = ''
      manualFormRef.value.resetFields()
    } else {
      handleSignInError(response.data.message || '签到失败')
    }
  } catch (error: any) {
    const errorMessage = error.response?.data?.message || error.message || '签到失败，请稍后重试'
    handleSignInError(errorMessage)
  } finally {
    signingIn.value = false
  }
}

// 加载签到历史
const loadSignInHistory = async () => {
  try {
    historyLoading.value = true

    const params: any = {
      page: historyPagination.currentPage - 1,
      size: historyPagination.pageSize
    }

    if (historyFilter.dateRange && historyFilter.dateRange.length === 2) {
      params.startDate = dayjs(historyFilter.dateRange[0]).format('YYYY-MM-DD')
      params.endDate = dayjs(historyFilter.dateRange[1]).format('YYYY-MM-DD')
    }

    const response = await axios.get('/api/reservations/sign-in/history', { params })

    if (response.data.success) {
      signInHistory.value = response.data.data.content || []
      historyPagination.total = response.data.data.totalElements || 0
    } else {
      ElMessage.error('加载签到历史失败')
    }
  } catch (error) {
    console.error('加载签到历史失败:', error)
    ElMessage.error('加载签到历史失败')
  } finally {
    historyLoading.value = false
  }
}

// 关闭结果对话框
const closeResultDialog = () => {
  const wasSuccess = signInResult.value?.success
  
  resultDialogVisible.value = false
  signInResult.value = null
  
  // 如果签到成功，可以选择跳转到预约页面
  if (wasSuccess) {
    // router.push('/reservations')
  }
}

// 格式化时间
const formatDateTime = (dateString: string) => {
  return dayjs(dateString).format('YYYY-MM-DD HH:mm:ss')
}

const formatTime = (dateString: string) => {
  return dayjs(dateString).format('HH:mm')
}

// 组件挂载时加载数据
onMounted(() => {
  loadSignInHistory()

  // 从URL查询参数中获取预约ID
  const reservationId = route.query.reservationId as string
  if (reservationId) {
    manualForm.reservationId = reservationId
    // 自动切换到手动签到标签页
    activeTab.value = 'manual'
    ElMessage.success(`已自动填入预约编号: ${reservationId}`)
  }
})
</script>

<style scoped>
.check-in-container {
  padding: 20px;
  max-width: 1000px;
  margin: 0 auto;
}

.header-card {
  margin-bottom: 20px;
}

.header-content {
  text-align: center;
}

.page-title {
  margin: 0 0 8px 0;
  font-size: 28px;
  font-weight: 600;
  color: #333;
}

.page-subtitle {
  margin: 0;
  color: #666;
  font-size: 16px;
}

.main-card {
  min-height: 600px;
}

.manual-signin {
  padding: 20px;
}

.help-info {
  margin-top: 30px;
  max-width: 500px;
  margin-left: auto;
  margin-right: auto;
}

.signin-history {
  padding: 20px;
}

.history-filters {
  margin-bottom: 20px;
  display: flex;
  justify-content: center;
}

.space-name {
  font-weight: 600;
  color: #333;
}

.space-location {
  color: #666;
  font-size: 12px;
  margin-top: 2px;
}

.time-range {
  color: #666;
  font-size: 12px;
  margin-top: 2px;
}

.credit-positive {
  color: #67c23a;
  font-weight: 600;
}

.credit-negative {
  color: #f56c6c;
  font-weight: 600;
}

.pagination-container {
  display: flex;
  justify-content: center;
  margin-top: 20px;
}

.result-content {
  text-align: center;
  padding: 20px;
}

.result-icon {
  margin-bottom: 20px;
}

.result-icon.success {
  color: #67c23a;
}

.result-icon.error {
  color: #f56c6c;
}

.result-message {
  margin-bottom: 20px;
}

.result-message h3 {
  margin: 0;
  color: #333;
  font-size: 18px;
}

.result-details {
  text-align: left;
  max-width: 400px;
  margin: 0 auto;
}

.dialog-footer {
  display: flex;
  justify-content: center;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .check-in-container {
    padding: 10px;
  }
  
  .history-filters {
    flex-direction: column;
  }
}
</style>