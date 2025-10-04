// QR码工具类
import QRCode from 'qrcode'
import type { QRCodeData } from '@/types/qr'

export class QRCodeUtils {
  /**
   * 生成QR码图片 (Base64格式)
   * @param data QR码数据
   * @param options QR码选项
   * @returns Promise<string> Base64格式的QR码图片
   */
  static async generateQRCode(
    data: string | QRCodeData,
    options?: {
      width?: number
      margin?: number
      color?: {
        dark?: string
        light?: string
      }
    }
  ): Promise<string> {
    const defaultOptions = {
      width: 256,
      margin: 2,
      color: {
        dark: '#000000',
        light: '#FFFFFF'
      }
    }

    const finalOptions = { ...defaultOptions, ...options }
    
    const dataString = typeof data === 'string' ? data : JSON.stringify(data)
    
    try {
      const qrCodeDataURL = await QRCode.toDataURL(dataString, finalOptions)
      return qrCodeDataURL
    } catch (error) {
      console.error('生成QR码失败:', error)
      throw new Error('生成QR码失败')
    }
  }

  /**
   * 生成签到用的QR码数据
   * @param reservationId 预约ID
   * @param userId 用户ID
   * @param spaceId 空间ID
   * @param expiresAt 过期时间
   * @param token 验证令牌
   * @returns QRCodeData
   */
  static createSignInQRData(
    reservationId: number,
    userId: number,
    spaceId: number,
    expiresAt: string,
    token: string
  ): QRCodeData {
    return {
      reservationId,
      userId,
      spaceId,
      expiresAt,
      token
    }
  }

  /**
   * 生成微信扫码签到URL
   * @param reservationId 预约ID
   * @param token 验证令牌
   * @returns 签到URL
   */
  static createWeChatSignInURL(
    reservationId: number,
    token: string
  ): string {
    const baseUrl = window.location.origin
    return `${baseUrl}/wechat-checkin?reservationId=${reservationId}&token=${token}`
  }

  /**
   * 创建微信扫码签到文本（直接显示签到信息）
   * @param spaceName 空间名称
   * @param reservationId 预约ID
   * @param token 验证令牌
   * @returns 签到成功文本
   */
  static createWeChatSignInText(
    spaceName: string,
    reservationId: number,
    token: string
  ): string {
    const currentTime = new Date().toLocaleString('zh-CN')
    return `🎉 签到成功！

📍 空间：${spaceName}
🆔 预约ID：${reservationId}
⏰ 签到时间：${currentTime}
🔑 验证码：${token.substring(0, 8)}...

✅ 您已成功签到，请按时使用预约空间
💯 信誉分 +5`
  }

  /**
   * 验证QR码是否过期
   * @param expiresAt 过期时间
   * @returns boolean
   */
  static isQRCodeExpired(expiresAt: string): boolean {
    const now = new Date()
    const expires = new Date(expiresAt)
    return now > expires
  }

  /**
   * 解析QR码数据
   * @param qrData QR码字符串数据
   * @returns QRCodeData | null
   */
  static parseQRData(qrData: string): QRCodeData | null {
    try {
      const data = JSON.parse(qrData) as QRCodeData
      
      // 验证必要字段
      if (!data.reservationId || !data.userId || !data.spaceId || !data.token || !data.expiresAt) {
        console.error('QR码数据格式不正确')
        return null
      }

      return data
    } catch (error) {
      console.error('解析QR码数据失败:', error)
      return null
    }
  }

  /**
   * 获取QR码的显示选项
   */
  static getDisplayOptions() {
    return {
      width: 200,
      height: 200,
      margin: 1,
      color: {
        dark: '#1976d2',
        light: '#ffffff'
      }
    }
  }

  /**
   * 获取打印用的QR码选项
   */
  static getPrintOptions() {
    return {
      width: 300,
      height: 300,
      margin: 2,
      color: {
        dark: '#000000',
        light: '#ffffff'
      }
    }
  }
}