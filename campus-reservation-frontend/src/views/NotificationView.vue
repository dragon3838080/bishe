<template>
  <div class="notification-container">
    <!-- 页面头部 -->
    <el-card class="header-card">
      <div class="header-content">
        <h1 class="page-title">
          <el-icon><Bell /></el-icon>
          消息通知中心
        </h1>
        <div class="header-actions">
          <el-badge :value="unreadCount" :hidden="unreadCount === 0" class="notification-badge">
            <el-button @click="markAllAsRead" :disabled="unreadCount === 0">
              <el-icon><Check /></el-icon>
              全部已读
            </el-button>
          </el-badge>
          <el-button @click="refreshNotifications">
            <el-icon><Refresh /></el-icon>
            刷新
          </el-button>
        </div>
      </div>
    </el-card>

    <!-- 通知筛选 -->
    <el-card class="filter-card">
      <div class="filter-content">
        <el-tabs v-model="activeFilter" @tab-change="handleFilterChange">
          <el-tab-pane label="全部消息" name="all">
            <el-badge :value="allCount" :hidden="allCount === 0" />
          </el-tab-pane>
          <el-tab-pane label="未读消息" name="unread">
            <el-badge :value="unreadCount" :hidden="unreadCount === 0" />
          </el-tab-pane>
          <el-tab-pane label="系统通知" name="system">
            <el-badge :value="systemCount" :hidden="systemCount === 0" />
          </el-tab-pane>
          <el-tab-pane label="预约消息" name="reservation">
            <el-badge :value="reservationCount" :hidden="reservationCount === 0" />
          </el-tab-pane>
          <el-tab-pane label="审核消息" name="audit">
            <el-badge :value="auditCount" :hidden="auditCount === 0" />
          </el-tab-pane>
        </el-tabs>
      </div>
    </el-card>

    <!-- 消息列表 -->
    <el-card class="content-card">
      <div v-loading="loading" class="notification-list">
        <div v-if="filteredNotifications.length === 0" class="empty-state">
          <el-empty :description="getEmptyDescription()">
            <el-button type="primary" @click="goToHome">返回首页</el-button>
          </el-empty>
        </div>
        
        <div v-else class="notification-items">
          <div
            v-for="notification in filteredNotifications"
            :key="notification.id"
            class="notification-item"
            :class="{ 'unread': !notification.isRead, 'high-priority': notification.priority === 'HIGH' }"
            @click="handleNotificationClick(notification)"
          >
            <div class="notification-icon">
              <el-icon :class="getNotificationIconClass(notification.type)">
                <component :is="getNotificationIcon(notification.type)" />
              </el-icon>
            </div>
            
            <div class="notification-content">
              <div class="notification-header">
                <h4 class="notification-title">{{ notification.title }}</h4>
                <div class="notification-meta">
                  <el-tag :type="getPriorityColor(notification.priority)" size="small">
                    {{ getPriorityText(notification.priority) }}
                  </el-tag>
                  <span class="notification-time">{{ formatTime(notification.createdTime) }}</span>
                </div>
              </div>
              
              <p class="notification-text">{{ notification.content }}</p>
              
              <div class="notification-footer">
                <el-tag :type="getTypeColor(notification.type)" size="small">
                  {{ getTypeText(notification.type) }}
                </el-tag>
                <div class="notification-actions">
                  <el-button 
                    v-if="!notification.isRead"
                    size="small" 
                    type="primary" 
                    text
                    @click.stop="markAsRead(notification)"
                  >
                    标记已读
                  </el-button>
                  <el-button 
                    size="small" 
                    type="danger" 
                    text
                    @click.stop="deleteNotification(notification)"
                  >
                    删除
                  </el-button>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>

      <!-- 分页 -->
      <div class="pagination-container">
        <el-pagination
          v-model:current-page="currentPage"
          v-model:page-size="pageSize"
          :page-sizes="[5, 10, 15, 20]"
          :total="totalCount"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleSizeChange"
          @current-change="handleCurrentChange"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  Bell,
  Check,
  Refresh,
  InfoFilled,
  Calendar,
  User,
  Setting,
  Warning
} from '@element-plus/icons-vue'
import axios from 'axios'
import dayjs from 'dayjs'

