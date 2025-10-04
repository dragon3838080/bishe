package com.qf.entity.enums;

/**
 * 通知类型枚举
 * 
 * @author 校园空间动态预约系统
 * @since 2.0
 */
public enum NotificationType {
    /**
     * 系统通知
     */
    SYSTEM("系统通知"),

    /**
     * 预约相关通知
     */
    RESERVATION("预约通知"),

    /**
     * 审核相关通知
     */
    AUDIT("审核通知"),

    /**
     * 信誉分相关通知
     */
    CREDIT("信誉通知"),

    /**
     * 提醒通知
     */
    REMINDER("提醒通知");

    private final String description;

    NotificationType(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }
}
