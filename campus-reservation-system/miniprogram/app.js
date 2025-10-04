App({
  onLaunch() {
    console.log('校园预约系统启动')
    
    // 检查登录状态
    const token = wx.getStorageSync('token')
    if (token) {
      this.globalData.isLogin = true
      this.globalData.userInfo = wx.getStorageSync('userInfo')
    }
    
    // 检查系统更新
    this.checkForUpdate()
  },
  
  onShow() {
    console.log('应用显示')
  },
  
  onHide() {
    console.log('应用隐藏')
  },
  
  // 检查小程序更新
  checkForUpdate() {
    if (wx.canIUse('getUpdateManager')) {
      const updateManager = wx.getUpdateManager()
      
      updateManager.onCheckForUpdate((res) => {
        if (res.hasUpdate) {
          updateManager.onUpdateReady(() => {
            wx.showModal({
              title: '更新提示',
              content: '新版本已经准备好，是否重启应用？',
              success: (res) => {
                if (res.confirm) {
                  updateManager.applyUpdate()
                }
              }
            })
          })
        }
      })
    }
  },
  
  // 全局数据
  globalData: {
    isLogin: false,
    userInfo: null,
    baseUrl: 'http://localhost:8080/api',
    version: '1.0.0'
  },
  
  // 全局方法
  utils: {
    // 格式化时间
    formatTime(date) {
      const year = date.getFullYear()
      const month = date.getMonth() + 1
      const day = date.getDate()
      const hour = date.getHours()
      const minute = date.getMinutes()
      
      return `${year}-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')} ${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`
    },
    
    // 显示加载提示
    showLoading(title = '加载中...') {
      wx.showLoading({
        title,
        mask: true
      })
    },
    
    // 隐藏加载提示
    hideLoading() {
      wx.hideLoading()
    },
    
    // 显示成功提示
    showSuccess(title) {
      wx.showToast({
        title,
        icon: 'success',
        duration: 2000
      })
    },
    
    // 显示错误提示
    showError(title) {
      wx.showToast({
        title,
        icon: 'error',
        duration: 2000
      })
    }
  }
})
