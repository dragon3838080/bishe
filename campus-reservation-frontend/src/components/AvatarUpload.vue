<template>
  <div class="avatar-upload-container">
    <!-- 当前头像显示 -->
    <div class="current-avatar" @click="showAvatarDialog = true">
      <el-avatar :size="avatarSize" :src="currentAvatar" class="avatar-display">
        <el-icon v-if="!currentAvatar"><User /></el-icon>
      </el-avatar>
      <div class="avatar-overlay">
        <el-icon><Camera /></el-icon>
        <span>点击更换</span>
      </div>
    </div>

    <!-- 头像选择对话框 -->
    <el-dialog
      v-model="showAvatarDialog"
      title="选择头像"
      fullscreen
      :before-close="handleClose"
      class="avatar-dialog"
    >
      <div class="fullscreen-content">
        <el-tabs v-model="activeTab" class="avatar-tabs">
          <!-- 默认头像选择 -->
          <el-tab-pane label="默认头像" name="default">
            <div class="default-avatars">
              <div class="avatar-category male-category">
                <h4>👨 男性头像</h4>
                <div class="avatar-grid">
                  <div
                    v-for="(avatar, index) in maleAvatars"
                    :key="`male-${index}`"
                    class="avatar-option"
                    :class="{ active: selectedAvatar === avatar }"
                    @click="selectAvatar(avatar)"
                  >
                    <div class="avatar-wrapper">
                      <el-avatar :size="80" :src="avatar" />
                      <div v-if="selectedAvatar === avatar" class="selected-indicator">
                        <el-icon><Check /></el-icon>
                      </div>
                    </div>
                    <div class="avatar-label">男性头像 {{ index + 1 }}</div>
                  </div>
                </div>
              </div>
              
              <div class="avatar-category female-category">
                <h4>👩 女性头像</h4>
                <div class="avatar-grid">
                  <div
                    v-for="(avatar, index) in femaleAvatars"
                    :key="`female-${index}`"
                    class="avatar-option"
                    :class="{ active: selectedAvatar === avatar }"
                    @click="selectAvatar(avatar)"
                  >
                    <div class="avatar-wrapper">
                      <el-avatar :size="80" :src="avatar" />
                      <div v-if="selectedAvatar === avatar" class="selected-indicator">
                        <el-icon><Check /></el-icon>
                      </div>
                    </div>
                    <div class="avatar-label">女性头像 {{ index + 1 }}</div>
                  </div>
                </div>
              </div>

              <div class="avatar-category general-category">
                <h4>🎭 通用头像</h4>
                <div class="avatar-grid">
                  <div
                    v-for="(avatar, index) in generalAvatars"
                    :key="`general-${index}`"
                    class="avatar-option"
                    :class="{ active: selectedAvatar === avatar }"
                    @click="selectAvatar(avatar)"
                  >
                    <div class="avatar-wrapper">
                      <el-avatar :size="80" :src="avatar" />
                      <div v-if="selectedAvatar === avatar" class="selected-indicator">
                        <el-icon><Check /></el-icon>
                      </div>
                    </div>
                    <div class="avatar-label">通用头像 {{ index + 1 }}</div>
                  </div>
                </div>
              </div>
            </div>
          </el-tab-pane>

          <!-- 本地上传 -->
          <el-tab-pane label="本地上传" name="upload">
            <div class="upload-section">
              <div class="upload-container">
                <el-upload
                  ref="uploadRef"
                  class="avatar-uploader"
                  action=""
                  :show-file-list="false"
                  :before-upload="beforeAvatarUpload"
                  :http-request="handleUpload"
                  accept="image/*"
                  drag
                >
                  <div class="upload-area">
                    <el-icon class="upload-icon"><Plus /></el-icon>
                    <div class="upload-text">
                      <p>点击或拖拽图片到此区域上传</p>
                      <p class="upload-hint">支持 JPG、PNG 格式，文件大小不超过 2MB</p>
                    </div>
                  </div>
                </el-upload>

                <!-- 图片预览和裁剪 -->
                <div v-if="uploadPreview" class="upload-preview">
                  <div class="preview-container">
                    <img ref="cropperImg" :src="uploadPreview" alt="预览图片" />
                  </div>
                  <div class="preview-actions">
                    <el-button size="large" @click="cancelUpload">取消</el-button>
                    <el-button size="large" type="primary" @click="confirmCrop" :loading="cropping">
                      确认裁剪
                    </el-button>
                  </div>
                </div>
              </div>
            </div>
          </el-tab-pane>
        </el-tabs>
      </div>

      <template #footer>
        <div class="fullscreen-footer">
          <el-button size="large" @click="handleClose">
            <el-icon><Close /></el-icon>
            取消
          </el-button>
          <el-button 
            size="large"
            type="primary" 
            @click="confirmAvatar" 
            :disabled="!selectedAvatar"
            :loading="saving"
          >
            <el-icon><Check /></el-icon>
            确定使用
          </el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup lang="ts">
