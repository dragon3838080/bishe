package com.qf.dto.request;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import javax.validation.constraints.Min;
import javax.validation.constraints.Max;
import javax.validation.constraints.NotNull;

/**
 * 验证码生成请求DTO
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class TokenRequest {

    /**
     * 验证码有效期（分钟）
     */
    @NotNull(message = "有效期不能为空")
    @Min(value = 5, message = "有效期不能少于5分钟")
    @Max(value = 480, message = "有效期不能超过8小时")
    private Integer expiryMinutes;
}
