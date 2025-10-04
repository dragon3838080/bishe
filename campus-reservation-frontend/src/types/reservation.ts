// 预约相关类型定义

export interface Reservation {
  id: number
  userId: number
  spaceId: number
  space?: {
    id: number
    name: string
    location: string
    type: string
    capacity: number
  }
  startTime: string
  endTime: string
  checkInTime?: string
  checkOutTime?: string
  purpose: string
  status: ReservationStatus
  createdAt: string
  updatedAt: string
}

export type ReservationStatus = 'PENDING' | 'ACTIVE' | 'COMPLETED' | 'CANCELLED' | 'OVERDUE'

export interface CreateReservationRequest {
  spaceId: number
  startTime: string
  endTime: string
  purpose: string
}

export interface ReservationSearchParams {
  status?: ReservationStatus
  startDate?: string
  endDate?: string
  page?: number
  size?: number
}

export interface ReservationListResponse {
  content: Reservation[]
  totalElements: number
  totalPages: number
  currentPage: number
  pageSize: number
}

export interface ReservationForm {
  date: string
  startTime: string
  endTime: string
  purpose: string
}

export interface ReservationFilterForm {
  status: string
  dateRange: Date[] | string[]
}