import { ref, computed, onMounted, nextTick } from 'vue'
import { ElMessage } from 'element-plus'
import { User, Camera, Plus, Close, Check } from '@element-plus/icons-vue'

interface Props {
  modelValue?: string
  size?: number
  disabled?: boolean
}

interface Emits {
  (e: 'update:modelValue', value: string): void
  (e: 'change', value: string): void
}

const props = withDefaults(defineProps<Props>(), {
  size: 80,
  disabled: false
})

const emit = defineEmits<Emits>()

// 响应式数据
const showAvatarDialog = ref(false)
const activeTab = ref('default')
const selectedAvatar = ref('')
const uploadPreview = ref('')
const saving = ref(false)
const cropping = ref(false)
const uploadRef = ref()
const cropperImg = ref<HTMLImageElement>()

// 计算属性
const currentAvatar = computed(() => props.modelValue || '')
const avatarSize = computed(() => props.size)

// 默认头像数据
const maleAvatars = ref([
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiM0MDlFRkYiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTIiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yMCA2MEM2MCA2MCA2MCA1MiA0MCA1MkMyMCA1MiAyMCA2MCAyMCA2MFoiIGZpbGw9IndoaXRlIi8+Cjwvc3ZnPgo=',
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiM2N0MyM0EiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTIiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yMCA2MEM2MCA2MCA2MCA1MiA0MCA1MkMyMCA1MiAyMCA2MCAyMCA2MFoiIGZpbGw9IndoaXRlIi8+Cjwvc3ZnPgo=',
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiNGMzlDMTIiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTIiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yMCA2MEM2MCA2MCA2MCA1MiA0MCA1MkMyMCA1MiAyMCA2MCAyMCA2MFoiIGZpbGw9IndoaXRlIi8+Cjwvc3ZnPgo=',
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiMzNDQ5NUUiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTIiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yMCA2MEM2MCA2MCA2MCA1MiA0MCA1MkMyMCA1MiAyMCA2MCAyMCA2MFoiIGZpbGw9IndoaXRlIi8+Cjwvc3ZnPgo='
])