const router = useRouter()

// 响应式数据
const loading = ref(false)
const activeFilter = ref('all')
const currentPage = ref(1)
const pageSize = ref(20)
const totalCount = ref(0)

// 通知数据
const notifications = ref<any[]>([])

// 统计数据
const stats = reactive({
  allCount: 0,
  unreadCount: 0,
  systemCount: 0,
  reservationCount: 0,
  auditCount: 0
})

// 计算属性
const { allCount, unreadCount, systemCount, reservationCount, auditCount } = stats

const filteredNotifications = computed(() => {
  switch (activeFilter.value) {
    case 'unread':
      return notifications.value.filter(n => !n.isRead)
    case 'system':
      return notifications.value.filter(n => n.type === 'SYSTEM')
    case 'reservation':
      return notifications.value.filter(n => n.type === 'RESERVATION')
    case 'audit':
      return notifications.value.filter(n => n.type === 'AUDIT')
    default:
      return notifications.value
  }
})

// 工具函数
const getNotificationIcon = (type: string) => {
  const iconMap: Record<string, any> = {
    SYSTEM: Setting,
    RESERVATION: Calendar,
    AUDIT: User,
    CREDIT: InfoFilled,
    REMINDER: Bell
  }
  return iconMap[type] || InfoFilled
}

const getNotificationIconClass = (type: string) => {
  const classMap: Record<string, string> = {
    SYSTEM: 'system-icon',
    RESERVATION: 'reservation-icon',
    AUDIT: 'audit-icon',
    CREDIT: 'credit-icon',
    REMINDER: 'reminder-icon'
  }
  return classMap[type] || 'default-icon'
}

const getPriorityColor = (priority: string) => {
  const colorMap: Record<string, string> = {
    LOW: 'info',
    NORMAL: 'primary',
    HIGH: 'warning',
    URGENT: 'danger'
  }
  return colorMap[priority] || 'primary'
}

const getPriorityText = (priority: string) => {
  const textMap: Record<string, string> = {
    LOW: '低',
    NORMAL: '普通',
    HIGH: '高',
    URGENT: '紧急'
  }
  return textMap[priority] || priority
}

const getTypeColor = (type: string) => {
  const colorMap: Record<string, string> = {
    SYSTEM: 'primary',
    RESERVATION: 'success',
    AUDIT: 'warning',
    CREDIT: 'info',
    REMINDER: 'danger'
  }
  return colorMap[type] || 'primary'
}

const getTypeText = (type: string) => {
  const textMap: Record<string, string> = {
    SYSTEM: '系统',
    RESERVATION: '预约',
    AUDIT: '审核',
    CREDIT: '信誉',
    REMINDER: '提醒'
  }
  return textMap[type] || type
}

const formatTime = (timeString: string) => {
  const now = dayjs()
  const time = dayjs(timeString)
  const diffDays = now.diff(time, 'day')
  
  if (diffDays === 0) {
    return time.format('HH:mm')
  } else if (diffDays === 1) {
    return '昨天 ' + time.format('HH:mm')
  } else if (diffDays < 7) {
    return diffDays + '天前'
  } else {
    return time.format('MM-DD HH:mm')
  }
}

const getEmptyDescription = () => {
  switch (activeFilter.value) {
    case 'unread':
      return '暂无未读消息'
    case 'system':
      return '暂无系统通知'
    case 'reservation':
      return '暂无预约消息'
    case 'audit':
      return '暂无审核消息'
    default:
      return '暂无消息'
  }
}

// 事件处理
const handleFilterChange = (filterName: string) => {
  activeFilter.value = filterName
  currentPage.value = 1
}

