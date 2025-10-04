const app = getApp()
const api = require('../../utils/api.js')

Page({
  data: {
    greeting: '',
    userInfo: {},
    currentTime: '',
    serverStatus: true,
    onlineUsers: 0,
    weather: null,
    stats: {
      totalSpaces: 0,
      availableSpaces: 0,
      myReservations: 0,
      todaySignins: 0
    },
    recentReservations: [],
    notices: []
  },

  onLoad() {
    console.log('首页加载')
    this.initPage()
  },

  onShow() {
    this.refreshData()
  },

  onPullDownRefresh() {
    this.refreshData().then(() => {
      wx.stopPullDownRefresh()
    })
  },

  onUnload() {
    // 清除定时器
    if (this.timeInterval) {
      clearInterval(this.timeInterval)
    }
  },

  // 初始化页面
  initPage() {
    this.setGreeting()
    this.updateTime()
    this.loadUserInfo()
    this.loadStats()
    this.loadRecentReservations()
    this.loadNotices()
    this.loadWeather()
    
    // 每秒更新时间
    this.timeInterval = setInterval(() => {
      this.updateTime()
    }, 1000)
  },

  // 刷新数据
  async refreshData() {
    try {
      await Promise.all([
        this.loadStats(),
        this.loadRecentReservations(),
        this.loadNotices(),
        this.checkServerStatus()
      ])
      app.utils.showSuccess('数据已更新')
    } catch (error) {
      console.error('刷新数据失败:', error)
      app.utils.showError('刷新失败')
    }
  },

  // 设置问候语
  setGreeting() {
    const hour = new Date().getHours()
    let greeting = ''
    
    if (hour < 6) {
      greeting = '夜深了'
    } else if (hour < 9) {
      greeting = '早上好'
    } else if (hour < 12) {
      greeting = '上午好'
    } else if (hour < 14) {
      greeting = '中午好'
    } else if (hour < 18) {
      greeting = '下午好'
    } else if (hour < 22) {
      greeting = '晚上好'
    } else {
      greeting = '夜深了'
    }
    
    this.setData({ greeting })
  },

  // 更新当前时间
  updateTime() {
    const now = new Date()
    const timeString = app.utils.formatTime(now)
    this.setData({ currentTime: timeString })
  },

  // 加载用户信息
  loadUserInfo() {
    const userInfo = app.globalData.userInfo || wx.getStorageSync('userInfo')
    this.setData({ userInfo: userInfo || {} })
  },

  // 加载统计数据
  async loadStats() {
    try {
      // 尝试调用真实API
      const dashboardData = await api.stats.getDashboard()
      this.setData({
        stats: dashboardData.stats || {
          totalSpaces: 24,
          availableSpaces: 18,
          myReservations: 3,
          todaySignins: 12
        },
        onlineUsers: dashboardData.onlineUsers || Math.floor(Math.random() * 50) + 20
      })
    } catch (error) {
      console.log('API调用失败，使用模拟数据:', error)
      // 使用模拟数据
      const stats = {
        totalSpaces: 24,
        availableSpaces: 18,
        myReservations: 3,
        todaySignins: 12
      }

      this.setData({
        stats,
        onlineUsers: Math.floor(Math.random() * 50) + 20
      })
    }
  },

  // 加载最近预约
  loadRecentReservations() {
    return new Promise((resolve) => {
      setTimeout(() => {
        const reservations = [
          {
            id: 1,
            spaceName: '图书馆研讨室A',
            reservationTime: '今天 14:00-16:00',
            status: 'confirmed',
            statusText: '已确认',
            statusClass: 'status-success'
          },
          {
            id: 2,
            spaceName: '多媒体教室B',
            reservationTime: '明天 09:00-11:00',
            status: 'pending',
            statusText: '待确认',
            statusClass: 'status-warning'
          }
        ]
        
        this.setData({ recentReservations: reservations })
        resolve()
      }, 300)
    })
  },

  // 加载系统公告
  loadNotices() {
    return new Promise((resolve) => {
      setTimeout(() => {
        const notices = [
          {
            id: 1,
            title: '系统维护通知',
            publishTime: '2025-01-15',
            content: '系统将于本周末进行维护升级...'
          },
          {
            id: 2,
            title: '新增空间开放',
            publishTime: '2025-01-10',
            content: '新的实验室空间已开放预约...'
          }
        ]
        
        this.setData({ notices })
        resolve()
      }, 400)
    })
  },

  // 加载天气信息
  loadWeather() {
    // 模拟天气数据
    const weather = {
      city: '北京',
      temperature: 15,
      description: '晴朗'
    }
    
    this.setData({ weather })
  },

  // 检查服务器状态
  checkServerStatus() {
    return new Promise((resolve) => {
      // 模拟服务器状态检查
      setTimeout(() => {
        this.setData({ serverStatus: true })
        resolve()
      }, 200)
    })
  },

  // 跳转到空间列表
  goToSpaces() {
    wx.switchTab({
      url: '/pages/spaces/spaces'
    })
  },

  // 跳转到我的预约
  goToMyReservations() {
    wx.switchTab({
      url: '/pages/my-reservations/my-reservations'
    })
  },

  // 跳转到扫码页面
  goToQRScan() {
    wx.navigateTo({
      url: '/pages/qr-scan/qr-scan'
    })
  },

  // 跳转到个人中心
  goToProfile() {
    wx.switchTab({
      url: '/pages/profile/profile'
    })
  },

  // 跳转到预约详情
  goToReservationDetail(e) {
    const id = e.currentTarget.dataset.id
    wx.navigateTo({
      url: `/pages/reservation-detail/reservation-detail?id=${id}`
    })
  },

  // 显示公告详情
  showNoticeDetail(e) {
    const notice = e.currentTarget.dataset.notice
    wx.showModal({
      title: notice.title,
      content: notice.content,
      showCancel: false,
      confirmText: '知道了'
    })
  },

  // 快速预约
  quickReservation() {
    wx.showActionSheet({
      itemList: ['图书馆研讨室', '多媒体教室', '实验室', '会议室'],
      success: (res) => {
        const spaceTypes = ['library', 'multimedia', 'lab', 'meeting']
        const selectedType = spaceTypes[res.tapIndex]
        
        wx.navigateTo({
          url: `/pages/spaces/spaces?type=${selectedType}`
        })
      }
    })
  }
})
