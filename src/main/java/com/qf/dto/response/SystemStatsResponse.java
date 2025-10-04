package com.qf.dto.response;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

/**
 * 系统统计响应DTO
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class SystemStatsResponse {

    /**
     * 空间总数
     */
    private Long spaceCount;

    /**
     * 用户总数
     */
    private Long userCount;

    /**
     * 今日预约数
     */
    private Long todayReservationCount;

    /**
     * 今日违约数
     */
    private Long todayViolationCount;

    /**
     * 空间使用率（百分比）
     */
    private Double spaceUtilizationRate;

    /**
     * 用户违约率（百分比）
     */
    private Double violationRate;

    /**
     * 活跃用户数（本周有预约的用户）
     */
    private Long activeUserCount;

    /**
     * 热门空间名称
     */
    private String popularSpaceName;
}
