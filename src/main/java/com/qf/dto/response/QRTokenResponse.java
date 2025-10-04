package com.qf.dto.response;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDateTime;

/**
 * QR码Token响应DTO
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class QRTokenResponse {

    /**
     * QR码Token
     */
    private String token;

    /**
     * 过期时间
     */
    private LocalDateTime expiresAt;

    /**
     * 预约ID
     */
    private Long reservationId;

    /**
     * 空间名称
     */
    private String spaceName;

    /**
     * 是否已过期
     */
    private boolean expired;
}
