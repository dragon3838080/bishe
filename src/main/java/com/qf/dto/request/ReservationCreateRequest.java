package com.qf.dto.request;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import javax.validation.constraints.*;
import java.time.LocalDateTime;

/**
 * 创建预约请求DTO
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ReservationCreateRequest {

    /**
     * 空间ID
     */
    @NotNull(message = "空间ID不能为空")
    @Min(value = 1, message = "空间ID必须大于0")
    private Long spaceId;

    /**
     * 预约开始时间
     */
    @NotNull(message = "预约开始时间不能为空")
    @Future(message = "预约开始时间必须是未来时间")
    private LocalDateTime startTime;

    /**
     * 预约结束时间
     */
    @NotNull(message = "预约结束时间不能为空")
    private LocalDateTime endTime;

    /**
     * 预约目的
     */
    @Size(max = 255, message = "预约目的长度不能超过255个字符")
    private String purpose;

    /**
     * 参与人数
     */
    @Min(value = 1, message = "参与人数不能少于1人")
    @Max(value = 10000, message = "参与人数不能超过10000人")
    private Integer participantsCount = 1;

    /**
     * 备注
     */
    @Size(max = 1000, message = "备注长度不能超过1000个字符")
    private String remark;

    /**
     * 验证时间是否合理
     */
    public boolean isTimeValid() {
        if (startTime == null || endTime == null) {
            return false;
        }
        return endTime.isAfter(startTime);
    }

    /**
     * 获取预约持续时间（分钟）
     */
    public long getDurationMinutes() {
        if (startTime == null || endTime == null) {
            return 0;
        }
        return java.time.Duration.between(startTime, endTime).toMinutes();
    }
}
