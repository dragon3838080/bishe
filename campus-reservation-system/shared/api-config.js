/**
 * 多端共享API配置
 * 支持微信小程序、React Native、Web端
 */

// 环境配置
const ENV = {
  DEVELOPMENT: 'development',
  PRODUCTION: 'production',
  TEST: 'test'
}

// 当前环境
const CURRENT_ENV = ENV.DEVELOPMENT

// API基础配置
const API_CONFIG = {
  [ENV.DEVELOPMENT]: {
    BASE_URL: 'http://localhost:8080/api',
    TIMEOUT: 10000,
    WS_URL: 'ws://localhost:8080/ws'
  },
  [ENV.PRODUCTION]: {
    BASE_URL: 'https://api.campus-reservation.com/api',
    TIMEOUT: 15000,
    WS_URL: 'wss://api.campus-reservation.com/ws'
  },
  [ENV.TEST]: {
    BASE_URL: 'http://test.campus-reservation.com/api',
    TIMEOUT: 10000,
    WS_URL: 'ws://test.campus-reservation.com/ws'
  }
}

// 获取当前环境配置
export const getApiConfig = () => API_CONFIG[CURRENT_ENV]

// API端点定义
export const API_ENDPOINTS = {
  // 认证相关
  AUTH: {
    LOGIN: '/auth/login',
    REGISTER: '/auth/register',
    REFRESH: '/auth/refresh',
    LOGOUT: '/auth/logout',
    USER_INFO: '/auth/user-info'
  },
  
  // 空间管理
  SPACES: {
    LIST: '/spaces',
    DETAIL: '/spaces/{id}',
    SEARCH: '/spaces/search',
    TYPES: '/spaces/types',
    FEATURES: '/spaces/features'
  },
  
  // 预约管理
  RESERVATIONS: {
    CREATE: '/reservations',
    LIST: '/reservations',
    DETAIL: '/reservations/{id}',
    UPDATE: '/reservations/{id}',
    CANCEL: '/reservations/{id}/cancel',
    MY_RESERVATIONS: '/reservations/my'
  },
  
  // 签到管理
  SIGNIN: {
    GENERATE_QR: '/signin/qr/{reservationId}',
    SCAN_QR: '/signin/scan',
    HISTORY: '/signin/history',
    VERIFY: '/signin/verify'
  },
  
  // 用户管理
  USERS: {
    PROFILE: '/users/profile',
    UPDATE_PROFILE: '/users/profile',
    CHANGE_PASSWORD: '/users/change-password',
    AVATAR: '/users/avatar'
  },
  
  // 统计数据
  STATS: {
    DASHBOARD: '/stats/dashboard',
    USAGE: '/stats/usage',
    POPULAR_SPACES: '/stats/popular-spaces'
  },
  
  // 系统管理
  SYSTEM: {
    HEALTH: '/system/health',
    VERSION: '/system/version',
    NOTICES: '/system/notices'
  }
}

// HTTP状态码
export const HTTP_STATUS = {
  OK: 200,
  CREATED: 201,
  NO_CONTENT: 204,
  BAD_REQUEST: 400,
  UNAUTHORIZED: 401,
  FORBIDDEN: 403,
  NOT_FOUND: 404,
  CONFLICT: 409,
  INTERNAL_SERVER_ERROR: 500
}

// 业务状态码
export const BUSINESS_CODE = {
  SUCCESS: 0,
  PARAM_ERROR: 1001,
  AUTH_ERROR: 1002,
  PERMISSION_ERROR: 1003,
  RESOURCE_NOT_FOUND: 1004,
  BUSINESS_ERROR: 2001,
  SYSTEM_ERROR: 9999
}

// 错误消息
export const ERROR_MESSAGES = {
  NETWORK_ERROR: '网络连接失败，请检查网络设置',
  TIMEOUT_ERROR: '请求超时，请稍后重试',
  SERVER_ERROR: '服务器错误，请稍后重试',
  AUTH_EXPIRED: '登录已过期，请重新登录',
  PERMISSION_DENIED: '权限不足，无法访问',
  PARAM_INVALID: '参数错误，请检查输入',
  RESOURCE_NOT_FOUND: '资源不存在'
}

// 请求头配置
export const REQUEST_HEADERS = {
  'Content-Type': 'application/json',
  'Accept': 'application/json',
  'X-Requested-With': 'XMLHttpRequest'
}

// 缓存配置
export const CACHE_CONFIG = {
  // 缓存键前缀
  PREFIX: 'campus_reservation_',
  
  // 缓存时间（毫秒）
  EXPIRE_TIME: {
    SHORT: 5 * 60 * 1000,      // 5分钟
    MEDIUM: 30 * 60 * 1000,    // 30分钟
    LONG: 24 * 60 * 60 * 1000  // 24小时
  },
  
  // 缓存键
  KEYS: {
    USER_INFO: 'user_info',
    SPACES_LIST: 'spaces_list',
    SPACE_TYPES: 'space_types',
    MY_RESERVATIONS: 'my_reservations'
  }
}

// 分页配置
export const PAGINATION = {
  DEFAULT_PAGE: 1,
  DEFAULT_SIZE: 10,
  MAX_SIZE: 100
}

// 文件上传配置
export const UPLOAD_CONFIG = {
  MAX_SIZE: 10 * 1024 * 1024, // 10MB
  ALLOWED_TYPES: ['image/jpeg', 'image/png', 'image/gif', 'application/pdf'],
  ALLOWED_EXTENSIONS: ['.jpg', '.jpeg', '.png', '.gif', '.pdf']
}

// 导出默认配置
export default {
  getApiConfig,
  API_ENDPOINTS,
  HTTP_STATUS,
  BUSINESS_CODE,
  ERROR_MESSAGES,
  REQUEST_HEADERS,
  CACHE_CONFIG,
  PAGINATION,
  UPLOAD_CONFIG
}
