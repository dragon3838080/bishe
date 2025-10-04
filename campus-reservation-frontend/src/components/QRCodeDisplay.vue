<template>
  <div class="qr-code-container">
    <!-- QR码显示 -->
    <div v-if="qrCodeUrl" class="qr-code-display">
      <div class="qr-code-image">
        <img :src="qrCodeUrl" :alt="altText" />
      </div>
      
      <div class="qr-code-info">
        <h3>{{ title }}</h3>
        <p v-if="description">{{ description }}</p>
        
        <div class="qr-code-details">
          <div class="detail-item">
            <el-icon><Clock /></el-icon>
            <span>有效期至: {{ formatTime(expiresAt) }}</span>
          </div>

          <div v-if="spaceName" class="detail-item">
            <el-icon><Location /></el-icon>
            <span>空间: {{ spaceName }}</span>
          </div>

          <div class="detail-item">
            <el-icon><Calendar /></el-icon>
            <span>预约编号: {{ reservationId }}</span>
          </div>
        </div>

        <!-- QR码类型选择器 -->
        <div class="qr-type-selector">
          <div class="type-label">QR码类型：</div>
          <el-radio-group v-model="qrType" @change="generateQRCode" size="small">
            <el-radio label="json">扫码签到</el-radio>
            <el-radio label="url">网页链接</el-radio>
            <el-radio label="text">直接显示</el-radio>
          </el-radio-group>
          <p class="type-tip">
            {{ qrType === 'json' ? '用于扫码签到（推荐）' :
               qrType === 'url' ? '扫码后跳转到签到页面（需要网络）' :
               '扫码后直接显示签到成功信息（微信可直接识别）' }}
          </p>
        </div>
        
        <!-- 过期提示 -->
        <el-alert
          v-if="isExpired"
          title="QR码已过期"
          type="error"
          :closable="false"
          class="expired-alert"
        />
        
        <!-- 操作按钮 -->
        <div class="qr-code-actions">
          <el-button 
            v-if="showDownload"
            type="primary" 
            @click="downloadQRCode"
            :disabled="isExpired"
          >
            <el-icon><Download /></el-icon>
            下载QR码
          </el-button>
          
          <el-button 
            v-if="showRefresh && canRefresh"
            type="default" 
            @click="refreshQRCode"
            :loading="refreshing"
          >
            <el-icon><Refresh /></el-icon>
            刷新
          </el-button>
          
          <el-button 
            v-if="showShare"
            type="default" 
            @click="shareQRCode"
            :disabled="isExpired"
          >
            <el-icon><Share /></el-icon>
            分享
          </el-button>
        </div>
      </div>
    </div>
    
    <!-- 加载状态 -->
    <div v-if="loading" class="qr-code-loading">
      <el-icon class="loading-icon"><Loading /></el-icon>
      <p>正在生成QR码...</p>
    </div>
    
    <!-- 错误状态 -->
    <div v-if="error && !loading" class="qr-code-error">
      <el-icon class="error-icon"><Warning /></el-icon>
      <p>{{ error }}</p>
      <el-button type="primary" @click="retry">重试</el-button>
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, watch, onMounted } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  Clock,
  Location,
  Calendar,
  Download,
  Refresh,
  Share,
  Loading,
  Warning
} from '@element-plus/icons-vue'
import dayjs from 'dayjs'
import { QRCodeUtils } from '@/utils/qrcode'
import type { QRCodeData } from '@/types/qr'

interface Props {
  // QR码数据
  reservationId: number
  userId?: number
  spaceId?: number
  spaceName?: string
  expiresAt: string
  token: string
  
  // 显示选项
  title?: string
  description?: string
  altText?: string
  
  // 功能选项
  showDownload?: boolean
  showRefresh?: boolean
  showShare?: boolean
  canRefresh?: boolean
  
  // 尺寸选项
  size?: 'small' | 'medium' | 'large'
}

const props = withDefaults(defineProps<Props>(), {
  title: '签到二维码',
  description: '请在预约时间内使用此二维码签到',
  altText: '签到二维码',
  showDownload: true,
  showRefresh: false,
  showShare: false,
  canRefresh: false,
  size: 'medium'
})

const emit = defineEmits<{
  refresh: []
  share: [qrCodeUrl: string]
  error: [error: string]
}>()

// 响应式数据
const qrCodeUrl = ref<string>('')
const loading = ref(false)
const error = ref<string>('')
const refreshing = ref(false)
const qrType = ref<'url' | 'text' | 'json'>('json') // 默认使用JSON类型用于扫码签到

// 计算属性
const isExpired = computed(() => {
  if (!props.expiresAt) return false
  return QRCodeUtils.isQRCodeExpired(props.expiresAt)
})

const qrCodeSize = computed(() => {
  const sizeMap = {
    small: 150,
    medium: 200,
    large: 250
  }
  return sizeMap[props.size]
})

// 格式化时间
const formatTime = (timeStr: string) => {
  return dayjs(timeStr).format('YYYY-MM-DD HH:mm:ss')
}

