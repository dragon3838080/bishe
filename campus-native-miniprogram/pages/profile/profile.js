Page({
  data: {
    isLogin: false,
    userInfo: {}
  },

  onLoad() {
    wx.setNavigationBarTitle({
      title: '个人中心'
    })
  },

  onShow() {
    this.checkLoginStatus()
  },

  checkLoginStatus() {
    const token = wx.getStorageSync('token')
    const userInfo = wx.getStorageSync('userInfo')
    
    this.setData({
      isLogin: !!token,
      userInfo: userInfo || {}
    })
  },

  goToReservations() {
    wx.showToast({
      title: '功能开发中',
      icon: 'none'
    })
  },

  goToSettings() {
    wx.showToast({
      title: '功能开发中',
      icon: 'none'
    })
  },

  showAbout() {
    wx.showModal({
      title: '关于系统',
      content: '校园空间预约系统 v1.0\n\n这是一个完整的校园空间预约管理系统，适用于学校、图书馆、会议室等场所的预约管理。\n\n开发者：毕业设计团队',
      showCancel: false,
      confirmText: '知道了'
    })
  },

  goToLogin() {
    wx.switchTab({
      url: '/pages/login/login'
    })
  },

  handleLogout() {
    wx.showModal({
      title: '确认退出',
      content: '您确定要退出登录吗？',
      success: (res) => {
        if (res.confirm) {
          wx.removeStorageSync('token')
          wx.removeStorageSync('userInfo')
          
          this.setData({
            isLogin: false,
            userInfo: {}
          })
          
          wx.showToast({
            title: '已退出登录',
            icon: 'success'
          })
        }
      }
    })
  }
})