const femaleAvatars = ref([
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiNFNzRDM0MiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTAiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yNSA1OEM1NSA1OCA1NSA1MiA0MCA1MkMyNSA1MiAyNSA1OCAyNSA1OFoiIGZpbGw9IndoaXRlIi8+CjxjaXJjbGUgY3g9IjMwIiBjeT0iMjgiIHI9IjMiIGZpbGw9IndoaXRlIiBvcGFjaXR5PSIwLjciLz4KPGNpcmNsZSBjeD0iNTAiIGN5PSIyOCIgcj0iMyIgZmlsbD0id2hpdGUiIG9wYWNpdHk9IjAuNyIvPgo8L3N2Zz4K',
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiM5QjU5QjYiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTAiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yNSA1OEM1NSA1OCA1NSA1MiA0MCA1MkMyNSA1MiAyNSA1OCAyNSA1OFoiIGZpbGw9IndoaXRlIi8+CjxjaXJjbGUgY3g9IjMwIiBjeT0iMjgiIHI9IjMiIGZpbGw9IndoaXRlIiBvcGFjaXR5PSIwLjciLz4KPGNpcmNsZSBjeD0iNTAiIGN5PSIyOCIgcj0iMyIgZmlsbD0id2hpdGUiIG9wYWNpdHk9IjAuNyIvPgo8L3N2Zz4K',
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiNGRjk4QTgiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTAiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yNSA1OEM1NSA1OCA1NSA1MiA0MCA1MkMyNSA1MiAyNSA1OCAyNSA1OFoiIGZpbGw9IndoaXRlIi8+CjxjaXJjbGUgY3g9IjMwIiBjeT0iMjgiIHI9IjMiIGZpbGw9IndoaXRlIiBvcGFjaXR5PSIwLjciLz4KPGNpcmNsZSBjeD0iNTAiIGN5PSIyOCIgcj0iMyIgZmlsbD0id2hpdGUiIG9wYWNpdHk9IjAuNyIvPgo8L3N2Zz4K',
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiNBREQ4RTYiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTAiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yNSA1OEM1NSA1OCA1NSA1MiA0MCA1MkMyNSA1MiAyNSA1OCAyNSA1OFoiIGZpbGw9IndoaXRlIi8+CjxjaXJjbGUgY3g9IjMwIiBjeT0iMjgiIHI9IjMiIGZpbGw9IndoaXRlIiBvcGFjaXR5PSIwLjciLz4KPGNpcmNsZSBjeD0iNTAiIGN5PSIyOCIgcj0iMyIgZmlsbD0id2hpdGUiIG9wYWNpdHk9IjAuNyIvPgo8L3N2Zz4K'
])

const generalAvatars = ref([
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiM5MDkzOTkiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTIiIGZpbGw9IndoaXRlIi8+CjxwYXRoIGQ9Ik0yMCA2MEM2MCA2MCA2MCA1MiA0MCA1MkMyMCA1MiAyMCA2MCAyMCA2MFoiIGZpbGw9IndoaXRlIi8+Cjwvc3ZnPgo=',
  'data:image/svg+xml;base64,PHN2ZyB3aWR0aD0iODAiIGhlaWdodD0iODAiIHZpZXdCb3g9IjAgMCA4MCA4MCIgZmlsbD0ibm9uZSIgeG1sbnM9Imh0dHA6Ly93d3cudzMub3JnLzIwMDAvc3ZnIj4KPGNpcmNsZSBjeD0iNDAiIGN5PSI0MCIgcj0iNDAiIGZpbGw9IiNEQ0RGRTYiLz4KPGNpcmNsZSBjeD0iNDAiIGN5PSIzMiIgcj0iMTIiIGZpbGw9IiM2MDY0NkYiLz4KPHBhdGggZD0iTTIwIDYwQzYwIDYwIDYwIDUyIDQwIDUyQzIwIDUyIDIwIDYwIDIwIDYwWiIgZmlsbD0iIzYwNjQ2RiIvPgo8L3N2Zz4K'
])

// 选择头像
const selectAvatar = (avatar: string) => {
  selectedAvatar.value = avatar
  // 添加选择反馈
  ElMessage({
    message: '头像已选择',
    type: 'success',
    duration: 1000,
    showClose: false
  })
}

// 上传前验证
const beforeAvatarUpload = (file: File) => {
  const isImage = file.type.startsWith('image/')
  const isLt2M = file.size / 1024 / 1024 < 2

  if (!isImage) {
    ElMessage.error('只能上传图片文件!')
    return false
  }
  if (!isLt2M) {
    ElMessage.error('图片大小不能超过 2MB!')
    return false
  }

  return true
}

// 处理文件上传
const handleUpload = (options: any) => {
  const file = options.file
  const reader = new FileReader()
  
  reader.onload = (e) => {
    uploadPreview.value = e.target?.result as string
    activeTab.value = 'upload'
  }
  
  reader.readAsDataURL(file)
  return false // 阻止默认上传行为
}

