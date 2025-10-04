<template>
  <div class="spaces-container">
    <el-card class="header-card">
      <div class="header-content">
        <h1 class="page-title">空间列表</h1>
        <p class="page-subtitle">浏览和预约校园空间</p>
      </div>
    </el-card>

    <!-- 搜索和筛选区域 -->
    <el-card class="filter-card">
      <el-form :model="filterForm" inline class="filter-form">
        <el-form-item label="空间名称">
          <el-input
            v-model="filterForm.name"
            placeholder="请输入空间名称"
            clearable
            @input="handleSearch"
          />
        </el-form-item>
        
        <el-form-item label="空间类型">
          <el-select 
            v-model="filterForm.type"
            placeholder="请选择空间类型"
            clearable
            @change="handleSearch"
          >
            <el-option label="教室" value="CLASSROOM" />
            <el-option label="会议室" value="MEETING_ROOM" />
            <el-option label="实验室" value="LAB" />
            <el-option label="活动室" value="ACTIVITY_ROOM" />
          </el-select>
        </el-form-item>
        
        <el-form-item label="容量">
          <el-input-number
            v-model="filterForm.capacity"
            :min="1"
            placeholder="最小容量"
            @change="handleSearch"
          />
        </el-form-item>
        
        <el-form-item>
          <el-button type="primary" @click="handleSearch">
            <el-icon><Search /></el-icon>
            搜索
          </el-button>
          <el-button @click="resetFilter">
            <el-icon><Refresh /></el-icon>
            重置
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 空间列表 -->
    <el-card class="spaces-card">
      <div v-loading="loading" class="spaces-grid">
        <div
          v-for="space in spaces"
          :key="space.id"
          class="space-item"
        >
          <el-card :body-style="{ padding: '0px' }" class="space-card">
            <div class="space-image">
              <el-icon class="image-icon"><House /></el-icon>
            </div>
            
            <div class="space-content">
              <div class="space-header">
                <h3 class="space-name">{{ space.name }}</h3>
                <el-tag 
                  :type="getSpaceTypeColor(space.type)"
                  size="small"
                >
                  {{ getSpaceTypeText(space.type) }}
                </el-tag>
              </div>
              
              <div class="space-info">
                <div class="info-item">
                  <el-icon><Location /></el-icon>
                  <span>{{ space.location }}</span>
                </div>
                <div class="info-item">
                  <el-icon><User /></el-icon>
                  <span>容量: {{ space.capacity }}人</span>
                </div>
                <div class="info-item">
                  <el-icon><InfoFilled /></el-icon>
                  <el-tag 
                    :type="space.status === 'AVAILABLE' ? 'success' : 'danger'"
                    size="small"
                  >
                    {{ space.status === 'AVAILABLE' ? '可用' : '不可用' }}
                  </el-tag>
                </div>
              </div>
              
              <div class="space-description">
                <p>{{ space.description || '暂无描述' }}</p>
              </div>
              
              <div class="space-actions">
                <el-button 
                  type="primary"
                  size="small"
                  :disabled="space.status !== 'AVAILABLE'"
                  @click="handleReserve(space)"
                >
                  <el-icon><Calendar /></el-icon>
                  预约
                </el-button>
                <el-button 
                  type="default"
                  size="small"
                  @click="viewSpaceDetails(space)"
                >
                  <el-icon><View /></el-icon>
                  详情
                </el-button>
              </div>
            </div>
          </el-card>
        </div>
      </div>
      
      <!-- 分页 -->
      <div class="pagination-container">
        <el-pagination
          v-model:current-page="pagination.currentPage"
          v-model:page-size="pagination.pageSize"
          :total="pagination.total"
          :page-sizes="[6, 12, 18, 24]"
          layout="total, sizes, prev, pager, next, jumper"
          @current-change="handlePageChange"
          @size-change="handleSizeChange"
        />
      </div>
    </el-card>
    
    <!-- 预约对话框 -->
    <el-dialog
      v-model="reserveDialogVisible"
      title="预约空间"
      width="500px"
    >
      <el-form :model="reserveForm" :rules="reserveRules" ref="reserveFormRef">
        <el-form-item label="选择日期" prop="date">
          <el-date-picker
            v-model="reserveForm.date"
            type="date"
            placeholder="选择日期"
            :disabled-date="disabledDate"
            style="width: 100%"
          />
        </el-form-item>
        
        <el-form-item label="开始时间" prop="startTime">
          <el-time-picker
            v-model="reserveForm.startTime"
            placeholder="选择开始时间"
            style="width: 100%"
          />
        </el-form-item>
        
        <el-form-item label="结束时间" prop="endTime">
          <el-time-picker
            v-model="reserveForm.endTime"
            placeholder="选择结束时间"
            style="width: 100%"
          />
        </el-form-item>
        
        <el-form-item label="预约用途" prop="purpose">
          <el-input
            v-model="reserveForm.purpose"
            type="textarea"
            :rows="3"
            placeholder="请简要说明预约用途"
          />
        </el-form-item>
      </el-form>
      
      <template #footer>
        <span class="dialog-footer">
          <el-button @click="reserveDialogVisible = false">取消</el-button>
          <el-button type="primary" @click="confirmReserve" :loading="reserveLoading">
            确认预约
          </el-button>
        </span>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import type { FormInstance, FormRules } from 'element-plus'
