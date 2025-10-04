<template>
  <div class="static-qr-scanner">
    <el-card class="scanner-card">
      <div class="scanner-header">
        <h3>扫码签到</h3>
        <p>请扫描桌上的静态QR码进行签到</p>
      </div>
      
      <!-- 扫描器主体 -->
      <div class="scanner-body">
        <!-- 相机预览 -->
        <div v-if="showCamera" class="camera-container">
          <!-- QrcodeStream 临时禁用 -->
          <div class="camera-placeholder">
            <p>相机功能临时禁用</p>
          </div>
          <div class="scanner-overlay">
            <div class="scanner-frame">
              <div class="corner top-left"></div>
              <div class="corner top-right"></div>
              <div class="corner bottom-left"></div>
              <div class="corner bottom-right"></div>
            </div>
            <div class="scanner-tips">
              <p>将桌上的QR码对准扫描框</p>
              <p class="tip-small">确保QR码完全在框内</p>
            </div>
          </div>
        </div>
        
        <!-- 控制按钮 -->
        <div class="scanner-controls">
          <el-button 
            v-if="!showCamera"
            type="primary" 
            size="large"
            @click="startScanning"
            :loading="loading"
            :disabled="!canScan"
          >
            <el-icon><Camera /></el-icon>
            {{ buttonText }}
          </el-button>
          
          <el-button 
            v-if="showCamera"
            type="danger" 
            @click="stopScanning"
          >
            <el-icon><Close /></el-icon>
            停止扫描
          </el-button>
        </div>
        
        <!-- 状态提示 -->
        <div v-if="!canScan" class="status-tip">
          <el-alert
            title="无法签到"
            description="您当前没有待签到的预约，或者不在签到时间范围内"
            type="warning"
            :closable="false"
          />
        </div>
        
        <!-- 权限提示 -->
        <el-alert
          v-if="permissionDenied"
          title="需要摄像头权限"
          description="请允许访问摄像头以扫描QR码"
          type="error"
          :closable="false"
          class="permission-alert"
        />
        
        <!-- 错误提示 -->
        <el-alert
          v-if="errorMessage"
          :title="errorMessage"
          type="error"
          :closable="true"
          @close="errorMessage = ''"
          class="error-alert"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { ElMessage } from 'element-plus'
import { Camera, Close } from '@element-plus/icons-vue'
// import { QrcodeStream } from 'vue-qrcode-reader'

// 临时定义类型，避免导入问题
interface StaticQRData {
  spaceId: string
  spaceName: string
  location: string
  type: 'STATIC_SPACE_QR'
}

interface Props {
  // 是否可以扫描（用户必须有待签到的预约）
  canScan?: boolean
  // 按钮文本
  buttonText?: string
  // 是否显示手动输入选项
  showManualInput?: boolean
}

const props = withDefaults(defineProps<Props>(), {
  canScan: true,
  buttonText: '开始扫码签到',
  showManualInput: false
})

const emit = defineEmits<{
  // 扫描成功
  scanned: [qrData: StaticQRData]
  // 扫描错误
  error: [error: string]
  // 权限被拒绝
  permissionDenied: []
}>()

// 响应式数据
const showCamera = ref(false)
const loading = ref(false)
const permissionDenied = ref(false)
const errorMessage = ref('')

// 相机约束
const constraints = {
  video: {
    facingMode: { ideal: 'environment' }, // 优先使用后置摄像头，但允许前置
    width: { ideal: 1280, min: 640 },
    height: { ideal: 720, min: 480 }
  }
}

// 跟踪函数（用于绘制检测框）
const trackFunction = (detectedCodes: any[], ctx: CanvasRenderingContext2D) => {
  // 可以在这里绘制检测到的QR码边框
  detectedCodes.forEach(detectedCode => {
    const { boundingBox } = detectedCode
    ctx.strokeStyle = '#00ff00'
    ctx.lineWidth = 2
    ctx.strokeRect(
      boundingBox.x,
      boundingBox.y,
      boundingBox.width,
      boundingBox.height
    )
  })
}

