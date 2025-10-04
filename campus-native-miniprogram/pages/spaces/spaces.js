Page({
  data: {
    spaces: [
      {
        id: 1,
        name: '图书馆研讨室A',
        description: '安静的学习环境，适合小组讨论',
        capacity: 8,
        available: true
      },
      {
        id: 2,
        name: '多媒体教室B',
        description: '配备投影设备，适合演示和培训',
        capacity: 30,
        available: true
      },
      {
        id: 3,
        name: '会议室C',
        description: '商务会议室，配备视频会议设备',
        capacity: 12,
        available: false
      },
      {
        id: 4,
        name: '实验室D',
        description: '计算机实验室，配备高性能电脑',
        capacity: 20,
        available: true
      }
    ]
  },

  onLoad() {
    console.log('空间列表页面加载')
    wx.setNavigationBarTitle({
      title: '空间预约'
    })
  },

  // 选择空间
  selectSpace(e) {
    const space = e.currentTarget.dataset.space
    
    if (!space.available) {
      wx.showToast({
        title: '该空间暂不可预约',
        icon: 'none'
      })
      return
    }

    wx.showModal({
      title: '预约确认',
      content: `您要预约 ${space.name} 吗？\n\n${space.description}\n容量：${space.capacity}人`,
      confirmText: '确认预约',
      cancelText: '取消',
      success: (res) => {
        if (res.confirm) {
          this.makeReservation(space)
        }
      }
    })
  },

  // 创建预约
  makeReservation(space) {
    wx.showLoading({
      title: '预约中...'
    })

    // 模拟API调用
    setTimeout(() => {
      wx.hideLoading()
      
      wx.showModal({
        title: '预约成功',
        content: `您已成功预约 ${space.name}！\n\n预约时间：${new Date().toLocaleString()}\n请按时到达使用。`,
        showCancel: false,
        confirmText: '知道了',
        success: () => {
          // 可以跳转到预约详情页面
          wx.navigateBack()
        }
      })
    }, 1500)
  }
})
