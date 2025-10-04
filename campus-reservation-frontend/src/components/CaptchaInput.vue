<template>
  <div class="captcha-container">
    <div class="captcha-input-group">
      <el-input
        v-model="inputValue"
        :placeholder="placeholder"
        :size="size"
        :disabled="disabled"
        @input="handleInput"
        @keyup.enter="$emit('enter')"
        style="flex: 1; margin-right: 12px;"
      />
      <div class="captcha-display" @click="refreshCaptcha">
        <canvas ref="captchaCanvas" :width="canvasWidth" :height="canvasHeight"></canvas>
        <div class="refresh-hint">点击刷新</div>
      </div>
    </div>
    <div v-if="showError && errorMessage" class="captcha-error">
      {{ errorMessage }}
    </div>
  </div>
</template>

<script setup lang="ts">
import { ref, onMounted, watch } from 'vue'

interface Props {
  modelValue?: string
  placeholder?: string
  size?: 'large' | 'default' | 'small'
  disabled?: boolean
  length?: number
  canvasWidth?: number
  canvasHeight?: number
  showError?: boolean
  errorMessage?: string
}

interface Emits {
  (e: 'update:modelValue', value: string): void
  (e: 'enter'): void
  (e: 'captcha-change', captcha: string): void
}

const props = withDefaults(defineProps<Props>(), {
  placeholder: '请输入验证码',
  size: 'large',
  disabled: false,
  length: 4,
  canvasWidth: 120,
  canvasHeight: 40,
  showError: false,
  errorMessage: ''
})

const emit = defineEmits<Emits>()

const inputValue = ref('')
const captchaCanvas = ref<HTMLCanvasElement>()
const currentCaptcha = ref('')

// 生成随机验证码
const generateCaptcha = (): string => {
  const chars = 'ABCDEFGHJKMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789'
  let result = ''
  for (let i = 0; i < props.length; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length))
  }
  return result
}

// 绘制验证码到画布
const drawCaptcha = (captcha: string) => {
  const canvas = captchaCanvas.value
  if (!canvas) return

  const ctx = canvas.getContext('2d')
  if (!ctx) return

  // 清空画布
  ctx.clearRect(0, 0, canvas.width, canvas.height)

  // 设置背景
  const gradient = ctx.createLinearGradient(0, 0, canvas.width, canvas.height)
  gradient.addColorStop(0, '#f8f9fa')
  gradient.addColorStop(1, '#e9ecef')
  ctx.fillStyle = gradient
  ctx.fillRect(0, 0, canvas.width, canvas.height)

  // 添加噪点
  for (let i = 0; i < 30; i++) {
    ctx.fillStyle = `rgba(${Math.floor(Math.random() * 255)}, ${Math.floor(Math.random() * 255)}, ${Math.floor(Math.random() * 255)}, 0.1)`
    ctx.fillRect(Math.random() * canvas.width, Math.random() * canvas.height, 2, 2)
  }

  // 绘制干扰线
  for (let i = 0; i < 3; i++) {
    ctx.strokeStyle = `rgba(${Math.floor(Math.random() * 255)}, ${Math.floor(Math.random() * 255)}, ${Math.floor(Math.random() * 255)}, 0.3)`
    ctx.lineWidth = 1
    ctx.beginPath()
    ctx.moveTo(Math.random() * canvas.width, Math.random() * canvas.height)
    ctx.lineTo(Math.random() * canvas.width, Math.random() * canvas.height)
    ctx.stroke()
  }

  // 绘制验证码文字
  const fontSize = 24
  ctx.font = `bold ${fontSize}px Arial`
  ctx.textAlign = 'center'
  ctx.textBaseline = 'middle'

  const charWidth = canvas.width / captcha.length
  for (let i = 0; i < captcha.length; i++) {
    const char = captcha[i]
    const x = charWidth * i + charWidth / 2
    const y = canvas.height / 2 + (Math.random() - 0.5) * 8 // 随机垂直偏移

    // 随机颜色
    const colors = ['#e74c3c', '#3498db', '#2ecc71', '#f39c12', '#9b59b6', '#34495e']
    ctx.fillStyle = colors[Math.floor(Math.random() * colors.length)]

    // 随机旋转
    const angle = (Math.random() - 0.5) * 0.4
    ctx.save()
    ctx.translate(x, y)
    ctx.rotate(angle)
    ctx.fillText(char, 0, 0)
    ctx.restore()
  }
}

// 刷新验证码
const refreshCaptcha = () => {
  const newCaptcha = generateCaptcha()
  currentCaptcha.value = newCaptcha
  drawCaptcha(newCaptcha)
  emit('captcha-change', newCaptcha)
}

// 验证输入的验证码
const validateCaptcha = (input: string): boolean => {
  return input.toLowerCase() === currentCaptcha.value.toLowerCase()
}

// 处理输入
const handleInput = (value: string) => {
  inputValue.value = value
  emit('update:modelValue', value)
}

// 监听modelValue变化
watch(() => props.modelValue, (newValue) => {
  if (newValue !== inputValue.value) {
    inputValue.value = newValue || ''
  }
})

// 暴露验证方法
defineExpose({
  validateCaptcha,
  refreshCaptcha,
  getCurrentCaptcha: () => currentCaptcha.value
})

// 组件挂载时生成验证码
onMounted(() => {
  refreshCaptcha()
})
</script>

<style scoped>
.captcha-container {
  width: 100%;
}

.captcha-input-group {
  display: flex;
  align-items: center;
  width: 100%;
}

.captcha-display {
  position: relative;
  cursor: pointer;
  border: 1px solid #dcdfe6;
  border-radius: 6px;
  overflow: hidden;
  transition: all 0.3s ease;
  background: white;
}

.captcha-display:hover {
  border-color: #409eff;
  box-shadow: 0 0 0 2px rgba(64, 158, 255, 0.1);
}

.captcha-display canvas {
  display: block;
  background: transparent;
}

.refresh-hint {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  background: rgba(0, 0, 0, 0.7);
  color: white;
  text-align: center;
  font-size: 10px;
  padding: 1px 0;
  opacity: 0;
  transition: opacity 0.3s ease;
}

.captcha-display:hover .refresh-hint {
  opacity: 1;
}

.captcha-error {
  color: #f56c6c;
  font-size: 12px;
  margin-top: 4px;
  line-height: 1;
}
</style>
