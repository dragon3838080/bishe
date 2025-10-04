<template>
  <div class="qr-scanner-container">
    <el-card class="scanner-card">
      <div class="scanner-header">
        <h3>扫描签到二维码</h3>
        <p>请将二维码对准扫描框进行签到</p>
      </div>
      
      <!-- 扫描器主体 -->
      <div class="scanner-body">
        <!-- QR码文件上传 -->
        <div class="upload-container">
          <el-upload
            class="qr-uploader"
            drag
            :auto-upload="false"
            :show-file-list="false"
            accept="image/*"
            :on-change="handleFileChange"
          >
            <el-icon class="el-icon--upload"><upload-filled /></el-icon>
            <div class="el-upload__text">
              将QR码图片拖到此处，或<em>点击上传</em>
            </div>
            <template #tip>
              <div class="el-upload__tip">
                支持 jpg/png/gif 格式的QR码图片
              </div>
            </template>
          </el-upload>

          <!-- 预览上传的图片 -->
          <div v-if="uploadedImage" class="image-preview">
            <img :src="uploadedImage" alt="QR码预览" />
            <el-button @click="clearImage" size="small" type="danger">清除图片</el-button>
          </div>

          <!-- 解析状态提示 -->
          <div v-if="processing" class="processing-tip">
            <el-icon class="is-loading"><Loading /></el-icon>
            <span>正在解析QR码...</span>
          </div>

          <!-- 手动输入按钮 -->
          <div class="manual-input-toggle">
            <el-button
              v-if="!showManualInput"
              @click="showManualInput = true"
              type="info"
              :icon="Edit"
              plain
            >
              手动输入
            </el-button>
            <el-button
              v-else
              @click="showManualInput = false"
              type="info"
              :icon="UploadFilled"
              plain
            >
              返回上传
            </el-button>
          </div>
        </div>

        <!-- 手动输入选项 -->
        <div v-if="showManualInput" class="manual-input">
          <el-divider>或</el-divider>
          <el-form :model="manualForm" @submit.prevent="handleManualSubmit">
            <el-form-item label="预约编号">
              <el-input
                v-model="manualForm.reservationId"
                placeholder="请输入预约编号"
                type="number"
              />
            </el-form-item>
            <el-form-item label="验证码">
              <el-input
                v-model="manualForm.token"
                placeholder="请输入验证码"
              />
            </el-form-item>
            <el-form-item>
              <el-button 
                type="primary" 
                @click="handleManualSubmit"
                :loading="processing"
              >
                手动签到
              </el-button>
            </el-form-item>
          </el-form>
        </div>
        
        <!-- 处理状态 -->
        <div v-if="processing" class="processing-status">
          <el-icon class="loading-icon"><Loading /></el-icon>
          <p>正在处理签到...</p>
        </div>
        
        <!-- 结果显示 -->
        <div v-if="result" class="scan-result">
          <div :class="['result-message', result.success ? 'success' : 'error']">
            <el-icon v-if="result.success"><SuccessFilled /></el-icon>
            <el-icon v-else><CircleCloseFilled /></el-icon>
            <span>{{ result.message }}</span>
          </div>
          
          <div v-if="result.success && result.details" class="result-details">
            <p><strong>空间:</strong> {{ result.details.spaceName }}</p>
            <p><strong>签到时间:</strong> {{ result.details.signInTime }}</p>
            <p v-if="result.details.creditScore"><strong>当前信誉分:</strong> {{ result.details.creditScore }}</p>
          </div>
        </div>
      </div>

    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, reactive } from 'vue'
import { ElMessage } from 'element-plus'
import {
  Edit,
  Loading,
  SuccessFilled,
  CircleCloseFilled,
  UploadFilled
} from '@element-plus/icons-vue'
import { QRCodeUtils } from '@/utils/qrcode'
import type { QRCodeData, QRVerificationResponse } from '@/types/qr'
import request from '@/utils/request'
import jsQR from 'jsqr'

interface ScanResult {
  success: boolean
  message: string
  details?: {
    spaceName?: string
    signInTime?: string
    creditScore?: number
  }
}

const emit = defineEmits<{
  scan: [qrData: QRCodeData]
  success: [result: QRVerificationResponse]
  error: [error: string]
}>()

// 响应式数据
const showManualInput = ref(false)
const processing = ref(false)
const result = ref<ScanResult | null>(null)
const uploadedImage = ref<string>('')

// 手动输入表单
const manualForm = reactive({
  reservationId: '',
  token: ''
})

