// 空间相关类型定义

export interface Space {
  id: number
  name: string
  type: SpaceType
  location: string
  capacity: number
  description?: string
  status: SpaceStatus
  createdAt: string
  updatedAt: string
}

export type SpaceType = 'CLASSROOM' | 'MEETING_ROOM' | 'LAB' | 'ACTIVITY_ROOM'

export type SpaceStatus = 'AVAILABLE' | 'UNAVAILABLE' | 'MAINTENANCE'

export interface SpaceSearchParams {
  name?: string
  type?: SpaceType
  capacity?: number
  page?: number
  size?: number
}

export interface SpaceListResponse {
  content: Space[]
  totalElements: number
  totalPages: number
  currentPage: number
  pageSize: number
}

// API响应结构
export interface ApiResponse<T = any> {
  success: boolean
  message: string
  data: T
}