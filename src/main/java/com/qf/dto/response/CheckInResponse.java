package com.qf.dto.response;

import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDateTime;

/**
 * 签到响应DTO
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class CheckInResponse {

    /**
     * 预约ID
     */
    private Long reservationId;

    /**
     * 空间名称
     */
    private String spaceName;

    /**
     * 签到时间
     */
    private LocalDateTime checkInTime;

    /**
     * 用户当前信誉分
     */
    private Integer creditScore;

    /**
     * 签到成功消息
     */
    private String message;

    /**
     * 是否获得信誉分奖励
     */
    private boolean creditRewarded;

    /**
     * 奖励分数
     */
    private Integer rewardPoints;
}