const handleNotificationClick = (notification: any) => {
  // 如果未读，先标记为已读
  if (!notification.isRead) {
    markAsRead(notification)
  }
  
  // 根据通知类型跳转到相应页面
  switch (notification.type) {
    case 'RESERVATION':
      if (notification.relatedId) {
        router.push(`/reservations?id=${notification.relatedId}`)
      } else {
        router.push('/reservations')
      }
      break
    case 'AUDIT':
      if (notification.relatedId) {
        router.push(`/admin?tab=reservations&id=${notification.relatedId}`)
      }
      break
    default:
      // 系统通知等不需要跳转
      break
  }
}

const markAsRead = async (notification: any) => {
  try {
    await axios.put(`/api/notifications/${notification.id}/read`)
    notification.isRead = true
    notification.readTime = new Date().toISOString()
    updateStats()
    ElMessage.success('已标记为已读')
  } catch (error: any) {
    ElMessage.error('操作失败')
  }
}

const markAllAsRead = async () => {
  try {
    await axios.put('/api/notifications/read-all')
    notifications.value.forEach(n => {
      if (!n.isRead) {
        n.isRead = true
        n.readTime = new Date().toISOString()
      }
    })
    updateStats()
    ElMessage.success('全部消息已标记为已读')
  } catch (error: any) {
    ElMessage.error('操作失败')
  }
}

const deleteNotification = async (notification: any) => {
  try {
    await ElMessageBox.confirm(
      '确定要删除这条消息吗？',
      '确认删除',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )
    
    await axios.delete(`/api/notifications/${notification.id}`)
    const index = notifications.value.findIndex(n => n.id === notification.id)
    if (index > -1) {
      notifications.value.splice(index, 1)
    }
    updateStats()
    ElMessage.success('消息已删除')
  } catch (error: any) {
    if (error !== 'cancel') {
      ElMessage.error('删除失败')
    }
  }
}

const refreshNotifications = () => {
  loadNotifications()
}

const goToHome = () => {
  router.push('/home')
}

const handleSizeChange = (size: number) => {
  pageSize.value = size
  currentPage.value = 1
  loadNotifications()
}

const handleCurrentChange = (page: number) => {
  currentPage.value = page
  loadNotifications()
}

// 数据加载
const loadNotifications = async () => {
  try {
    loading.value = true
    
    const response = await axios.get('/api/notifications', {
      params: {
        page: currentPage.value - 1,
        size: pageSize.value,
        type: activeFilter.value === 'all' ? undefined : activeFilter.value.toUpperCase()
      }
    })
    
    if (response.data.success) {
      notifications.value = response.data.data.content || []
      totalCount.value = response.data.data.totalElements || 0
      updateStats()
    } else {
      throw new Error(response.data.message || '获取通知失败')
    }
  } catch (error: any) {
    console.error('加载通知失败:', error)
    ElMessage.error(error.message || '加载通知失败')
    
    // 提供模拟数据
    notifications.value = [
      {
        id: 1,
        title: '预约审核通过',
        content: '您的图书馆研讨室A01预约已通过审核，请按时到场签到。',
        type: 'RESERVATION',
        priority: 'NORMAL',
        isRead: false,
        relatedId: 123,
        createdTime: new Date().toISOString()
      },
      {
        id: 2,
        title: '系统维护通知',
        content: '系统将于今晚22:00-24:00进行维护，期间可能影响正常使用。',
        type: 'SYSTEM',
        priority: 'HIGH',
        isRead: true,
        createdTime: new Date(Date.now() - 3600000).toISOString()
      },
      {
        id: 3,
        title: '信誉分奖励',
        content: '恭喜您按时完成预约，获得5分信誉分奖励！',
        type: 'CREDIT',
        priority: 'NORMAL',
        isRead: false,
        createdTime: new Date(Date.now() - 7200000).toISOString()
      }
    ]
    updateStats()
  } finally {
    loading.value = false
  }
}

