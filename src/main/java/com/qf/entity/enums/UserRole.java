package com.qf.entity.enums;

/**
 * 用户角色枚举
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
public enum UserRole {

    /**
     * 管理员 - 拥有系统管理权限
     */
    ADMIN("管理员"),

    /**
     * 普通用户 - 可以预约和使用空间
     */
    USER("普通用户");

    private final String description;

    UserRole(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }

    /**
     * 根据描述获取枚举值
     * 
     * @param description 角色描述
     * @return 对应的枚举值
     */
    public static UserRole fromDescription(String description) {
        for (UserRole role : values()) {
            if (role.description.equals(description)) {
                return role;
            }
        }
        throw new IllegalArgumentException("未知的用户角色: " + description);
    }
}