// 检测到QR码
const onDetect = async (detectedCodes: any[]) => {
  if (processing.value || !detectedCodes.length) return

  const qrCode = detectedCodes[0]
  const rawValue = qrCode.rawValue

  console.log('检测到QR码:', rawValue)

  // 尝试多种解析方式
  let qrData: QRCodeData | null = null

  // 方式1: 尝试解析JSON格式
  try {
    const jsonData = JSON.parse(rawValue)
    if (jsonData.reservationId && jsonData.token) {
      qrData = {
        reservationId: jsonData.reservationId,
        userId: jsonData.userId || 0,
        spaceId: jsonData.spaceId || 0,
        token: jsonData.token,
        expiresAt: jsonData.expiresAt || new Date(Date.now() + 15 * 60 * 1000).toISOString()
      }
    }
  } catch (e) {
    console.log('不是JSON格式，尝试其他解析方式')
  }

  // 方式2: 尝试解析URL格式
  if (!qrData) {
    try {
      const url = new URL(rawValue)
      const params = new URLSearchParams(url.search)
      const reservationId = params.get('reservationId')
      const token = params.get('token')

      if (reservationId && token) {
        qrData = {
          reservationId: parseInt(reservationId),
          userId: 0,
          spaceId: 0,
          token: token,
          expiresAt: new Date(Date.now() + 15 * 60 * 1000).toISOString()
        }
      }
    } catch (e) {
      console.log('不是URL格式，尝试其他解析方式')
    }
  }

  // 方式3: 尝试解析简单文本格式 (reservationId:token)
  if (!qrData) {
    const parts = rawValue.split(':')
    if (parts.length >= 2) {
      const reservationId = parseInt(parts[0])
      const token = parts[1]

      if (!isNaN(reservationId) && token) {
        qrData = {
          reservationId: reservationId,
          userId: 0,
          spaceId: 0,
          token: token,
          expiresAt: new Date(Date.now() + 15 * 60 * 1000).toISOString()
        }
      }
    }
  }

  if (!qrData) {
    ElMessage.error('无效的二维码格式')
    return
  }

  // 检查是否过期
  if (QRCodeUtils.isQRCodeExpired(qrData.expiresAt)) {
    ElMessage.error('二维码已过期')
    return
  }

  // 处理签到
  await processSignIn(qrData)
}

// 处理签到
const processSignIn = async (qrData: QRCodeData) => {
  processing.value = true
  result.value = null

  try {
    emit('scan', qrData)

    // 调用签到API
    const response = await request.post('/reservations/checkin', {
      reservationId: qrData.reservationId,
      token: qrData.token,
      userId: qrData.userId,
      spaceId: qrData.spaceId
    })

    if (response.data.success) {
      const data = response.data.data
      result.value = {
        success: true,
        message: data.message || '签到成功！',
        details: {
          spaceName: data.spaceName,
          signInTime: data.checkInTime,
          creditScore: data.creditScore
        }
      }
      
      // 显示奖励信息
      if (data.creditRewarded && data.rewardPoints > 0) {
        ElMessage.success(`签到成功！获得 ${data.rewardPoints} 信誉分奖励`)
      } else {
        ElMessage.success('签到成功！')
      }
      
      emit('success', data)
      
      // 签到成功，清除状态
      // stopScanning() // 不再需要摄像头相关操作
    } else {
      throw new Error(response.data.message || '签到失败')
    }
  } catch (error: any) {
    const errorMessage = error.response?.data?.message || error.message || '签到失败'
    
    result.value = {
      success: false,
      message: errorMessage
    }
    
    emit('error', errorMessage)
    ElMessage.error(errorMessage)
  } finally {
    processing.value = false
  }
}



// 手动提交
const handleManualSubmit = async () => {
  if (!manualForm.reservationId || !manualForm.token) {
    ElMessage.error('请填写完整信息')
    return
  }

  const qrData: QRCodeData = {
    reservationId: parseInt(manualForm.reservationId),
    userId: 0, // 将由后端验证
    spaceId: 0, // 将由后端验证
    token: manualForm.token,
    expiresAt: new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString() // 假设24小时有效
  }

  await processSignIn(qrData)
}

// 重置扫描器
const resetScanner = () => {
  result.value = null
  processing.value = false
  manualForm.reservationId = ''
  manualForm.token = ''
  uploadedImage.value = ''
}

// 处理文件上传
const handleFileChange = (file: any) => {
  const fileObj = file.raw
  if (!fileObj) return

  // 创建文件预览
  const reader = new FileReader()
  reader.onload = (e) => {
    uploadedImage.value = e.target?.result as string
    // 解析QR码
    parseImageQRCode(uploadedImage.value)
  }
  reader.readAsDataURL(fileObj)
}

// 清除图片
const clearImage = () => {
  uploadedImage.value = ''
  result.value = null
}

// 解析图片中的QR码
const parseImageQRCode = (imageDataUrl: string) => {
  const img = new Image()
  img.onload = () => {
    const canvas = document.createElement('canvas')
    const ctx = canvas.getContext('2d')
    if (!ctx) return

    canvas.width = img.width
    canvas.height = img.height
    ctx.drawImage(img, 0, 0)

    const imageData = ctx.getImageData(0, 0, canvas.width, canvas.height)
    const code = jsQR(imageData.data, imageData.width, imageData.height)

    if (code) {
      console.log('从图片中解析到QR码:', code.data)
      processQRCodeData(code.data)
    } else {
      ElMessage.error('未能从图片中识别到QR码，请确保图片清晰且包含有效的QR码')
    }
  }
  img.src = imageDataUrl
}

