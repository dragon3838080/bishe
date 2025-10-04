<template>
  <div class="create-reservation-container">
    <!-- 页面标题 -->
    <el-card class="header-card">
      <div class="header-content">
        <h1 class="page-title">创建预约</h1>
        <p class="page-subtitle">选择空间和时间进行预约</p>
      </div>
    </el-card>

    <!-- 预约表单 -->
    <el-card class="form-card">
      <el-form ref="formRef" :model="form" :rules="rules" label-width="100px">
        <!-- 空间选择 -->
        <el-form-item label="选择空间" prop="spaceId">
          <el-select v-model="form.spaceId" placeholder="请选择空间" style="width: 100%;" @change="onSpaceChange">
            <el-option 
              v-for="space in spaces" 
              :key="space.id" 
              :value="space.id"
              :label="`${space.name} (${space.location}) - 容量${space.capacity}人`"
            />
          </el-select>
        </el-form-item>

        <!-- 空间信息展示 -->
        <el-card v-if="selectedSpace" class="space-info-card" style="margin-bottom: 20px;">
          <h3>空间信息</h3>
          <el-descriptions :column="2" border>
            <el-descriptions-item label="名称">{{ selectedSpace.name }}</el-descriptions-item>
            <el-descriptions-item label="位置">{{ selectedSpace.location }}</el-descriptions-item>
            <el-descriptions-item label="类型">{{ getSpaceTypeText(selectedSpace.type) }}</el-descriptions-item>
            <el-descriptions-item label="容量">{{ selectedSpace.capacity }}人</el-descriptions-item>
            <el-descriptions-item label="设备" :span="2">{{ selectedSpace.equipment }}</el-descriptions-item>
            <el-descriptions-item label="规则" :span="2">{{ selectedSpace.rules }}</el-descriptions-item>
          </el-descriptions>
        </el-card>

        <!-- 预约时间 -->
        <el-form-item label="预约日期" prop="date">
          <el-date-picker
            v-model="form.date"
            type="date"
            placeholder="选择日期"
            :disabled-date="disabledDate"
            style="width: 100%;"
            value-format="YYYY-MM-DD"
          />
        </el-form-item>

        <el-form-item label="开始时间" prop="startTime">
          <el-time-picker
            v-model="form.startTime"
            placeholder="选择开始时间"
            format="HH:mm"
            value-format="HH:mm"
            style="width: 100%;"
            clearable
          />
        </el-form-item>

        <el-form-item label="结束时间" prop="endTime">
          <el-time-picker
            v-model="form.endTime"
            placeholder="选择结束时间"
            format="HH:mm"
            value-format="HH:mm"
            style="width: 100%;"
            clearable
          />
        </el-form-item>
        
        <el-form-item>
          <el-button @click="resetToFutureTime" type="info" size="small">
            🕒 重置为未来时间
          </el-button>
          <span style="margin-left: 10px; color: #666; font-size: 12px;">
            如果选择的时间是过去时间，请点击此按钮重置
          </span>
        </el-form-item>

        <!-- 预约信息 -->
        <el-form-item label="预约用途" prop="purpose">
          <el-input
            v-model="form.purpose"
            placeholder="请输入预约用途"
            maxlength="100"
            show-word-limit
          />
        </el-form-item>

        <el-form-item label="参与人数" prop="participantsCount">
          <el-input-number v-model="form.participantsCount" :min="1" :max="100" style="width: 100%;" />
        </el-form-item>

        <!-- 提交按钮 -->
        <el-form-item>
          <el-button type="primary" @click="submitForm" :loading="submitting">
            创建预约
          </el-button>
          <el-button @click="resetForm">重置</el-button>
          <el-button @click="$router.push('/reservations')">返回预约列表</el-button>
        </el-form-item>
      </el-form>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { useRouter } from 'vue-router'
import request from '@/utils/request'
import dayjs from 'dayjs'

