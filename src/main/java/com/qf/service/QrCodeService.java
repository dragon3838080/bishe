package com.qf.service;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.WriterException;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;

/**
 * QR码生成服务
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@Service
public class QrCodeService {

    /**
     * 默认二维码尺寸
     */
    private static final int DEFAULT_WIDTH = 300;
    private static final int DEFAULT_HEIGHT = 300;

    /**
     * 生成QR码并返回Base64编码
     * 
     * @param content 要编码的内容
     * @return Base64编码的QR码图片
     */
    public String generateQrCodeBase64(String content) {
        return generateQrCodeBase64(content, DEFAULT_WIDTH, DEFAULT_HEIGHT);
    }

    /**
     * 生成指定尺寸的QR码并返回Base64编码
     * 
     * @param content 要编码的内容
     * @param width   图片宽度
     * @param height  图片高度
     * @return Base64编码的QR码图片
     */
    public String generateQrCodeBase64(String content, int width, int height) {
        try {
            log.info("开始生成QR码: content={}, width={}, height={}", content, width, height);

            // 配置QR码参数
            Map<EncodeHintType, Object> hints = new HashMap<>();
            hints.put(EncodeHintType.CHARACTER_SET, "UTF-8");
            hints.put(EncodeHintType.MARGIN, 1); // 设置边距

            // 创建QR码写入器
            QRCodeWriter qrCodeWriter = new QRCodeWriter();

            // 生成QR码矩阵
            BitMatrix bitMatrix = qrCodeWriter.encode(content, BarcodeFormat.QR_CODE, width, height, hints);

            // 将矩阵转换为图片并输出为字节数组
            ByteArrayOutputStream outputStream = new ByteArrayOutputStream();
            MatrixToImageWriter.writeToStream(bitMatrix, "PNG", outputStream);

            // 转换为Base64编码
            byte[] imageBytes = outputStream.toByteArray();
            String base64Image = Base64.getEncoder().encodeToString(imageBytes);

            log.info("QR码生成成功: contentLength={}, base64Length={}", content.length(), base64Image.length());

            return base64Image;

        } catch (WriterException e) {
            log.error("QR码生成失败 - WriterException: content={}", content, e);
            throw new RuntimeException("QR码生成失败: " + e.getMessage(), e);
        } catch (IOException e) {
            log.error("QR码生成失败 - IOException: content={}", content, e);
            throw new RuntimeException("QR码图片处理失败: " + e.getMessage(), e);
        } catch (Exception e) {
            log.error("QR码生成失败 - 未知异常: content={}", content, e);
            throw new RuntimeException("QR码生成过程中发生未知错误: " + e.getMessage(), e);
        }
    }

    /**
     * 为预约ID生成签到QR码
     * 
     * @param reservationId 预约ID
     * @return Base64编码的QR码图片
     */
    public String generateReservationQrCode(Long reservationId) {
        if (reservationId == null || reservationId <= 0) {
            throw new IllegalArgumentException("预约ID不能为空或无效");
        }

        // 构建QR码内容，包含预约ID和签到标识
        String qrContent = buildReservationQrContent(reservationId);

        log.info("为预约生成QR码: reservationId={}, qrContent={}", reservationId, qrContent);

        return generateQrCodeBase64(qrContent);
    }

    /**
     * 构建预约QR码内容
     * 
     * @param reservationId 预约ID
     * @return QR码内容字符串
     */
    private String buildReservationQrContent(Long reservationId) {
        // 可以根据需要调整QR码内容格式
        // 这里使用简单的JSON格式，便于前端解析
        return String.format("{\"type\":\"reservation_checkin\",\"reservationId\":%d,\"timestamp\":%d}",
                reservationId, System.currentTimeMillis());
    }

    /**
     * 生成预约详情查看QR码
     * 
     * @param reservationId 预约ID
     * @return Base64编码的QR码图片
     */
    public String generateReservationDetailQrCode(Long reservationId) {
        if (reservationId == null || reservationId <= 0) {
            throw new IllegalArgumentException("预约ID不能为空或无效");
        }

        // 构建预约详情查看QR码内容
        String qrContent = String.format("{\"type\":\"reservation_detail\",\"reservationId\":%d}", reservationId);

        log.info("为预约详情生成QR码: reservationId={}, qrContent={}", reservationId, qrContent);

        return generateQrCodeBase64(qrContent);
    }

    /**
     * 验证QR码内容格式
     * 
     * @param content QR码内容
     * @return 是否为有效的预约QR码
     */
    public boolean isValidReservationQrCode(String content) {
        if (content == null || content.trim().isEmpty()) {
            return false;
        }

        try {
            // 简单验证是否包含预约相关信息
            return content.contains("reservation") && content.contains("reservationId");
        } catch (Exception e) {
            log.warn("QR码内容验证失败: content={}", content, e);
            return false;
        }
    }

    /**
     * 从QR码内容中提取预约ID
     * 
     * @param qrContent QR码内容
     * @return 预约ID，如果解析失败返回null
     */
    public Long extractReservationId(String qrContent) {
        if (!isValidReservationQrCode(qrContent)) {
            return null;
        }

        try {
            // 简单的字符串解析，提取reservationId
            // 实际项目中可以使用JSON库进行解析
            String[] parts = qrContent.split("\"reservationId\":");
            if (parts.length >= 2) {
                String idPart = parts[1].split("[,}]")[0];
                return Long.parseLong(idPart.trim());
            }
        } catch (Exception e) {
            log.warn("从QR码内容中提取预约ID失败: qrContent={}", qrContent, e);
        }

        return null;
    }
}