// 生成QR码
const generateQRCode = async () => {
  if (!props.reservationId || !props.token) {
    error.value = '缺少必要的QR码参数'
    return
  }

  loading.value = true
  error.value = ''

  try {
    let qrContent: string

    if (qrType.value === 'url') {
      // 生成微信扫码签到URL
      qrContent = QRCodeUtils.createWeChatSignInURL(
        props.reservationId,
        props.token
      )
    } else if (qrType.value === 'json') {
      // 生成简化的文本格式（reservationId:token）- 更容易解析
      qrContent = `${props.reservationId}:${props.token}`
    } else {
      // 生成签到成功文本
      qrContent = QRCodeUtils.createWeChatSignInText(
        props.spaceName || '未知空间',
        props.reservationId,
        props.token
      )
    }

    const options = {
      width: qrCodeSize.value,
      margin: 2,
      color: {
        dark: '#1976d2',
        light: '#ffffff'
      }
    }

    qrCodeUrl.value = await QRCodeUtils.generateQRCode(qrContent, options)
  } catch (err: any) {
    error.value = err.message || '生成QR码失败'
    emit('error', error.value)
  } finally {
    loading.value = false
  }
}

// 下载QR码
const downloadQRCode = () => {
  if (!qrCodeUrl.value) return

  const link = document.createElement('a')
  link.download = `reservation-${props.reservationId}-qrcode.png`
  link.href = qrCodeUrl.value
  document.body.appendChild(link)
  link.click()
  document.body.removeChild(link)
  
  ElMessage.success('QR码下载成功')
}

// 刷新QR码
const refreshQRCode = async () => {
  refreshing.value = true
  try {
    emit('refresh')
    await generateQRCode()
    ElMessage.success('QR码刷新成功')
  } catch (err: any) {
    ElMessage.error('QR码刷新失败')
  } finally {
    refreshing.value = false
  }
}

// 分享QR码
const shareQRCode = () => {
  if (!qrCodeUrl.value) return
  
  if (navigator.share) {
    // 使用原生分享API（如果支持）
    navigator.share({
      title: props.title,
      text: props.description,
      url: qrCodeUrl.value
    }).then(() => {
      ElMessage.success('分享成功')
    }).catch(() => {
      // 降级到复制链接
      copyQRCodeUrl()
    })
  } else {
    // 降级到复制链接
    copyQRCodeUrl()
  }
  
  emit('share', qrCodeUrl.value)
}

// 复制QR码链接
const copyQRCodeUrl = () => {
  navigator.clipboard.writeText(qrCodeUrl.value).then(() => {
    ElMessage.success('QR码链接已复制到剪贴板')
  }).catch(() => {
    ElMessage.error('复制失败')
  })
}

// 重试生成
const retry = () => {
  generateQRCode()
}

// 监听props变化
watch(
  () => [props.reservationId, props.token, props.expiresAt],
  () => {
    if (props.reservationId && props.token) {
      generateQRCode()
    }
  },
  { immediate: true }
)

// 组件挂载时生成QR码
onMounted(() => {
  if (props.reservationId && props.token) {
    generateQRCode()
  }
})
</script>

<style scoped>
.qr-code-container {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 20px;
}

.qr-code-display {
  display: flex;
  flex-direction: column;
  align-items: center;
  max-width: 400px;
  width: 100%;
}

.qr-code-image {
  margin-bottom: 20px;
  padding: 20px;
  background: white;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.qr-code-image img {
  display: block;
  max-width: 100%;
  height: auto;
}

.qr-code-info {
  text-align: center;
  width: 100%;
}

.qr-code-info h3 {
  margin-bottom: 8px;
  color: #303133;
  font-size: 18px;
  font-weight: 600;
}

.qr-code-info p {
  margin-bottom: 16px;
  color: #606266;
  font-size: 14px;
}

.qr-code-details {
  margin-bottom: 16px;
  padding: 12px;
  background: #f5f7fa;
  border-radius: 6px;
  text-align: left;
}

.detail-item {
  display: flex;
  align-items: center;
  margin-bottom: 8px;
  font-size: 14px;
  color: #606266;
}

.detail-item:last-child {
  margin-bottom: 0;
}

.detail-item .el-icon {
  margin-right: 8px;
  color: #909399;
}

.expired-alert {
  margin-bottom: 16px;
}

.qr-type-selector {
  margin-bottom: 16px;
  padding: 12px;
  background: #f0f9ff;
  border-radius: 6px;
  border: 1px solid #e1f5fe;
}

.type-label {
  font-size: 14px;
  font-weight: 500;
  color: #303133;
  margin-bottom: 8px;
}

.type-tip {
  margin-top: 8px;
  margin-bottom: 0;
  font-size: 12px;
  color: #909399;
  line-height: 1.4;
}

.qr-code-actions {
  display: flex;
  gap: 12px;
  justify-content: center;
  flex-wrap: wrap;
}

.qr-code-loading,
.qr-code-error {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 40px 20px;
  color: #606266;
}

.loading-icon,
.error-icon {
  font-size: 48px;
  margin-bottom: 16px;
}

.loading-icon {
  color: #409eff;
  animation: rotate 2s linear infinite;
}

.error-icon {
  color: #f56c6c;
}

@keyframes rotate {
  from {
    transform: rotate(0deg);
  }
  to {
    transform: rotate(360deg);
  }
}

.qr-code-loading p,
.qr-code-error p {
  margin-bottom: 16px;
  font-size: 14px;
}
</style>