// 取消上传
const cancelUpload = () => {
  uploadPreview.value = ''
  selectedAvatar.value = ''
}

// 确认裁剪
const confirmCrop = async () => {
  if (!uploadPreview.value) return
  
  try {
    cropping.value = true
    
    // 这里可以集成图片裁剪库，如 cropperjs
    // 暂时直接使用原图
    selectedAvatar.value = uploadPreview.value
    
    ElMessage.success('图片处理完成')
  } catch (error) {
    ElMessage.error('图片处理失败')
  } finally {
    cropping.value = false
  }
}

// 确认选择头像
const confirmAvatar = async () => {
  if (!selectedAvatar.value) return
  
  try {
    saving.value = true
    
    // 如果是上传的图片，需要先上传到服务器
    if (selectedAvatar.value.startsWith('data:image') && !selectedAvatar.value.includes('svg+xml')) {
      // 模拟上传到服务器
      await uploadToServer(selectedAvatar.value)
    }
    
    emit('update:modelValue', selectedAvatar.value)
    emit('change', selectedAvatar.value)
    
    ElMessage.success('头像更新成功')
    handleClose()
  } catch (error: any) {
    ElMessage.error(error.message || '头像更新失败')
  } finally {
    saving.value = false
  }
}

// 上传到服务器
const uploadToServer = async (dataUrl: string): Promise<string> => {
  // 将 base64 转换为 Blob
  const response = await fetch(dataUrl)
  const blob = await response.blob()
  
  // 创建 FormData
  const formData = new FormData()
  formData.append('avatar', blob, 'avatar.jpg')
  
  // 这里应该调用真实的上传 API
  // const uploadResponse = await axios.post('/api/user/avatar/upload', formData)
  // return uploadResponse.data.data.avatarUrl
  
  // 暂时返回原始数据
  return dataUrl
}

// 关闭对话框
const handleClose = () => {
  showAvatarDialog.value = false
  selectedAvatar.value = ''
  uploadPreview.value = ''
  activeTab.value = 'default'
}

// 组件挂载时初始化
onMounted(() => {
  // 可以在这里加载更多默认头像
})
</script>

<style scoped>
.avatar-upload-container {
  display: inline-block;
  position: relative;
}

.current-avatar {
  position: relative;
  cursor: pointer;
  display: inline-block;
  border-radius: 50%;
  overflow: hidden;
}

.current-avatar:hover .avatar-overlay {
  opacity: 1;
}

.avatar-display {
  transition: all 0.3s ease;
}

.avatar-overlay {
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: rgba(0, 0, 0, 0.6);
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  color: white;
  opacity: 0;
  transition: opacity 0.3s ease;
  border-radius: 50%;
}

.avatar-overlay span {
  font-size: 12px;
  margin-top: 4px;
}

/* 全屏对话框样式 */
:deep(.avatar-dialog) {
  background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
}

:deep(.avatar-dialog .el-dialog__header) {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  padding: 20px;
  border-radius: 0;
}

:deep(.avatar-dialog .el-dialog__title) {
  color: white;
  font-size: 24px;
  font-weight: 600;
}

:deep(.avatar-dialog .el-dialog__headerbtn) {
  top: 15px;
  right: 20px;
}

:deep(.avatar-dialog .el-dialog__headerbtn .el-dialog__close) {
  color: white;
  font-size: 20px;
}

:deep(.avatar-dialog .el-dialog__body) {
  padding: 0;
  background: transparent;
}

.fullscreen-content {
  height: calc(100vh - 140px);
  padding: 30px;
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(10px);
  border-radius: 20px;
  margin: 20px;
  overflow-y: auto;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.1);
}

.avatar-tabs {
  height: 100%;
}

:deep(.avatar-tabs .el-tabs__header) {
  margin: 0 0 30px 0;
  background: rgba(255, 255, 255, 0.8);
  border-radius: 12px;
  padding: 10px;
  backdrop-filter: blur(5px);
}