const router = useRouter()
const formRef = ref()
const submitting = ref(false)
const spaces = ref<any[]>([])
const selectedSpace = ref<any>(null)

// 初始化表单，设置合理的默认时间
const initializeForm = () => {
  const now = dayjs()
  // 确保选择未来时间：如果当前时间已经很晚，就选择明天
  let targetDate = now
  let startHour = now.add(1, 'hour').startOf('hour')
  
  // 如果已经是晚上22点后，就选择明天上午10点
  if (now.hour() >= 22) {
    targetDate = now.add(1, 'day')
    startHour = targetDate.hour(10).minute(0).second(0)
  }
  
  const endTime = startHour.add(2, 'hour')
  
  return {
    spaceId: '',
    date: targetDate.format('YYYY-MM-DD'),
    startTime: startHour.format('HH:mm'),
    endTime: endTime.format('HH:mm'),
    purpose: '',
    participantsCount: 1
  }
}

const form = reactive(initializeForm())

// 重置为未来时间
const resetToFutureTime = () => {
  const newForm = initializeForm()
  Object.assign(form, newForm)
  ElMessage.success('已重置为未来时间')
}

const rules = {
  spaceId: [{ required: true, message: '请选择空间', trigger: 'change' }],
  date: [{ required: true, message: '请选择日期', trigger: 'change' }],
  startTime: [{ required: true, message: '请选择开始时间', trigger: 'change' }],
  endTime: [{ required: true, message: '请选择结束时间', trigger: 'change' }],
  purpose: [{ required: true, message: '请输入预约用途', trigger: 'blur' }],
  participantsCount: [{ required: true, message: '请输入参与人数', trigger: 'blur' }]
}

// 禁用过去的日期
const disabledDate = (time: Date) => {
  return time.getTime() < Date.now() - 8.64e7 // 不能选择昨天之前的日期
}

// 空间类型文本映射
const getSpaceTypeText = (type: string) => {
  const typeMap: Record<string, string> = {
    'CLASSROOM': '教室',
    'MEETING_ROOM': '会议室', 
    'STUDY_ROOM': '学习室',
    'LIBRARY_STUDY_ROOM': '图书馆学习室',
    'LAB': '实验室',
    'MULTIMEDIA_ROOM': '多媒体教室',
    'STADIUM': '体育场馆',
    'GYM': '健身房',
    'AUDITORIUM': '礼堂',
    'ACTIVITY_ROOM': '活动室',
    'ART_STUDIO': '艺术工作室'
  }
  return typeMap[type] || type
}

// 加载空间列表
const loadSpaces = async () => {
  try {
    const response = await request.get('/spaces?page=0&size=100')
    
    if (response.data.success) {
      // 从分页数据中提取空间列表
      const spaceData = response.data.data
      if (spaceData && spaceData.content) {
        spaces.value = spaceData.content
      } else {
        spaces.value = []
      }
      // 静默加载，不显示成功消息
    } else {
      ElMessage.error('加载空间失败: ' + response.data.message)
    }
  } catch (error: any) {
    const errorMsg = error.response?.data?.message || error.message
    ElMessage.error('加载空间失败: ' + errorMsg)
  }
}

// 空间选择变化
const onSpaceChange = (spaceId: string) => {
  selectedSpace.value = spaces.value.find(space => space.id === spaceId)
}

