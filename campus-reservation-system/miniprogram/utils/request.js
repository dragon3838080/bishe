// API请求工具
const app = getApp()

/**
 * 封装wx.request
 * @param {Object} options 请求配置
 */
function request(options) {
  return new Promise((resolve, reject) => {
    const { url, method = 'GET', data = {}, header = {} } = options
    
    // 获取token
    const token = wx.getStorageSync('token')
    if (token) {
      header.Authorization = `Bearer ${token}`
    }
    
    // 设置默认header
    header['Content-Type'] = header['Content-Type'] || 'application/json'
    
    wx.request({
      url: `${app.globalData.baseUrl}${url}`,
      method,
      data,
      header,
      success: (res) => {
        const { statusCode, data: responseData } = res
        
        if (statusCode === 200) {
          // 请求成功
          if (responseData.code === 0) {
            resolve(responseData.data)
          } else {
            // 业务错误
            wx.showToast({
              title: responseData.message || '请求失败',
              icon: 'error'
            })
            reject(new Error(responseData.message || '请求失败'))
          }
        } else if (statusCode === 401) {
          // 未授权，清除token并跳转登录
          wx.removeStorageSync('token')
          wx.removeStorageSync('userInfo')
          app.globalData.isLogin = false
          app.globalData.userInfo = null
          
          wx.showToast({
            title: '请先登录',
            icon: 'error'
          })
          
          setTimeout(() => {
            wx.navigateTo({
              url: '/pages/login/login'
            })
          }, 1500)
          
          reject(new Error('未授权'))
        } else {
          // 其他HTTP错误
          wx.showToast({
            title: `请求失败 ${statusCode}`,
            icon: 'error'
          })
          reject(new Error(`HTTP ${statusCode}`))
        }
      },
      fail: (error) => {
        console.error('请求失败:', error)
        wx.showToast({
          title: '网络请求失败',
          icon: 'error'
        })
        reject(error)
      }
    })
  })
}

/**
 * GET请求
 */
function get(url, data = {}) {
  return request({
    url,
    method: 'GET',
    data
  })
}

/**
 * POST请求
 */
function post(url, data = {}) {
  return request({
    url,
    method: 'POST',
    data
  })
}

/**
 * PUT请求
 */
function put(url, data = {}) {
  return request({
    url,
    method: 'PUT',
    data
  })
}

/**
 * DELETE请求
 */
function del(url, data = {}) {
  return request({
    url,
    method: 'DELETE',
    data
  })
}

/**
 * 上传文件
 */
function upload(url, filePath, formData = {}) {
  return new Promise((resolve, reject) => {
    const token = wx.getStorageSync('token')
    const header = {}
    
    if (token) {
      header.Authorization = `Bearer ${token}`
    }
    
    wx.uploadFile({
      url: `${app.globalData.baseUrl}${url}`,
      filePath,
      name: 'file',
      formData,
      header,
      success: (res) => {
        try {
          const data = JSON.parse(res.data)
          if (data.code === 0) {
            resolve(data.data)
          } else {
            wx.showToast({
              title: data.message || '上传失败',
              icon: 'error'
            })
            reject(new Error(data.message || '上传失败'))
          }
        } catch (error) {
          wx.showToast({
            title: '上传失败',
            icon: 'error'
          })
          reject(error)
        }
      },
      fail: (error) => {
        console.error('上传失败:', error)
        wx.showToast({
          title: '上传失败',
          icon: 'error'
        })
        reject(error)
      }
    })
  })
}

module.exports = {
  request,
  get,
  post,
  put,
  del,
  upload
}
