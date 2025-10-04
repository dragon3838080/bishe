package com.qf.dto.request;

import lombok.Data;

import javax.validation.constraints.NotNull;
import javax.validation.constraints.Positive;

/**
 * 静态QR码签到请求
 */
@Data
public class StaticQRCheckInRequest {
    
    /**
     * 空间ID
     */
    @NotNull(message = "空间ID不能为空")
    @Positive(message = "空间ID必须为正数")
    private Long spaceId;
    
    /**
     * 空间名称（可选，用于验证）
     */
    private String spaceName;
    
    /**
     * 位置信息（可选，用于验证）
     */
    private String location;
}
