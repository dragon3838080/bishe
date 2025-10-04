// API接口配置 - 基于实际后端实现
const { get, post, put, del } = require('./request.js')

// 认证相关API
const auth = {
  // 用户登录
  login: (data) => post('/auth/login', data),

  // 用户注册
  register: (data) => post('/auth/register', data),

  // 检查用户名是否可用
  checkUsername: (username) => get('/auth/check-username', { username }),

  // 检查邮箱是否可用
  checkEmail: (email) => get('/auth/check-email', { email })
}

// 空间相关API
const spaces = {
  // 获取空间列表
  getList: (params) => get('/spaces', params),
  
  // 获取空间详情
  getDetail: (id) => get(`/spaces/${id}`),
  
  // 搜索空间
  search: (params) => get('/spaces/search', params),
  
  // 获取空间类型
  getTypes: () => get('/spaces/types'),
  
  // 获取空间特性
  getFeatures: () => get('/spaces/features'),
  
  // 检查空间可用性
  checkAvailability: (id, params) => get(`/spaces/${id}/availability`, params)
}

// 预约相关API
const reservations = {
  // 创建预约
  create: (data) => post('/reservations', data),
  
  // 获取预约列表
  getList: (params) => get('/reservations', params),
  
  // 获取我的预约
  getMyReservations: (params) => get('/reservations/my', params),
  
  // 获取预约详情
  getDetail: (id) => get(`/reservations/${id}`),
  
  // 更新预约
  update: (id, data) => put(`/reservations/${id}`, data),
  
  // 取消预约
  cancel: (id) => post(`/reservations/${id}/cancel`),
  
  // 确认预约
  confirm: (id) => post(`/reservations/${id}/confirm`)
}

// 签到相关API
const signin = {
  // 生成签到二维码
  generateQR: (reservationId) => post(`/signin/qr/${reservationId}`),
  
  // 扫码签到
  scanQR: (data) => post('/signin/scan', data),
  
  // 获取签到历史
  getHistory: (params) => get('/signin/history', params),
  
  // 验证签到
  verify: (data) => post('/signin/verify', data),
  
  // 签退
  signout: (reservationId) => post(`/signin/signout/${reservationId}`)
}

// 用户相关API
const users = {
  // 获取个人资料
  getProfile: () => get('/users/profile'),
  
  // 更新个人资料
  updateProfile: (data) => put('/users/profile', data),
  
  // 修改密码
  changePassword: (data) => post('/users/change-password', data),
  
  // 上传头像
  uploadAvatar: (filePath) => {
    const { upload } = require('./request.js')
    return upload('/users/avatar', filePath)
  }
}

// 统计相关API
const stats = {
  // 获取仪表盘数据
  getDashboard: () => get('/stats/dashboard'),
  
  // 获取使用统计
  getUsage: (params) => get('/stats/usage', params),
  
  // 获取热门空间
  getPopularSpaces: () => get('/stats/popular-spaces')
}

// 系统相关API
const system = {
  // 健康检查
  health: () => get('/system/health'),
  
  // 获取版本信息
  getVersion: () => get('/system/version'),
  
  // 获取系统公告
  getNotices: () => get('/system/notices')
}

module.exports = {
  auth,
  spaces,
  reservations,
  signin,
  users,
  stats,
  system
}
