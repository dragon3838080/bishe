<template>
  <div class="reservation-container">
    <el-card class="header-card">
      <div class="header-content">
        <h1 class="page-title">我的预约</h1>
        <p class="page-subtitle">查看和管理您的预约记录</p>
      </div>
    </el-card>

    <el-card class="main-card">
      <div class="reservation-list">
        <el-table
          :data="reservations"
          v-loading="loading"
          stripe
          class="reservation-table"
          empty-text="暂无预约记录"
        >
          <el-table-column prop="id" label="预约编号" width="100" />

          <el-table-column label="空间信息" width="200">
            <template #default="scope">
              <div class="space-info">
                <div class="space-name">{{ scope.row.spaceName || '未知空间' }}</div>
                <div class="space-location">{{ scope.row.spaceLocation || '' }}</div>
              </div>
            </template>
          </el-table-column>

          <el-table-column label="预约时间" width="300">
            <template #default="scope">
              <div class="time-info">
                <div class="date">{{ formatDate(scope.row.startTime) }}</div>
                <div class="time">
                  {{ formatTime(scope.row.startTime) }} - {{ formatTime(scope.row.endTime) }}
                </div>
              </div>
            </template>
          </el-table-column>

          <el-table-column prop="purpose" label="预约用途" width="200">
            <template #default="scope">
              <div class="purpose-text">{{ scope.row.purpose || '无' }}</div>
            </template>
          </el-table-column>

          <el-table-column label="状态" width="120">
            <template #default="scope">
              <el-tag :type="getStatusColor(scope.row.status)" size="small">
                {{ getStatusText(scope.row.status) }}
              </el-tag>
            </template>
          </el-table-column>

          <el-table-column label="操作" width="200" fixed="right">
            <template #default="scope">
              <div class="action-buttons">
                <el-button type="primary" size="small" @click="viewDetails(scope.row)">
                  详情
                </el-button>
                <el-button
                  v-if="scope.row.status === 'PENDING'"
                  type="success"
                  size="small"
                  @click="handleCheckIn(scope.row)"
                >
                  签到
                </el-button>
              </div>
            </template>
          </el-table-column>
        </el-table>
      </div>
    </el-card>

    <el-dialog
      v-model="detailDialogVisible"
      title="预约详情"
      width="600px"
    >
      <div v-if="selectedReservation" class="detail-content">
        <el-descriptions :column="2" border>
          <el-descriptions-item label="预约编号">
            {{ selectedReservation.id }}
          </el-descriptions-item>
          <el-descriptions-item label="预约状态">
            <el-tag :type="getStatusColor(selectedReservation.status)">
              {{ getStatusText(selectedReservation.status) }}
            </el-tag>
          </el-descriptions-item>
          <el-descriptions-item label="空间名称">
            {{ selectedReservation.spaceName || '未知空间' }}
          </el-descriptions-item>
          <el-descriptions-item label="空间位置">
            {{ selectedReservation.spaceLocation || '未知位置' }}
          </el-descriptions-item>
          <el-descriptions-item label="预约日期">
            {{ formatDate(selectedReservation.startTime) }}
          </el-descriptions-item>
          <el-descriptions-item label="预约时间">
            {{ formatTime(selectedReservation.startTime) }} - {{ formatTime(selectedReservation.endTime) }}
          </el-descriptions-item>
          <el-descriptions-item label="预约用途" :span="2">
            {{ selectedReservation.purpose || '无' }}
          </el-descriptions-item>
        </el-descriptions>
      </div>

      <template #footer>
        <span class="dialog-footer">
          <el-button @click="detailDialogVisible = false">关闭</el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted } from 'vue'
import { ElMessage } from 'element-plus'
import { useRouter } from 'vue-router'
import request from '@/utils/request'
import dayjs from 'dayjs'

const router = useRouter()
const loading = ref(false)
const reservations = ref<any[]>([])
const detailDialogVisible = ref(false)
const selectedReservation = ref<any>(null)

const formatDate = (dateStr: string) => {
  if (!dateStr) return ''
  return dayjs(dateStr).format('YYYY-MM-DD')
}

const formatTime = (dateStr: string) => {
  if (!dateStr) return ''
  return dayjs(dateStr).format('HH:mm')
}

const getStatusColor = (status: string) => {
  const statusMap: Record<string, string> = {
    'PENDING': 'warning',
    'ACTIVE': 'success',
    'COMPLETED': 'info',
    'CANCELLED': 'danger',
    'OVERDUE': 'danger'
  }
  return statusMap[status] || 'info'
}

const getStatusText = (status: string) => {
  const statusMap: Record<string, string> = {
    'PENDING': '待使用',
    'ACTIVE': '使用中',
    'COMPLETED': '已完成',
    'CANCELLED': '已取消',
    'OVERDUE': '已违约'
  }
  return statusMap[status] || '未知'
}

const viewDetails = (reservation: any) => {
  selectedReservation.value = reservation
  detailDialogVisible.value = true
}

const handleCheckIn = (reservation: any) => {
  // 跳转到签到页面，并传递预约ID作为查询参数
  router.push({
    path: '/check-in',
    query: {
      reservationId: reservation.id
    }
  })
}

const fetchReservations = async () => {
  loading.value = true
  try {
    const response = await request.get('/reservations/my')
    if (response.data.success) {
      const data = response.data.data
      if (Array.isArray(data)) {
        reservations.value = data
      } else if (data && data.content) {
        reservations.value = data.content || []
      } else {
        reservations.value = []
      }
    } else {
      ElMessage.error(response.data.message || '获取预约列表失败')
    }
  } catch (error) {
    console.error('获取预约列表失败:', error)
    ElMessage.error('获取预约列表失败')
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  fetchReservations()
})
</script>

<style scoped>
.reservation-container {
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
}

.header-card {
  margin-bottom: 20px;
}

.header-content {
  text-align: center;
  padding: 20px;
}

.page-title {
  font-size: 28px;
  color: #2c3e50;
  margin-bottom: 10px;
}

.page-subtitle {
  color: #7f8c8d;
  font-size: 16px;
}

.main-card {
  margin-bottom: 20px;
}

.reservation-table {
  width: 100%;
}

.space-info {
  display: flex;
  flex-direction: column;
}

.space-name {
  font-weight: bold;
  color: #2c3e50;
}

.space-location {
  font-size: 12px;
  color: #7f8c8d;
}

.time-info {
  display: flex;
  flex-direction: column;
}

.date {
  font-weight: bold;
  color: #2c3e50;
}

.time {
  font-size: 12px;
  color: #7f8c8d;
}

.purpose-text {
  max-width: 150px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.action-buttons {
  display: flex;
  gap: 8px;
}

.detail-content {
  padding: 20px 0;
}
</style>
