package com.qf.dto;

import com.qf.entity.enums.ReservationStatus;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;

import java.time.LocalDateTime;

/**
 * 预约信息DTO
 * 用于API响应，避免循环引用
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class ReservationDTO {

    private Long id;

    private String spaceName;

    private String spaceLocation;

    // 空间信息对象（用于前端兼容）
    private SpaceInfo space;

    private LocalDateTime startTime;

    private LocalDateTime endTime;

    private String purpose;

    private ReservationStatus status;

    private LocalDateTime createdTime;

    private LocalDateTime updatedTime;

    private String qrCode;

    private LocalDateTime checkInTime;

    private LocalDateTime checkOutTime;

    // 用户信息（简化）
    private Long userId;

    private String userName;

    private String userRealName;

    /**
     * 空间信息内部类
     */
    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class SpaceInfo {
        private Long id;
        private String name;
        private String location;
    }
}
