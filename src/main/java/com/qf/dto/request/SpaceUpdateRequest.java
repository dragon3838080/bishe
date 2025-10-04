package com.qf.dto.request;

import com.qf.entity.enums.SpaceStatus;
import com.qf.entity.enums.SpaceType;
import lombok.Data;

import javax.validation.constraints.NotNull;
import javax.validation.constraints.Size;
import java.math.BigDecimal;

/**
 * 空间更新请求DTO
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Data
public class SpaceUpdateRequest {

    @NotNull(message = "空间ID不能为空")
    private Long id;

    @Size(max = 100, message = "空间名称长度不能超过100字符")
    private String name;

    @Size(max = 200, message = "空间位置长度不能超过200字符")
    private String location;

    private SpaceType type;

    @Size(max = 500, message = "空间描述长度不能超过500字符")
    private String description;

    private Integer capacity;

    private BigDecimal hourlyRate;

    @Size(max = 500, message = "设备列表长度不能超过500字符")
    private String equipment;

    @Size(max = 200, message = "使用规则长度不能超过200字符")
    private String rules;

    private SpaceStatus status;
}
