const app = getApp()

Page({
  data: {
    spaces: [],
    filteredSpaces: [],
    searchKeyword: '',
    currentFilter: 'all',
    loading: false
  },

  onLoad(options) {
    console.log('空间列表页面加载')
    wx.setNavigationBarTitle({
      title: '空间预约'
    })
    
    // 如果有类型参数，设置对应的筛选
    if (options.type) {
      this.setData({ currentFilter: options.type })
    }
    
    this.loadSpaces()
  },

  onShow() {
    // 页面显示时刷新数据
    this.loadSpaces()
  },

  onPullDownRefresh() {
    this.refreshSpaces().then(() => {
      wx.stopPullDownRefresh()
    })
  },

  // 加载空间数据
  loadSpaces() {
    this.setData({ loading: true })
    
    // 模拟API调用
    setTimeout(() => {
      const spaces = [
        {
          id: 1,
          name: '图书馆研讨室A',
          description: '安静的学习环境，适合小组讨论和学术研究',
          capacity: 8,
          location: '图书馆3楼',
          price: 0,
          available: true,
          rating: 4.8,
          type: 'library',
          image: '/images/library-room.jpg',
          features: ['投影仪', 'WiFi', '空调', '白板']
        },
        {
          id: 2,
          name: '多媒体教室B',
          description: '配备先进投影设备，适合演示和培训',
          capacity: 30,
          location: '教学楼2楼',
          price: 50,
          available: true,
          rating: 4.6,
          type: 'classroom',
          image: '/images/multimedia-room.jpg',
          features: ['大屏幕', '音响系统', '麦克风', '空调']
        },
        {
          id: 3,
          name: '会议室C',
          description: '商务会议室，配备视频会议设备',
          capacity: 12,
          location: '行政楼5楼',
          price: 80,
          available: false,
          rating: 4.9,
          type: 'meeting',
          image: '/images/meeting-room.jpg',
          features: ['视频会议', '投影仪', '咖啡机', '空调']
        },
        {
          id: 4,
          name: '计算机实验室D',
          description: '配备高性能电脑，适合编程和数据分析',
          capacity: 20,
          location: '信息楼1楼',
          price: 30,
          available: true,
          rating: 4.7,
          type: 'lab',
          image: '/images/computer-lab.jpg',
          features: ['高配电脑', '双显示器', '开发软件', '打印机']
        },
        {
          id: 5,
          name: '图书馆研讨室B',
          description: '小型研讨空间，适合4-6人小组学习',
          capacity: 6,
          location: '图书馆2楼',
          price: 0,
          available: true,
          rating: 4.5,
          type: 'library',
          image: '/images/study-room.jpg',
          features: ['安静环境', '白板', '插座', '书架']
        },
        {
          id: 6,
          name: '创新实验室',
          description: '创客空间，配备3D打印机和各种工具',
          capacity: 15,
          location: '创新楼3楼',
          price: 60,
          available: true,
          rating: 4.8,
          type: 'lab',
          image: '/images/innovation-lab.jpg',
          features: ['3D打印', '激光切割', '电子工具', '工作台']
        }
      ]
      
      this.setData({ 
        spaces,
        loading: false
      })
      
      this.filterSpaces()
    }, 800)
  },

  // 刷新空间数据
  refreshSpaces() {
    return new Promise((resolve) => {
      this.loadSpaces()
      setTimeout(resolve, 1000)
    })
  },

  // 搜索输入
  onSearchInput(e) {
    this.setData({ searchKeyword: e.detail.value })
    this.filterSpaces()
  },

  // 执行搜索
  performSearch() {
    this.filterSpaces()
    if (this.data.searchKeyword) {
      wx.showToast({
        title: `搜索"${this.data.searchKeyword}"`,
        icon: 'none'
      })
    }
  },

  // 切换筛选
  switchFilter(e) {
    const filter = e.currentTarget.dataset.filter
    this.setData({ currentFilter: filter })
    this.filterSpaces()
  },

  // 筛选空间
  filterSpaces() {
    const { spaces, searchKeyword, currentFilter } = this.data
    let filtered = [...spaces]
    
    // 按关键词搜索
    if (searchKeyword) {
      filtered = filtered.filter(space => 
        space.name.toLowerCase().includes(searchKeyword.toLowerCase()) ||
        space.description.toLowerCase().includes(searchKeyword.toLowerCase()) ||
        space.location.toLowerCase().includes(searchKeyword.toLowerCase())
      )
    }
    
    // 按类型筛选
    if (currentFilter !== 'all') {
      if (currentFilter === 'available') {
        filtered = filtered.filter(space => space.available)
      } else {
        filtered = filtered.filter(space => space.type === currentFilter)
      }
    }
    
    this.setData({ filteredSpaces: filtered })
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

    wx.navigateTo({
      url: `/pages/space-detail/space-detail?id=${space.id}`
    })
  },

  // 查看空间详情
  viewSpaceDetail(e) {
    const id = e.currentTarget.dataset.id
    wx.navigateTo({
      url: `/pages/space-detail/space-detail?id=${id}`
    })
  },

  // 预约空间
  reserveSpace(e) {
    const space = e.currentTarget.dataset.space
    
    if (!space.available) {
      wx.showToast({
        title: '该空间暂不可预约',
        icon: 'none'
      })
      return
    }

    wx.navigateTo({
      url: `/pages/reservation/reservation?spaceId=${space.id}`
    })
  },

  // 显示快速操作
  showQuickActions() {
    wx.showActionSheet({
      itemList: ['按价格排序', '按评分排序', '按容量排序', '只看免费空间'],
      success: (res) => {
        switch (res.tapIndex) {
          case 0:
            this.sortByPrice()
            break
          case 1:
            this.sortByRating()
            break
          case 2:
            this.sortByCapacity()
            break
          case 3:
            this.showFreeSpaces()
            break
        }
      }
    })
  },

  // 按价格排序
  sortByPrice() {
    const { filteredSpaces } = this.data
    const sorted = filteredSpaces.sort((a, b) => a.price - b.price)
    this.setData({ filteredSpaces: sorted })
    wx.showToast({
      title: '已按价格排序',
      icon: 'success'
    })
  },

  // 按评分排序
  sortByRating() {
    const { filteredSpaces } = this.data
    const sorted = filteredSpaces.sort((a, b) => b.rating - a.rating)
    this.setData({ filteredSpaces: sorted })
    wx.showToast({
      title: '已按评分排序',
      icon: 'success'
    })
  },

  // 按容量排序
  sortByCapacity() {
    const { filteredSpaces } = this.data
    const sorted = filteredSpaces.sort((a, b) => b.capacity - a.capacity)
    this.setData({ filteredSpaces: sorted })
    wx.showToast({
      title: '已按容量排序',
      icon: 'success'
    })
  },

  // 只显示免费空间
  showFreeSpaces() {
    const { spaces } = this.data
    const freeSpaces = spaces.filter(space => space.price === 0)
    this.setData({ 
      filteredSpaces: freeSpaces,
      currentFilter: 'free'
    })
    wx.showToast({
      title: '已筛选免费空间',
      icon: 'success'
    })
  }
})
