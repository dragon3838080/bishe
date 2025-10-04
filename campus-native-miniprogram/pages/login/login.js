Page({
  data: {
    username: '',
    password: ''
  },

  onLoad() {
    wx.setNavigationBarTitle({
      title: '登录'
    })
  },

  onUsernameInput(e) {
    this.setData({
      username: e.detail.value
    })
  },

  onPasswordInput(e) {
    this.setData({
      password: e.detail.value
    })
  },

  handleLogin() {
    const { username, password } = this.data
    
    if (!username || !password) {
      wx.showToast({
        title: '请输入用户名和密码',
        icon: 'none'
      })
      return
    }

    wx.showLoading({
      title: '登录中...'
    })

    // 模拟登录
    setTimeout(() => {
      wx.hideLoading()
      
      if (username === 'admin' && password === '123456') {
        wx.setStorageSync('token', 'demo_token_123')
        wx.setStorageSync('userInfo', {
          username: 'admin',
          name: '管理员',
          role: 'admin'
        })
        
        wx.showToast({
          title: '登录成功',
          icon: 'success'
        })
        
        setTimeout(() => {
          wx.switchTab({
            url: '/pages/index/index'
          })
        }, 1500)
      } else {
        wx.showToast({
          title: '用户名或密码错误',
          icon: 'error'
        })
      }
    }, 1000)
  }
})
