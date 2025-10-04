// 静态物理QR码工具类
import QRCode from 'qrcode'

export interface StaticQRData {
  spaceId: string
  spaceName: string
  location: string
  type: 'STATIC_SPACE_QR'
}

export class StaticQRUtils {
  /**
   * 生成静态空间QR码数据
   * @param spaceId 空间ID
   * @param spaceName 空间名称
   * @param location 位置描述
   * @returns 静态QR码数据
   */
  static createStaticSpaceQRData(
    spaceId: string,
    spaceName: string,
    location: string
  ): StaticQRData {
    return {
      spaceId,
      spaceName,
      location,
      type: 'STATIC_SPACE_QR'
    }
  }

  /**
   * 生成静态QR码内容（JSON字符串）
   * @param spaceId 空间ID
   * @param spaceName 空间名称
   * @param location 位置描述
   * @returns QR码内容字符串
   */
  static createStaticQRContent(
    spaceId: number,
    spaceName: string,
    location: string
  ): string {
    const qrData = this.createStaticSpaceQRData(spaceId.toString(), spaceName, location)
    return JSON.stringify(qrData)
  }

  /**
   * 生成静态QR码图片
   * @param spaceId 空间ID
   * @param spaceName 空间名称
   * @param location 位置描述
   * @param options QR码选项
   * @returns Promise<string> Base64格式的QR码图片
   */
  static async generateStaticQRCode(
    spaceId: number,
    spaceName: string,
    location: string,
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
      width: 300,
      margin: 3,
      color: {
        dark: '#000000',
        light: '#ffffff'
      }
    }

    const finalOptions = { ...defaultOptions, ...options }
    const qrContent = this.createStaticQRContent(spaceId, spaceName, location)
    
    try {
      const qrCodeDataURL = await QRCode.toDataURL(qrContent, finalOptions)
      return qrCodeDataURL
    } catch (error) {
      console.error('生成静态QR码失败:', error)
      throw new Error('生成静态QR码失败')
    }
  }

  /**
   * 解析静态QR码数据
   * @param qrContent QR码内容字符串
   * @returns StaticQRData | null
   */
  static parseStaticQRData(qrContent: string): StaticQRData | null {
    try {
      const data = JSON.parse(qrContent) as StaticQRData
      
      // 验证必要字段和类型
      if (!data.spaceId || !data.spaceName || data.type !== 'STATIC_SPACE_QR') {
        console.error('静态QR码数据格式不正确')
        return null
      }

      return data
    } catch (error) {
      console.error('解析静态QR码数据失败:', error)
      return null
    }
  }

  /**
   * 验证是否为有效的静态空间QR码
   * @param qrContent QR码内容
   * @returns boolean
   */
  static isValidStaticSpaceQR(qrContent: string): boolean {
    const data = this.parseStaticQRData(qrContent)
    return data !== null && data.type === 'STATIC_SPACE_QR'
  }

  /**
   * 获取打印用的QR码选项（高分辨率）
   */
  static getPrintOptions() {
    return {
      width: 400,
      margin: 4,
      color: {
        dark: '#000000',
        light: '#ffffff'
      }
    }
  }

  /**
   * 获取标签用的QR码选项（中等分辨率）
   */
  static getLabelOptions() {
    return {
      width: 200,
      margin: 2,
      color: {
        dark: '#000000',
        light: '#ffffff'
      }
    }
  }
}