// 提交表单
const submitForm = async () => {
  if (!formRef.value) return
  
  try {
    await formRef.value.validate()
    
    submitting.value = true
    
    // 组合日期和时间
    const [startHour, startMinute] = form.startTime.split(':').map(Number)
    const [endHour, endMinute] = form.endTime.split(':').map(Number)
    
    const startDateTime = dayjs(form.date)
      .hour(startHour)
      .minute(startMinute)
      .second(0)
    
    const endDateTime = dayjs(form.date)
      .hour(endHour)
      .minute(endMinute)
      .second(0)
    
    // 验证时间是否为未来时间
    const now = dayjs()
    
    if (startDateTime.isBefore(now)) {
      ElMessage.error(`预约开始时间必须是未来时间！当前时间：${now.format('YYYY-MM-DD HH:mm')}，选择时间：${startDateTime.format('YYYY-MM-DD HH:mm')}`)
      submitting.value = false
      return
    }
    
    if (endDateTime.isBefore(startDateTime)) {
      ElMessage.error('结束时间必须晚于开始时间')
      submitting.value = false
      return
    }
    
    // 转换为本地时间字符串（不使用UTC）
    const startTimeISO = startDateTime.format('YYYY-MM-DDTHH:mm:ss')
    const endTimeISO = endDateTime.format('YYYY-MM-DDTHH:mm:ss')
    
    const reservationData = {
      spaceId: form.spaceId,
      startTime: startTimeISO,
      endTime: endTimeISO,
      purpose: form.purpose,
      participantsCount: form.participantsCount
    }
    
    const response = await request.post('/reservations', reservationData)
    
    if (response.data.success) {
      ElMessage.success('预约创建成功！')
      
      // 询问是否跳转到预约列表
      ElMessageBox.confirm('预约创建成功！是否跳转到预约列表查看？', '成功', {
        confirmButtonText: '去查看',
        cancelButtonText: '继续创建',
        type: 'success'
      }).then(() => {
        router.push('/reservations')
      }).catch(() => {
        resetForm()
      })
    } else {
      ElMessage.error('创建预约失败: ' + response.data.message)
    }
  } catch (error: any) {
    const errorMsg = error.response?.data?.message || error.message
    ElMessage.error('创建预约失败: ' + errorMsg)
  } finally {
    submitting.value = false
  }
}

// 重置表单
const resetForm = () => {
  if (formRef.value) {
    formRef.value.resetFields()
  }
  const newForm = initializeForm()
  Object.assign(form, newForm)
  selectedSpace.value = null
}

// 页面加载时获取空间列表
onMounted(() => {
  loadSpaces()
})
</script>

<style scoped>
.create-reservation-container {
  max-width: 800px;
  margin: 0 auto;
  padding: 20px;
  animation: fadeInScale 0.6s ease-out;
}

.header-card {
  margin-bottom: 24px;
  text-align: center;
  background: rgba(255, 255, 255, 0.9) !important;
  backdrop-filter: blur(10px);
  position: relative;
  overflow: hidden;
}

.header-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.05) 0%, rgba(118, 75, 162, 0.05) 100%);
}

.header-content {
  padding: 20px;
}

.page-title {
  font-size: 32px;
  font-weight: 700;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
  margin: 0 0 12px 0;
  position: relative;
  z-index: 1;
}

.page-subtitle {
  color: #666;
  font-size: 16px;
  margin: 0;
}

.form-card {
  margin-bottom: 24px;
  background: rgba(255, 255, 255, 0.95) !important;
  backdrop-filter: blur(15px);
  position: relative;
  overflow: hidden;
}

.form-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.02) 0%, rgba(118, 75, 162, 0.02) 100%);
}

.space-info-card {
  background: linear-gradient(135deg, rgba(248, 249, 250, 0.9) 0%, rgba(233, 236, 239, 0.9) 100%) !important;
  border: none !important;
  backdrop-filter: blur(10px);
  position: relative;
  overflow: hidden;
}

.space-info-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(102, 126, 234, 0.05) 0%, rgba(118, 75, 162, 0.05) 100%);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.space-info-card:hover::before {
  opacity: 1;
}

.space-info-card h3 {
  margin: 0 0 16px 0;
  color: #495057;
  font-size: 16px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .create-reservation-container {
    padding: 10px;
  }
  
  .page-title {
    font-size: 24px;
  }
  
  .page-subtitle {
    font-size: 14px;
  }
}
</style>