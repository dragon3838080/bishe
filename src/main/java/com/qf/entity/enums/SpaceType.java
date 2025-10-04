package com.qf.entity.enums;

/**
 * 空间类型枚举
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
public enum SpaceType {

    /**
     * 教室 - 用于教学活动
     */
    CLASSROOM("教室"),

    /**
     * 会议室 - 用于会议和讨论
     */
    MEETING_ROOM("会议室"),

    /**
     * 实验室 - 用于科学实验和研究
     */
    LAB("实验室"),

    /**
     * 体育馆 - 用于体育运动
     */
    GYM("体育馆"),

    /**
     * 体育场馆 - 用于体育运动
     */
    STADIUM("体育场馆"),

    /**
     * 图书馆学习室 - 用于小组学习
     */
    LIBRARY_STUDY_ROOM("图书馆学习室"),

    /**
     * 多媒体教室 - 用于多媒体教学
     */
    MULTIMEDIA_ROOM("多媒体教室"),

    /**
     * 自习室 - 用于自主学习
     */
    STUDY_ROOM("自习室"),

    /**
     * 艺术工作室 - 用于艺术创作
     */
    ART_STUDIO("艺术工作室"),

    /**
     * 礼堂 - 用于大型活动和讲座
     */
    AUDITORIUM("礼堂");

    private final String description;

    SpaceType(String description) {
        this.description = description;
    }

    public String getDescription() {
        return description;
    }

    /**
     * 根据描述获取枚举值
     * 
     * @param description 空间类型描述
     * @return 对应的枚举值
     */
    public static SpaceType fromDescription(String description) {
        for (SpaceType type : values()) {
            if (type.description.equals(description)) {
                return type;
            }
        }
        throw new IllegalArgumentException("未知的空间类型: " + description);
    }
}