import axios from 'axios'

// 响应式数据
const loading = ref(false)
const spaces = ref<any[]>([])
const reserveDialogVisible = ref(false)
const reserveLoading = ref(false)
const selectedSpace = ref<any>(null)
const reserveFormRef = ref<FormInstance>()

// 搜索筛选表单
const filterForm = reactive({
  name: '',
  type: '',
  capacity: null
})

// 分页数据
const pagination = reactive({
  currentPage: 1,
  pageSize: 6,
  total: 0
})

// 预约表单
const reserveForm = reactive({
  date: '',
  startTime: '',
  endTime: '',
  purpose: ''
})

// 预约表单验证规则
const reserveRules: FormRules = {
  date: [{ required: true, message: '请选择日期', trigger: 'change' }],
  startTime: [{ required: true, message: '请选择开始时间', trigger: 'change' }],
  endTime: [{ required: true, message: '请选择结束时间', trigger: 'change' }],
  purpose: [{ required: true, message: '请填写预约用途', trigger: 'blur' }]
}

// 获取空间列表
const fetchSpaces = async () => {
  try {
    loading.value = true
    const params = {
      page: pagination.currentPage - 1,
      size: pagination.pageSize,
      keyword: filterForm.name || undefined,
      type: filterForm.type || undefined
    }
    
    const response = await axios.get('/api/spaces', { params })
    
    if (response.data.success) {
      spaces.value = response.data.data.content || []
      pagination.total = response.data.data.totalElements || 0
    } else {
      ElMessage.error('获取空间列表失败')
    }
  } catch (error) {
    ElMessage.error('网络错误，请稍后重试')
    console.error('获取空间列表失败:', error)
  } finally {
    loading.value = false
  }
}

// 搜索处理
const handleSearch = () => {
  pagination.currentPage = 1
  fetchSpaces()
}

// 重置筛选
const resetFilter = () => {
  filterForm.name = ''
  filterForm.type = ''
  filterForm.capacity = null
  handleSearch()
}

// 分页处理
const handlePageChange = (page: number) => {
  pagination.currentPage = page
  fetchSpaces()
}

const handleSizeChange = (size: number) => {
  pagination.pageSize = size
  pagination.currentPage = 1
  fetchSpaces()
}

// 预约处理
const handleReserve = (space: any) => {
  selectedSpace.value = space
  reserveDialogVisible.value = true
  
  // 重置表单
  Object.assign(reserveForm, {
    date: '',
    startTime: '',
    endTime: '',
    purpose: ''
  })
}

