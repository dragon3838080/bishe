App({
  onLaunch() {
    console.log('校园预约系统启动')
    
    // 检查登录状态
    const token = wx.getStorageSync('token')
    if (token) {
      this.globalData.isLogin = true
    }
  },
  
  onShow() {
    console.log('应用显示')
  },
  
  onHide() {
    console.log('应用隐藏')
  },
  
  globalData: {
    isLogin: false,
    userInfo: null,
    baseUrl: 'http://localhost:3000/api'
  }
})