// 开始扫描
const startScanning = () => {
  if (!props.canScan) {
    ElMessage.warning('请先确保您有待签到的预约')
    return
  }

  loading.value = true
  permissionDenied.value = false
  errorMessage.value = ''
  showCamera.value = true
}

// 停止扫描
const stopScanning = () => {
  showCamera.value = false
  loading.value = false
}

// 检测到QR码
const onDetect = (detectedCodes: any[]) => {
  if (detectedCodes.length === 0) return

  const qrContent = detectedCodes[0].rawValue
  console.log('检测到QR码:', qrContent)

  // 简单验证QR码格式
  try {
    const data = JSON.parse(qrContent) as StaticQRData
    if (!data.spaceId || !data.spaceName || data.type !== 'STATIC_SPACE_QR') {
      errorMessage.value = '无效的QR码，请扫描正确的空间签到码'
      return
    }

    // 停止扫描
    stopScanning()

    // 发送扫描结果
    emit('scanned', data)
    ElMessage.success(`扫描成功：${data.spaceName}`)
  } catch (error) {
    errorMessage.value = 'QR码数据解析失败'
    return
  }
}

// 相机准备就绪
const onCameraReady = () => {
  loading.value = false
  console.log('相机已准备就绪')
}

// 相机关闭
const onCameraOff = () => {
  console.log('相机已关闭')
}

// 扫描错误
const onError = (error: any) => {
  console.error('扫描错误:', error)
  loading.value = false
  
  if (error.name === 'NotAllowedError') {
    permissionDenied.value = true
    emit('permissionDenied')
    errorMessage.value = '摄像头权限被拒绝，请允许访问摄像头'
  } else if (error.name === 'NotFoundError') {
    errorMessage.value = '未找到摄像头设备'
  } else if (error.name === 'NotSupportedError') {
    errorMessage.value = '浏览器不支持摄像头功能'
  } else {
    errorMessage.value = '摄像头启动失败：' + error.message
  }
  
  emit('error', errorMessage.value)
}

// 组件卸载时清理资源
onUnmounted(() => {
  stopScanning()
})
</script>

<style scoped>
.static-qr-scanner {
  max-width: 500px;
  margin: 0 auto;
}

.scanner-card {
  border-radius: 12px;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.scanner-header {
  text-align: center;
  margin-bottom: 20px;
}

.scanner-header h3 {
  margin: 0 0 8px 0;
  color: #303133;
  font-size: 20px;
  font-weight: 600;
}

.scanner-header p {
  margin: 0;
  color: #606266;
  font-size: 14px;
}

.scanner-body {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 20px;
}

.camera-container {
  width: 100%;
  max-width: 400px;
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.scanner-overlay {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  height: 100%;
  background: rgba(0, 0, 0, 0.3);
}

.scanner-frame {
  position: relative;
  width: 200px;
  height: 200px;
  border: 2px solid transparent;
}

.corner {
  position: absolute;
  width: 20px;
  height: 20px;
  border: 3px solid #00ff00;
}

.corner.top-left {
  top: -2px;
  left: -2px;
  border-right: none;
  border-bottom: none;
}

.corner.top-right {
  top: -2px;
  right: -2px;
  border-left: none;
  border-bottom: none;
}

.corner.bottom-left {
  bottom: -2px;
  left: -2px;
  border-right: none;
  border-top: none;
}

.corner.bottom-right {
  bottom: -2px;
  right: -2px;
  border-left: none;
  border-top: none;
}

.scanner-tips {
  margin-top: 20px;
  text-align: center;
  color: white;
}

.scanner-tips p {
  margin: 4px 0;
  font-size: 16px;
  text-shadow: 1px 1px 2px rgba(0, 0, 0, 0.5);
}

.tip-small {
  font-size: 14px !important;
  opacity: 0.9;
}

.scanner-controls {
  display: flex;
  justify-content: center;
  gap: 12px;
}

.status-tip,
.permission-alert,
.error-alert {
  width: 100%;
  max-width: 400px;
}
</style>