:deep(.avatar-tabs .el-tabs__nav-wrap) {
  background: transparent;
}

:deep(.avatar-tabs .el-tabs__nav) {
  border: none;
}

:deep(.avatar-tabs .el-tabs__item) {
  border: none;
  padding: 15px 30px;
  font-size: 16px;
  font-weight: 500;
  border-radius: 8px;
  margin: 0 5px;
  transition: all 0.3s ease;
}

:deep(.avatar-tabs .el-tabs__item:hover) {
  background: rgba(64, 158, 255, 0.1);
  color: #409eff;
}

:deep(.avatar-tabs .el-tabs__item.is-active) {
  background: linear-gradient(135deg, #409eff 0%, #36a3f7 100%);
  color: white;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
}

:deep(.avatar-tabs .el-tabs__active-bar) {
  display: none;
}

.avatar-tabs .el-tabs__content {
  height: calc(100% - 80px);
  overflow-y: auto;
}

.default-avatars {
  padding: 20px 0;
}

.avatar-category {
  margin-bottom: 40px;
}

.avatar-category h4 {
  margin: 0 0 20px 0;
  color: #333;
  font-size: 20px;
  font-weight: 600;
  padding: 15px 25px;
  background: linear-gradient(135deg, rgba(64, 158, 255, 0.1) 0%, rgba(102, 126, 234, 0.1) 100%);
  border-radius: 15px;
  border-left: 4px solid #409eff;
  display: flex;
  align-items: center;
  gap: 10px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.05);
}

.male-category h4 {
  border-left-color: #409eff;
  background: linear-gradient(135deg, rgba(64, 158, 255, 0.1) 0%, rgba(54, 163, 247, 0.1) 100%);
}

.female-category h4 {
  border-left-color: #f56c6c;
  background: linear-gradient(135deg, rgba(245, 108, 108, 0.1) 0%, rgba(255, 152, 168, 0.1) 100%);
}

.general-category h4 {
  border-left-color: #67c23a;
  background: linear-gradient(135deg, rgba(103, 194, 58, 0.1) 0%, rgba(132, 250, 176, 0.1) 100%);
}


.avatar-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
  gap: 20px;
  justify-content: center;
}

.avatar-option {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 20px;
  border: 3px solid transparent;
  border-radius: 20px;
  cursor: pointer;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(10px);
  min-height: 160px;
  position: relative;
  overflow: hidden;
}

.avatar-option::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(64, 158, 255, 0.1) 0%, rgba(102, 126, 234, 0.1) 100%);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.avatar-label {
  margin-top: 12px;
  font-size: 14px;
  color: #666;
  text-align: center;
  font-weight: 500;
  position: relative;
  z-index: 1;
}

.avatar-option:hover {
  border-color: #409eff;
  background: rgba(255, 255, 255, 0.95);
  transform: translateY(-4px);
  box-shadow: 0 8px 25px rgba(64, 158, 255, 0.2);
}

.avatar-option:hover::before {
  opacity: 1;
}

.avatar-option.active {
  border-color: #409eff;
  background: rgba(255, 255, 255, 0.95);
  transform: translateY(-4px);
  box-shadow: 0 12px 35px rgba(64, 158, 255, 0.3);
}

.avatar-option.active::before {
  opacity: 1;
}

.avatar-option.active .avatar-label {
  color: #409eff;
  font-weight: 600;
}

.avatar-wrapper {
  position: relative;
  display: inline-block;
}

.selected-indicator {
  position: absolute;
  top: -5px;
  right: -5px;
  width: 24px;
  height: 24px;
  background: #67c23a;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  color: white;
  font-size: 14px;
  font-weight: bold;
  box-shadow: 0 2px 8px rgba(103, 194, 58, 0.4);
  animation: checkmark-appear 0.3s cubic-bezier(0.4, 0, 0.2, 1);
}

