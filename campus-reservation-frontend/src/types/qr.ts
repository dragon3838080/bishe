// QR码相关类型定义

export interface QRCodeData {
  reservationId: number
  userId: number
  spaceId: number
  expiresAt: string
  token: string
}

export interface QRCodeResponse {
  qrCode: string // Base64 编码的QR码图片
  token: string // 用于验证的token
  expiresAt: string // 过期时间
}

export interface QRVerificationRequest {
  token: string
  reservationId: number
}

export interface QRVerificationResponse {
  success: boolean
  message: string
  reservationId?: number
  spaceId?: number
  spaceName?: string
}

export interface SignInRequest {
  reservationId: number
  qrToken: string
}

export interface SignInResponse {
  success: boolean
  message: string
  signInTime?: string
  creditScore?: number
}