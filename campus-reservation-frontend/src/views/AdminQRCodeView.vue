<template>
  <div class="admin-qr-view">
    <el-card class="page-card">
      <template #header>
        <div class="card-header">
          <h2>
            <el-icon><CircleCheck /></el-icon>
            签到码管理
          </h2>
          <p class="subtitle">为学生预约生成签到二维码</p>
        </div>
      </template>

      <!-- 搜索筛选 -->
      <div class="filter-section">
        <el-form :model="filterForm" inline class="filter-form">
          <el-form-item label="预约状态">
            <el-select v-model="filterForm.status" placeholder="选择状态" clearable>
              <el-option label="全部" value="" />
              <el-option label="待签到" value="PENDING" />
              <el-option label="已签到" value="CHECKED_IN" />
              <el-option label="已完成" value="COMPLETED" />
              <el-option label="已取消" value="CANCELLED" />
            </el-select>
          </el-form-item>
          
          <el-form-item label="预约日期">
            <el-date-picker
              v-model="filterForm.dateRange"
              type="daterange"
              range-separator="至"
              start-placeholder="开始日期"
              end-placeholder="结束日期"
              format="YYYY-MM-DD"
              value-format="YYYY-MM-DD"
            />
          </el-form-item>
          
          <el-form-item>
            <el-button type="primary" @click="fetchReservations" :loading="loading">
              <el-icon><Search /></el-icon>
              搜索
            </el-button>
            <el-button @click="resetFilter">
              <el-icon><Refresh /></el-icon>
              重置
            </el-button>
          </el-form-item>
        </el-form>
      </div>

      <!-- 预约列表 -->
      <div class="table-section">
        <el-table 
          :data="reservations" 
          v-loading="loading"
          stripe
          class="reservation-table"
        >
          <el-table-column prop="id" label="预约ID" width="80" />
          
          <el-table-column label="空间信息" min-width="150">
            <template #default="scope">
              <div class="space-info">
                <div class="space-name">{{ scope.row.space?.name || '未知空间' }}</div>
                <div class="space-location">{{ scope.row.space?.location || '位置未知' }}</div>
              </div>
            </template>
          </el-table-column>
          
          <el-table-column label="预约时间" width="140">
            <template #default="scope">
              <div class="time-info">
                <div>{{ dayjs(scope.row.startTime).format('MM-DD') }}</div>
                <div class="time-range">
                  {{ dayjs(scope.row.startTime).format('HH:mm') }}-{{ dayjs(scope.row.endTime).format('HH:mm') }}
                </div>
              </div>
            </template>
          </el-table-column>
          
          <el-table-column label="预约人" width="120">
            <template #default="scope">
              <div class="user-info">
                <div>{{ scope.row.user?.realName || scope.row.user?.username || '未知用户' }}</div>
                <div class="user-id">ID: {{ scope.row.userId }}</div>
              </div>
            </template>
          </el-table-column>
          
          <el-table-column prop="status" label="状态" width="100">
            <template #default="scope">
              <el-tag :type="getStatusType(scope.row.status)">
                {{ getStatusText(scope.row.status) }}
              </el-tag>
            </template>
          </el-table-column>
          
          <el-table-column label="操作" width="180" fixed="right">
            <template #default="scope">
              <div class="action-buttons">
                <el-button
                  v-if="scope.row.status === 'PENDING'"
                  type="primary"
                  size="small"
                  @click="showQRCode(scope.row)"
                  class="action-btn"
                >
                  签到码
                </el-button>

                <el-button
                  type="info"
                  size="small"
                  @click="viewDetail(scope.row)"
                  class="action-btn"
                >
                  详情
                </el-button>
              </div>
            </template>
          </el-table-column>
        </el-table>

        <!-- 分页 -->
        <div class="pagination-wrapper">
          <el-pagination
            v-model:current-page="pagination.currentPage"
            v-model:page-size="pagination.pageSize"
            :page-sizes="[5, 10, 15, 20]"
            :total="pagination.total"
            layout="total, sizes, prev, pager, next, jumper"
            @current-change="handlePageChange"
            @size-change="handleSizeChange"
          />
        </div>
      </div>
    </el-card>
    
    <!-- 详情对话框 -->
    <el-dialog
      v-model="detailDialogVisible"
      title="预约详情"
      width="600px"
    >
      <div v-if="selectedReservation" class="detail-content">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="预约ID">{{ selectedReservation.id }}</el-descriptions-item>
          <el-descriptions-item label="状态">
            <el-tag :type="getStatusType(selectedReservation.status)">
              {{ getStatusText(selectedReservation.status) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="空间名称">{{ selectedReservation.space?.name }}</el-descriptions-item>
          <el-descriptions-item label="空间位置">{{ selectedReservation.space?.location }}</el-descriptions-item>
          <el-descriptions-item label="预约人">{{ selectedReservation.user?.realName || selectedReservation.user?.username }}</el-descriptions-item>
          <el-descriptions-item label="用户ID">{{ selectedReservation.userId }}</el-descriptions-item>
          <el-descriptions-item label="开始时间">{{ dayjs(selectedReservation.startTime).format('YYYY-MM-DD HH:mm:ss') }}</el-descriptions-item>
          <el-descriptions-item label="结束时间">{{ dayjs(selectedReservation.endTime).format('YYYY-MM-DD HH:mm:ss') }}</el-descriptions-item>
          <el-descriptions-item label="创建时间">{{ dayjs(selectedReservation.createdTime).format('YYYY-MM-DD HH:mm:ss') }}</el-descriptions-item>
          <el-descriptions-item label="更新时间">{{ dayjs(selectedReservation.updatedTime).format('YYYY-MM-DD HH:mm:ss') }}</el-descriptions-item>
        </el-descriptions>
      </div>
      
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="detailDialogVisible = false">关闭</el-button>
        </span>
      </template>
    </el-dialog>

    <!-- QR码对话框 -->
    <el-dialog
      v-model="qrCodeDialogVisible"
      title="签到二维码"
      width="500px"
      :close-on-click-modal="false"
    >
      <QRCodeDisplay
        v-if="selectedQRReservation"
        :reservation-id="selectedQRReservation.id"
        :user-id="selectedQRReservation.userId"
        :space-id="selectedQRReservation.spaceId"
        :space-name="selectedQRReservation.space?.name"
        :expires-at="qrCodeExpiresAt"
        :token="qrCodeToken"
        :show-download="true"
        :show-refresh="true"
        :can-refresh="true"
        @refresh="refreshQRCode"
        @error="handleQRError"
      />
      
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="closeQRDialog">关闭</el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import request from '@/utils/request'
import dayjs from 'dayjs'
import QRCodeDisplay from '@/components/QRCodeDisplay.vue'
import { Search, Refresh, CircleCheck, View } from '@element-plus/icons-vue'

// 响应式数据
const loading = ref(false)
const reservations = ref<any[]>([])
const detailDialogVisible = ref(false)
const qrCodeDialogVisible = ref(false)
const selectedReservation = ref<any>(null)
const selectedQRReservation = ref<any>(null)
const qrCodeToken = ref<string>('')
const qrCodeExpiresAt = ref<string>('')

// 筛选表单
const filterForm = reactive({
  status: '', // 默认显示所有状态
  dateRange: null as any
})

// 分页数据
const pagination = reactive({
  currentPage: 1,
  pageSize: 5,
  total: 0
})

// 获取所有预约列表（管理员视图）
const fetchReservations = async () => {
  try {
    loading.value = true
    const params: any = {
      page: pagination.currentPage - 1,
      size: pagination.pageSize,
      status: filterForm.status || undefined
    }
    
    if (filterForm.dateRange && filterForm.dateRange.length === 2) {
      params.startDate = filterForm.dateRange[0]
      params.endDate = filterForm.dateRange[1]
    }
    
    console.log('🔍 获取所有预约列表，参数:', params)
    const response = await request.get('/reservations/admin/all', { params })
    
    if (response.data.success) {
      reservations.value = response.data.data.content || []
      pagination.total = response.data.data.totalElements || 0
      console.log('✅ 获取预约列表成功:', reservations.value.length, '条记录')
      console.log('📋 预约数据详情:', reservations.value.map(r => ({ id: r.id, status: r.status, spaceName: r.spaceName })))
    } else {
      ElMessage.error('获取预约列表失败: ' + response.data.message)
    }
  } catch (error: any) {
    console.error('获取预约列表失败:', error)
    ElMessage.error('获取预约列表失败: ' + (error.response?.data?.message || error.message))
  } finally {
    loading.value = false
  }
}

// 重置筛选
const resetFilter = () => {
  filterForm.status = '' // 重置为显示所有状态
  filterForm.dateRange = null
  pagination.currentPage = 1
  fetchReservations()
}

// 分页处理
const handlePageChange = (page: number) => {
  pagination.currentPage = page
  fetchReservations()
}

const handleSizeChange = (size: number) => {
  pagination.pageSize = size
  pagination.currentPage = 1
  fetchReservations()
}

// 状态相关
const getStatusType = (status: string) => {
  const statusMap: Record<string, string> = {
    'PENDING': 'warning',
    'CHECKED_IN': 'success',
    'COMPLETED': 'info',
    'CANCELLED': 'danger'
  }
  return statusMap[status] || 'info'
}

const getStatusText = (status: string) => {
  const statusMap: Record<string, string> = {
    'PENDING': '待签到',
    'CHECKED_IN': '已签到',
    'COMPLETED': '已完成',
    'CANCELLED': '已取消'
  }
  return statusMap[status] || status
}

// 查看详情
const viewDetail = (reservation: any) => {
  selectedReservation.value = reservation
  detailDialogVisible.value = true
}

// 显示QR码
const showQRCode = async (reservation: any) => {
  try {
    console.log('🔍 显示QR码，预约数据:', reservation)

    // 确保预约数据包含userId字段
    const reservationWithUserId = {
      ...reservation,
      userId: reservation.userId || reservation.user?.id || reservation.user_id
    }
    console.log('🔧 修正后的预约数据:', reservationWithUserId)

    selectedQRReservation.value = reservationWithUserId
    
    // 调用后端API获取QR码token和过期时间
    console.log('🔄 调用API获取QR码...')
    const response = await request.get(`/reservations/${reservation.id}/qr-token`)
    console.log('📥 QR码API响应:', response.data)
    
    if (response.data.success) {
      qrCodeToken.value = response.data.data.token
      qrCodeExpiresAt.value = response.data.data.expiresAt
      qrCodeDialogVisible.value = true
    } else {
      ElMessage.error('获取签到码失败: ' + response.data.message)
    }
  } catch (error: any) {
    const errorMsg = error.response?.data?.message || error.message
    ElMessage.error('获取签到码失败: ' + errorMsg)
    console.error('获取签到码失败:', error)
  }
}

// 刷新QR码
const refreshQRCode = async () => {
  if (!selectedQRReservation.value) return
  
  try {
    const response = await request.post(`/reservations/${selectedQRReservation.value.id}/refresh-qr-token`)
    
    if (response.data.success) {
      qrCodeToken.value = response.data.data.token
      qrCodeExpiresAt.value = response.data.data.expiresAt
      ElMessage.success('签到码已刷新')
    } else {
      ElMessage.error('刷新签到码失败')
    }
  } catch (error) {
    ElMessage.error('刷新签到码失败，请稍后重试')
    console.error('刷新签到码失败:', error)
  }
}

// 处理QR码错误
const handleQRError = (error: string) => {
  console.error('QR码错误:', error)
  ElMessage.error(error)
}

// 关闭QR码对话框
const closeQRDialog = () => {
  qrCodeDialogVisible.value = false
  selectedQRReservation.value = null
  qrCodeToken.value = ''
  qrCodeExpiresAt.value = ''
}

// 初始化
onMounted(() => {
  fetchReservations()
})
</script>

<style scoped>
.admin-qr-view {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: 100vh;
}

.page-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.card-header {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.card-header h2 {
  margin: 0;
  color: #303133;
  display: flex;
  align-items: center;
  gap: 8px;
}

.subtitle {
  margin: 0;
  color: #909399;
  font-size: 14px;
}

.filter-section {
  margin-bottom: 20px;
  padding: 20px;
  background: #f8f9fa;
  border-radius: 6px;
}

.filter-form {
  display: flex;
  flex-wrap: wrap;
  gap: 16px;
}

.table-section {
  margin-top: 20px;
}

.reservation-table {
  width: 100%;
  margin-bottom: 20px;
}

.space-info {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.space-name {
  font-weight: 500;
  color: #303133;
}

.space-location {
  font-size: 12px;
  color: #909399;
}

.time-info {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.time-range {
  font-size: 12px;
  color: #606266;
}

.user-info {
  display: flex;
  flex-direction: column;
  gap: 4px;
}

.user-id {
  font-size: 12px;
  color: #909399;
}

.action-buttons {
  display: flex;
  flex-direction: row;
  gap: 6px;
  justify-content: center;
}

.action-btn {
  width: 100%;
  font-size: 12px;
}

.pagination-wrapper {
  display: flex;
  justify-content: center;
  margin-top: 20px;
}

.detail-content {
  padding: 10px 0;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .admin-qr-view {
    padding: 10px;
  }

  .filter-form {
    flex-direction: column;
  }

  .action-buttons {
    flex-direction: row;
    flex-wrap: wrap;
    gap: 3px;
  }

  .action-btn {
    flex: 1;
    min-width: 45px;
    font-size: 11px;
    padding: 0 4px;
  }
}
</style>