@keyframes checkmark-appear {
  0% {
    transform: scale(0) rotate(-180deg);
    opacity: 0;
  }
  100% {
    transform: scale(1) rotate(0deg);
    opacity: 1;
  }
}

.upload-section {
  padding: 20px 0;
  height: 100%;
  display: flex;
  align-items: center;
  justify-content: center;
}

.upload-container {
  width: 100%;
  max-width: 600px;
  margin: 0 auto;
}

.avatar-uploader {
  width: 100%;
}

.upload-area {
  border: 3px dashed #d9d9d9;
  border-radius: 20px;
  padding: 80px 40px;
  text-align: center;
  transition: all 0.3s ease;
  cursor: pointer;
  background: rgba(255, 255, 255, 0.9);
  backdrop-filter: blur(10px);
  position: relative;
  overflow: hidden;
}

.upload-area::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(64, 158, 255, 0.05) 0%, rgba(102, 126, 234, 0.05) 100%);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.upload-area:hover {
  border-color: #409eff;
  transform: translateY(-2px);
  box-shadow: 0 8px 25px rgba(64, 158, 255, 0.2);
}

.upload-area:hover::before {
  opacity: 1;
}

.upload-icon {
  font-size: 72px;
  color: #409eff;
  margin-bottom: 20px;
  position: relative;
  z-index: 1;
  transition: all 0.3s ease;
}

.upload-area:hover .upload-icon {
  transform: scale(1.1);
}

.upload-text {
  position: relative;
  z-index: 1;
}

.upload-text p {
  margin: 12px 0;
  color: #606266;
  font-size: 16px;
  font-weight: 500;
}

.upload-hint {
  font-size: 14px;
  color: #909399;
}

.upload-preview {
  margin-top: 20px;
  text-align: center;
}

.preview-container {
  max-width: 300px;
  max-height: 300px;
  margin: 0 auto 20px;
  border: 1px solid #e4e7ed;
  border-radius: 8px;
  overflow: hidden;
}

.preview-container img {
  width: 100%;
  height: auto;
  display: block;
}

.preview-actions {
  display: flex;
  justify-content: center;
  gap: 10px;
}

.fullscreen-footer {
  display: flex;
  justify-content: center;
  gap: 30px;
  padding: 25px;
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(10px);
  border-top: 1px solid rgba(228, 231, 237, 0.6);
  position: relative;
}

.fullscreen-footer::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(64, 158, 255, 0.05) 0%, rgba(102, 126, 234, 0.05) 100%);
}

.fullscreen-footer .el-button {
  min-width: 140px;
  height: 50px;
  font-size: 16px;
  font-weight: 600;
  border-radius: 12px;
  position: relative;
  z-index: 1;
  transition: all 0.3s ease;
}

.fullscreen-footer .el-button:not(.el-button--primary) {
  background: rgba(255, 255, 255, 0.9);
  border: 2px solid #dcdfe6;
}

.fullscreen-footer .el-button:not(.el-button--primary):hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.fullscreen-footer .el-button--primary {
  background: linear-gradient(135deg, #409eff 0%, #36a3f7 100%);
  border: none;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
}

.fullscreen-footer .el-button--primary:hover {
  transform: translateY(-2px);
  box-shadow: 0 8px 20px rgba(64, 158, 255, 0.4);
}

/* 响应式设计 */
@media (max-width: 768px) {
  .fullscreen-content {
    margin: 10px;
    border-radius: 8px;
    height: calc(100vh - 80px);
  }
  
  .avatar-grid {
    grid-template-columns: repeat(auto-fill, minmax(100px, 1fr));
    gap: 15px;
  }
  
  .avatar-option {
    padding: 15px;
    min-height: 120px;
  }
  
  .upload-area {
    padding: 40px 20px;
  }
  
  .upload-icon {
    font-size: 48px;
  }
  
  .fullscreen-footer {
    padding: 15px;
  }
  
  .fullscreen-footer .el-button {
    min-width: 100px;
    height: 44px;
    font-size: 14px;
  }
}
</style>