// 处理QR码数据
const processQRCodeData = async (rawValue: string) => {
  // 解析QR码数据（使用之前的多格式解析逻辑）
  let qrData: QRCodeData | null = null

  // 方式1: 尝试解析JSON格式
  try {
    const jsonData = JSON.parse(rawValue)
    if (jsonData.reservationId && jsonData.token) {
      qrData = {
        reservationId: jsonData.reservationId,
        userId: jsonData.userId || 0,
        spaceId: jsonData.spaceId || 0,
        token: jsonData.token,
        expiresAt: jsonData.expiresAt || new Date(Date.now() + 15 * 60 * 1000).toISOString()
      }
    }
  } catch (e) {
    console.log('不是JSON格式，尝试其他解析方式')
  }

  // 方式2: 尝试解析URL格式
  if (!qrData) {
    try {
      const url = new URL(rawValue)
      const params = new URLSearchParams(url.search)
      const reservationId = params.get('reservationId')
      const token = params.get('token')

      if (reservationId && token) {
        qrData = {
          reservationId: parseInt(reservationId),
          userId: 0,
          spaceId: 0,
          token: token,
          expiresAt: new Date(Date.now() + 15 * 60 * 1000).toISOString()
        }
      }
    } catch (e) {
      console.log('不是URL格式，尝试其他解析方式')
    }
  }

  // 方式3: 尝试解析简单文本格式 (reservationId:token)
  if (!qrData) {
    const parts = rawValue.split(':')
    if (parts.length >= 2) {
      const reservationId = parseInt(parts[0])
      const token = parts[1]

      if (!isNaN(reservationId) && token) {
        qrData = {
          reservationId: reservationId,
          userId: 0,
          spaceId: 0,
          token: token,
          expiresAt: new Date(Date.now() + 15 * 60 * 1000).toISOString()
        }
      }
    }
  }

  if (!qrData) {
    ElMessage.error('无效的二维码格式')
    return
  }

  // 检查是否过期
  if (QRCodeUtils.isQRCodeExpired(qrData.expiresAt)) {
    ElMessage.error('二维码已过期')
    return
  }

  // 处理签到
  await processSignIn(qrData)
}
</script>

<style scoped>
.qr-scanner-container {
  max-width: 500px;
  margin: 0 auto;
}

.scanner-card {
  overflow: hidden;
}

.scanner-header {
  text-align: center;
  margin-bottom: 20px;
}

.scanner-header h3 {
  margin-bottom: 8px;
  color: #303133;
  font-size: 18px;
  font-weight: 600;
}

.scanner-header p {
  color: #606266;
  font-size: 14px;
}

.scanner-body {
  min-height: 200px;
}

.camera-container {
  position: relative;
  width: 100%;
  max-width: 400px;
  margin: 0 auto;
  border-radius: 8px;
  overflow: hidden;
}

.scanner-overlay {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  display: flex;
  flex-direction: column;
  justify-content: center;
  align-items: center;
  pointer-events: none;
}

.scanner-frame {
  width: 200px;
  height: 200px;
  border: 2px solid #409eff;
  border-radius: 8px;
  position: relative;
}

.scanner-frame::before,
.scanner-frame::after {
  content: '';
  position: absolute;
  width: 20px;
  height: 20px;
  border: 3px solid #409eff;
}

.scanner-frame::before {
  top: -3px;
  left: -3px;
  border-right: none;
  border-bottom: none;
}

.scanner-frame::after {
  bottom: -3px;
  right: -3px;
  border-left: none;
  border-top: none;
}

.scanner-tips {
  margin-top: 20px;
  padding: 8px 16px;
  background: rgba(0, 0, 0, 0.6);
  color: white;
  border-radius: 4px;
  font-size: 14px;
}

.manual-input {
  margin-top: 20px;
}

.processing-status {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 40px 20px;
  color: #606266;
}

.loading-icon {
  font-size: 48px;
  color: #409eff;
  margin-bottom: 16px;
  animation: rotate 2s linear infinite;
}

@keyframes rotate {
  from { transform: rotate(0deg); }
  to { transform: rotate(360deg); }
}

.scan-result {
  padding: 20px;
  text-align: center;
}

.result-message {
  display: flex;
  align-items: center;
  justify-content: center;
  margin-bottom: 16px;
  font-size: 16px;
  font-weight: 600;
}

.result-message.success {
  color: #67c23a;
}

.result-message.error {
  color: #f56c6c;
}

.result-message .el-icon {
  margin-right: 8px;
  font-size: 20px;
}

.result-details {
  text-align: left;
  background: #f5f7fa;
  padding: 16px;
  border-radius: 6px;
  margin-top: 16px;
}

.result-details p {
  margin-bottom: 8px;
  color: #606266;
  font-size: 14px;
}

.result-details p:last-child {
  margin-bottom: 0;
}

.scanner-actions {
  display: flex;
  gap: 12px;
  justify-content: center;
  flex-wrap: wrap;
  margin-top: 20px;
}

.upload-container {
  padding: 20px;
}

.qr-uploader {
  width: 100%;
}

.image-preview {
  margin-top: 20px;
  text-align: center;
}

.image-preview img {
  max-width: 300px;
  max-height: 300px;
  border: 1px solid #ddd;
  border-radius: 8px;
  margin-bottom: 10px;
}
</style>