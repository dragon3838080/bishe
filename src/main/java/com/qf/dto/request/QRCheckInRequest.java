package com.qf.dto.request;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import javax.validation.constraints.NotNull;
import javax.validation.constraints.NotBlank;

/**
 * QR码签到请求DTO
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class QRCheckInRequest {

    /**
     * 预约ID
     */
    @NotNull(message = "预约ID不能为空")
    private Long reservationId;

    /**
     * QR码Token
     */
    @NotBlank(message = "QR码Token不能为空")
    private String token;

    /**
     * 用户ID（可选，用于验证）
     */
    private Long userId;

    /**
     * 空间ID（可选，用于验证）
     */
    private Long spaceId;
}
