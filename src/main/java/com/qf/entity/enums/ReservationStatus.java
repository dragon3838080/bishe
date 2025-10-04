package com.qf.entity.enums;

/**
 * 预约状态枚举
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
public enum ReservationStatus {

    /**
     * 待确认 - 预约已提交，等待确认
     */
    PENDING("待确认"),

    /**
     * 进行中 - 预约已确认，正在使用中
     */
    ACTIVE("进行中"),

    /**
     * 已完成 - 预约正常结束
     */
    COMPLETED("已完成"),

    /**
     * 已取消 - 用户主动取消预约
     */
    CANCELLED("已取消"),

    /**
     * 已逾期 - 预约超时未签到
     */
    OVERDUE("已逾期");

    private final String description;

    ReservationStatus(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }

    /**
     * 根据描述获取枚举值
     * 
     * @param description 状态描述
     * @return 对应的枚举值
     */
    public static ReservationStatus fromDescription(String description) {
        for (ReservationStatus status : values()) {
            if (status.description.equals(description)) {
                return status;
            }
        }
        throw new IllegalArgumentException("未知的预约状态: " + description);
    }

    /**
     * 检查是否为活跃状态（占用空间的状态）
     * 
     * @return 如果是活跃状态返回true
     */
    public boolean isActive() {
        return this == PENDING || this == ACTIVE;
    }

    /**
     * 检查是否为结束状态（不再占用空间的状态）
     * 
     * @return 如果是结束状态返回true
     */
    public boolean isFinished() {
        return this == COMPLETED || this == CANCELLED || this == OVERDUE;
    }
}
