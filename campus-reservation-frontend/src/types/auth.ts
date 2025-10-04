// 用户角色枚举
export type UserRole = 'ADMIN' | 'USER' | 'TEACHER' | 'STUDENT'

// 用户信息接口
export interface User {
  id: number
  username: string
  realName?: string
  email?: string
  phone?: string
  studentId?: string
  role: UserRole
  creditScore: number
  avatarUrl?: string
  departmentId?: number
  departmentName?: string
  lastLoginTime?: string
  loginCount: number
  isEmailVerified: boolean
  isPhoneVerified: boolean
  status: number
  createdTime: string
  updatedTime: string
}

// 登录请求接口
export interface UserLoginRequest {
  username: string
  password: string
  rememberMe?: boolean
}

// 登录响应接口 - 直接对应后端UserLoginResponse结构
export interface UserLoginResponse {
  userId: number
  username: string
  realName?: string
  email?: string
  role: UserRole
  creditScore?: number
  token: string
  tokenType?: string
  expiresIn?: number
}

// 注册请求接口
export interface UserRegisterRequest {
  username: string
  password: string
  confirmPassword: string
  realName: string
  email: string
  phone: string
  studentId: string
  departmentId?: number
}

// API响应基础接口
export interface ApiResponse<T = any> {
  success: boolean
  message: string
  data: T
  errorCode?: string
  timestamp: string
}

// 分页响应接口
export interface PageResponse<T = any> {
  content: T[]
  page: number
  size: number
  totalElements: number
  totalPages: number
  first: boolean
  last: boolean
}