// 确认预约
const confirmReserve = async () => {
  if (!reserveFormRef.value) return
  
  try {
    const valid = await reserveFormRef.value.validate()
    if (!valid) return
    
    reserveLoading.value = true
    
    // 组合日期和时间
    const startDateTime = new Date(`${reserveForm.date} ${reserveForm.startTime}`)
    const endDateTime = new Date(`${reserveForm.date} ${reserveForm.endTime}`)
    
    const reserveData = {
      spaceId: selectedSpace.value.id,
      startTime: startDateTime.toISOString(),
      endTime: endDateTime.toISOString(),
      purpose: reserveForm.purpose
    }
    
    const response = await axios.post('/api/reservations', reserveData)
    
    if (response.data.success) {
      ElMessage.success('预约成功！')
      reserveDialogVisible.value = false
      fetchSpaces() // 刷新列表
    } else {
      ElMessage.error(response.data.message || '预约失败')
    }
  } catch (error: any) {
    ElMessage.error(error.response?.data?.message || '预约失败，请稍后重试')
  } finally {
    reserveLoading.value = false
  }
}

// 查看空间详情
const viewSpaceDetails = (space: any) => {
  ElMessageBox.alert(
    `<div>
      <p><strong>空间名称:</strong> ${space.name}</p>
      <p><strong>位置:</strong> ${space.location}</p>
      <p><strong>类型:</strong> ${getSpaceTypeText(space.type)}</p>
      <p><strong>容量:</strong> ${space.capacity}人</p>
      <p><strong>状态:</strong> ${space.status === 'AVAILABLE' ? '可用' : '不可用'}</p>
      <p><strong>描述:</strong> ${space.description || '暂无描述'}</p>
    </div>`,
    '空间详情',
    {
      dangerouslyUseHTMLString: true,
      confirmButtonText: '关闭'
    }
  )
}

// 禁用过去的日期
const disabledDate = (time: Date) => {
  return time.getTime() < Date.now() - 24 * 60 * 60 * 1000
}

// 工具函数
const getSpaceTypeText = (type: string) => {
  const typeMap: Record<string, string> = {
    CLASSROOM: '教室',
    MEETING_ROOM: '会议室',
    LAB: '实验室',
    ACTIVITY_ROOM: '活动室'
  }
  return typeMap[type] || type
}

const getSpaceTypeColor = (type: string) => {
  const colorMap: Record<string, string> = {
    CLASSROOM: 'primary',
    MEETING_ROOM: 'success',
    LAB: 'warning',
    ACTIVITY_ROOM: 'info'
  }
  return colorMap[type] || 'default'
}

// 组件挂载时获取数据
onMounted(() => {
  fetchSpaces()
})
</script>

<style scoped>
.spaces-container {
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
  animation: fadeInScale 0.6s ease-out;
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

.filter-card {
  margin-bottom: 20px;
}

.filter-form {
  display: flex;
  flex-wrap: wrap;
  gap: 16px;
}

.spaces-card {
  min-height: 600px;
}

.spaces-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: 20px;
  margin-bottom: 20px;
}

.space-card {
  transition: all 0.3s ease;
  cursor: pointer;
}

.space-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 25px rgba(0, 0, 0, 0.1);
}

.space-image {
  height: 120px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  display: flex;
  align-items: center;
  justify-content: center;
}

.image-icon {
  font-size: 48px;
  color: white;
}

.space-content {
  padding: 16px;
}

.space-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 12px;
}

.space-name {
  margin: 0;
  font-size: 18px;
  font-weight: 600;
  color: #333;
}

.space-info {
  margin-bottom: 12px;
}

.info-item {
  display: flex;
  align-items: center;
  gap: 6px;
  margin-bottom: 6px;
  color: #666;
  font-size: 14px;
}

.space-description {
  margin-bottom: 16px;
  color: #666;
  font-size: 14px;
  min-height: 40px;
}

.space-actions {
  display: flex;
  gap: 8px;
}

.pagination-container {
  display: flex;
  justify-content: center;
  margin-top: 20px;
}

.dialog-footer {
  display: flex;
  justify-content: flex-end;
  gap: 10px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .spaces-container {
    padding: 10px;
  }
  
  .spaces-grid {
    grid-template-columns: 1fr;
  }
  
  .filter-form {
    flex-direction: column;
  }
}
</style>