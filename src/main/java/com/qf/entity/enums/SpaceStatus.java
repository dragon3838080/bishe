package com.qf.entity.enums;

/**
 * 空间状态枚举
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
public enum SpaceStatus {

    /**
     * 可用 - 空间正常可预约
     */
    AVAILABLE("可用"),

    /**
     * 不可用 - 空间暂时不可预约
     */
    UNAVAILABLE("不可用"),

    /**
     * 维护中 - 空间正在维护
     */
    MAINTENANCE("维护中");

    private final String description;

    SpaceStatus(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }

    /**
     * 根据描述获取枚举值
     * 
     * @param description 空间状态描述
     * @return 对应的枚举值
     */
    public static SpaceStatus fromDescription(String description) {
        for (SpaceStatus status : values()) {
            if (status.description.equals(description)) {
                return status;
            }
        }
        throw new IllegalArgumentException("未知的空间状态: " + description);
    }

    /**
     * 检查是否可以预约
     * 
     * @return 如果可以预约返回true
     */
    public boolean isBookable() {
        return this == AVAILABLE;
    }
}
