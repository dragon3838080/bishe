Page({
  data: {
    serverStatus: true,
    currentTime: ''
  },

  onLoad() {
    console.log('首页加载')
    this.updateTime()
    
    // 每秒更新时间
    this.timeInterval = setInterval(() => {
      this.updateTime()
    }, 1000)
  },

  onUnload() {
    // 清除定时器
    if (this.timeInterval) {
      clearInterval(this.timeInterval)
    }
  },

  // 更新当前时间
  updateTime() {
    const now = new Date()
    const timeString = now.toLocaleString('zh-CN', {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      second: '2-digit'
    })
    
    this.setData({
      currentTime: timeString
    })
  },

  // 跳转到空间列表
  goToSpaces() {
    wx.navigateTo({
      url: '/pages/spaces/spaces'
    })
  },

  // 跳转到我的预约
  goToReservations() {
    wx.showToast({
      title: '功能开发中',
      icon: 'none'
    })
  },

  // 扫码签到
  goToScan() {
    wx.scanCode({
      success: (res) => {
        console.log('扫码结果:', res)
        wx.showModal({
          title: '扫码成功',
          content: `扫码内容: ${res.result}`,
          showCancel: false
        })
      },
      fail: (err) => {
        console.error('扫码失败:', err)
        wx.showToast({
          title: '扫码失败',
          icon: 'error'
        })
      }
    })
  },

  // 跳转到个人中心
  goToProfile() {
    wx.switchTab({
      url: '/pages/profile/profile'
    })
  },

  // 显示演示说明
  showDemo() {
    wx.showModal({
      title: '系统演示',
      content: '这是校园空间预约系统的微信小程序版本。\n\n主要功能包括：\n• 空间预约管理\n• 用户权限控制\n• 扫码签到功能\n• 数据统计分析\n\n适用于学校、图书馆、会议室等场所的预约管理。',
      showCancel: false,
      confirmText: '开始体验',
      success: (res) => {
        if (res.confirm) {
          this.goToSpaces()
        }
      }
    })
  }
})
