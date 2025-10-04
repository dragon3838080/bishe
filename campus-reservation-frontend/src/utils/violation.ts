// 自动化违约处理服务
import axios from 'axios'
import { ElMessage } from 'element-plus'
import dayjs from 'dayjs'

export class AutoViolationService {
  // 检查超时违约的预约
  static async checkOverdueReservations() {
    try {
      // 调用后端API检查超时预约
      const response = await axios.post('/api/admin/check-overdue')
      
      if (response.data.success) {
        const { processedCount, violationCount } = response.data.data
        console.log(`处理了 ${processedCount} 个预约，其中 ${violationCount} 个违约`)
        
        if (violationCount > 0) {
          ElMessage.success(`已处理 ${violationCount} 个违约预约`)
        }
        
        return response.data.data
      } else {
        throw new Error(response.data.message || '检查违约预约失败')
      }
    } catch (error) {
      console.error('检查违约预约失败:', error)
      throw error
    }
  }

  // 获取违约统计信息
  static async getViolationStats() {
    try {
      const response = await axios.get('/api/admin/violation-stats')
      
      if (response.data.success) {
        return response.data.data
      } else {
        throw new Error(response.data.message || '获取违约统计失败')
      }
    } catch (error) {
      console.error('获取违约统计失败:', error)
      throw error
    }
  }

  // 获取违约记录列表
  static async getViolationRecords(params: {
    page?: number
    size?: number
    startDate?: string
    endDate?: string
  } = {}) {
    try {
      const response = await axios.get('/api/admin/violation-records', { params })
      
      if (response.data.success) {
        return response.data.data
      } else {
        throw new Error(response.data.message || '获取违约记录失败')
      }
    } catch (error) {
      console.error('获取违约记录失败:', error)
      throw error
    }
  }

  // 手动处理违约预约
  static async processReservationViolation(reservationId: number) {
    try {
      const response = await axios.post(`/api/admin/reservations/${reservationId}/violation`)
      
      if (response.data.success) {
        ElMessage.success('违约处理成功')
        return response.data.data
      } else {
        throw new Error(response.data.message || '违约处理失败')
      }
    } catch (error) {
      console.error('违约处理失败:', error)
      throw error
    }
  }

  // 获取需要提醒的预约
  static async getReminderReservations() {
    try {
      const response = await axios.get('/api/admin/reminder-reservations')
      
      if (response.data.success) {
        return response.data.data
      } else {
        throw new Error(response.data.message || '获取提醒预约失败')
      }
    } catch (error) {
      console.error('获取提醒预约失败:', error)
      throw error
    }
  }

  // 发送预约提醒
  static async sendReservationReminder(reservationId: number) {
    try {
      const response = await axios.post(`/api/admin/reservations/${reservationId}/reminder`)
      
      if (response.data.success) {
        ElMessage.success('提醒发送成功')
        return response.data.data
      } else {
        throw new Error(response.data.message || '发送提醒失败')
      }
    } catch (error) {
      console.error('发送提醒失败:', error)
      throw error
    }
  }
}

// 定时任务管理器
export class TaskScheduler {
  private static intervalId: number | null = null
  private static isRunning = false

  // 启动定时任务
  static start() {
    if (this.isRunning) return
    
    this.isRunning = true
    console.log('定时任务已启动')
    
    // 每分钟检查一次违约预约
    this.intervalId = window.setInterval(async () => {
      try {
        await AutoViolationService.checkOverdueReservations()
      } catch (error) {
        console.error('定时检查违约预约失败:', error)
      }
    }, 60000) // 1分钟
  }

  // 停止定时任务
  static stop() {
    if (this.intervalId !== null) {
      window.clearInterval(this.intervalId)
      this.intervalId = null
      this.isRunning = false
      console.log('定时任务已停止')
    }
  }

  // 立即执行违约检查
  static async runNow() {
    try {
      const result = await AutoViolationService.checkOverdueReservations()
      return result
    } catch (error) {
      console.error('立即执行违约检查失败:', error)
      throw error
    }
  }
}

// 违约处理工具类
export class ViolationUtils {
  // 计算违约扣分
  static calculateDeduction(overdueMinutes: number): number {
    // 超时15分钟内扣1分，超过15分钟每15分钟扣1分
    if (overdueMinutes <= 0) return 0
    return Math.max(1, Math.ceil(overdueMinutes / 15))
  }

  // 判断是否严重违约
  static isSeriousViolation(overdueMinutes: number): boolean {
    // 超时30分钟以上为严重违约
    return overdueMinutes > 30
  }

  // 获取违约等级
  static getViolationLevel(overdueMinutes: number): 'minor' | 'moderate' | 'serious' {
    if (overdueMinutes <= 15) return 'minor'
    if (overdueMinutes <= 30) return 'moderate'
    return 'serious'
  }

  // 格式化超时时间
  static formatOverdueTime(overdueMinutes: number): string {
    if (overdueMinutes < 60) {
      return `${overdueMinutes}分钟`
    }
    
    const hours = Math.floor(overdueMinutes / 60)
    const minutes = overdueMinutes % 60
    
    if (minutes === 0) {
      return `${hours}小时`
    }
    
    return `${hours}小时${minutes}分钟`
  }

  // 获取违约原因描述
  static getViolationReason(overdueMinutes: number): string {
    const formattedTime = this.formatOverdueTime(overdueMinutes)
    return `预约开始时间已过${formattedTime}未签到`
  }
}