const updateStats = () => {
  stats.allCount = notifications.value.length
  stats.unreadCount = notifications.value.filter(n => !n.isRead).length
  stats.systemCount = notifications.value.filter(n => n.type === 'SYSTEM').length
  stats.reservationCount = notifications.value.filter(n => n.type === 'RESERVATION').length
  stats.auditCount = notifications.value.filter(n => n.type === 'AUDIT').length
}

// 组件挂载
onMounted(() => {
  loadNotifications()
})
</script>

<style scoped>
.notification-container {
  padding: 20px;
  max-width: 1000px;
  margin: 0 auto;
  background: transparent;
}

.header-card {
  margin-bottom: 20px;
  border-radius: 12px;
  border: none;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.header-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px;
}

.page-title {
  margin: 0;
  font-size: 24px;
  font-weight: 600;
  color: #333;
  display: flex;
  align-items: center;
  gap: 8px;
}

.header-actions {
  display: flex;
  gap: 12px;
  align-items: center;
}

.notification-badge {
  display: inline-block;
}

.filter-card {
  margin-bottom: 20px;
  border-radius: 12px;
  border: none;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.filter-content {
  padding: 10px 20px;
}

.content-card {
  border-radius: 12px;
  border: none;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
  min-height: 400px;
}

.notification-list {
  padding: 20px;
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
}

.notification-items {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.notification-item {
  display: flex;
  gap: 16px;
  padding: 20px;
  background: #f8f9fa;
  border-radius: 12px;
  border-left: 4px solid #e4e7ed;
  cursor: pointer;
  transition: all 0.3s ease;
  position: relative;
}

.notification-item:hover {
  background: #f0f9ff;
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.notification-item.unread {
  border-left-color: #409eff;
  background: #ecf5ff;
}

.notification-item.unread::before {
  content: '';
  position: absolute;
  top: 20px;
  right: 20px;
  width: 8px;
  height: 8px;
  background: #409eff;
  border-radius: 50%;
}

.notification-item.high-priority {
  border-left-color: #f56c6c;
}

.notification-icon {
  flex-shrink: 0;
  width: 40px;
  height: 40px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 18px;
  color: white;
}

.system-icon {
  background: linear-gradient(135deg, #409eff 0%, #36a3f7 100%);
}

.reservation-icon {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
}

.audit-icon {
  background: linear-gradient(135deg, #e6a23c 0%, #ebb563 100%);
}

.credit-icon {
  background: linear-gradient(135deg, #f56c6c 0%, #f78989 100%);
}

.reminder-icon {
  background: linear-gradient(135deg, #909399 0%, #b1b3b8 100%);
}

.default-icon {
  background: linear-gradient(135deg, #909399 0%, #b1b3b8 100%);
}

.notification-content {
  flex: 1;
  min-width: 0;
}

.notification-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 8px;
  gap: 12px;
}

.notification-title {
  margin: 0;
  font-size: 16px;
  font-weight: 600;
  color: #333;
  line-height: 1.4;
  flex: 1;
}

.notification-meta {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-shrink: 0;
}

.notification-time {
  font-size: 12px;
  color: #909399;
  white-space: nowrap;
}

.notification-text {
  margin: 0 0 12px 0;
  font-size: 14px;
  color: #666;
  line-height: 1.5;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.notification-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.notification-actions {
  display: flex;
  gap: 8px;
}

.pagination-container {
  padding: 20px;
  display: flex;
  justify-content: center;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .notification-container {
    padding: 16px;
  }
  
  .header-content {
    flex-direction: column;
    gap: 16px;
    align-items: flex-start;
  }
  
  .notification-item {
    padding: 16px;
  }
  
  .notification-header {
    flex-direction: column;
    align-items: flex-start;
    gap: 8px;
  }
  
  .notification-meta {
    align-self: flex-end;
  }
  
  .notification-footer {
    flex-direction: column;
    align-items: flex-start;
    gap: 8px;
  }
}
</style>
