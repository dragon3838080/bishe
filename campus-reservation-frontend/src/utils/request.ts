import axios from 'axios'
import { ElMessage } from 'element-plus'

// 创建axios实例
const request = axios.create({
  baseURL: '/api', // 这会被vite代理到 http://localhost:8888/campus/v1/api
  timeout: 15000, // 增加超时时间
  headers: {
    'Content-Type': 'application/json'
  },
  withCredentials: true // 允许携带凭证
})

// 请求拦截器
request.interceptors.request.use(
  (config) => {
    // 从localStorage获取token（使用正确的key）
    const token = localStorage.getItem('access_token')
    if (token) {
      config.headers.Authorization = `Bearer ${token}`
    }
    
    console.log('🚀 发送请求:', config.method?.toUpperCase(), config.url, {
      headers: config.headers,
      data: config.data
    })
    
    return config
  },
  (error) => {
    console.error('❌ 请求拦截器错误:', error)
    return Promise.reject(error)
  }
)

// 响应拦截器
request.interceptors.response.use(
  (response) => {
    console.log('✅ 收到响应:', response.status, response.config.url, response.data)
    return response
  },
  (error) => {
    console.error('❌ 响应错误:', error.response?.status, error.response?.data, error.config?.url)
    
    if (error.response?.status === 401 || error.response?.status === 403) {
      ElMessage.error('认证失败，请重新登录')
      localStorage.removeItem('access_token')
      localStorage.removeItem('user_info')
      // 可以在这里跳转到登录页
    } else if (error.response?.status >= 500) {
      ElMessage.error('服务器错误，请稍后重试')
    }
    
    return Promise.reject(error)
  }
)

export default request
