package com.qf.dto.response;

import com.qf.entity.Reservation;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.Builder;

import java.time.LocalDateTime;
import java.math.BigDecimal;

/**
 * 预约创建响应DTO
 * 包含预约信息和QR码
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ReservationCreateResponse {

    /**
     * 预约ID
     */
    private Long reservationId;

    /**
     * 空间名称
     */
    private String spaceName;

    /**
     * 空间位置
     */
    private String spaceLocation;

    /**
     * 预约开始时间
     */
    private LocalDateTime startTime;

    /**
     * 预约结束时间
     */
    private LocalDateTime endTime;

    /**
     * 预约状态
     */
    private String status;

    /**
     * 预约目的
     */
    private String purpose;

    /**
     * 参与人数
     */
    private Integer participantsCount;

    /**
     * 总费用
     */
    private BigDecimal totalFee;

    /**
     * 签到QR码 (Base64编码)
     */
    private String checkInQrCode;

    /**
     * 预约详情QR码 (Base64编码)
     */
    private String detailQrCode;

    /**
     * QR码使用说明
     */
    private String qrCodeInstructions;

    /**
     * 预约创建时间
     */
    private LocalDateTime createdTime;

    /**
     * 从Reservation实体构建响应对象（不包含QR码）
     * 
     * @param reservation 预约实体
     * @return 响应对象
     */
    public static ReservationCreateResponse fromReservation(Reservation reservation) {
        return ReservationCreateResponse.builder()
                .reservationId(reservation.getId())
                .spaceName(reservation.getSpace().getName())
                .spaceLocation(reservation.getSpace().getLocation())
                .startTime(reservation.getStartTime())
                .endTime(reservation.getEndTime())
                .status(reservation.getStatus().getDescription())
                .purpose(reservation.getPurpose())
                .participantsCount(reservation.getParticipantsCount())
                .totalFee(reservation.getTotalFee())
                .createdTime(reservation.getCreatedTime())
                .qrCodeInstructions("请使用微信扫码或相关应用扫描QR码进行签到")
                .build();
    }

    /**
     * 从Reservation实体构建完整响应对象（包含QR码）
     * 
     * @param reservation   预约实体
     * @param checkInQrCode 签到QR码
     * @param detailQrCode  详情QR码
     * @return 完整响应对象
     */
    public static ReservationCreateResponse fromReservationWithQrCode(
            Reservation reservation,
            String checkInQrCode,
            String detailQrCode) {

        ReservationCreateResponse response = fromReservation(reservation);
        response.setCheckInQrCode(checkInQrCode);
        response.setDetailQrCode(detailQrCode);

        return response;
    }

    /**
     * 添加QR码信息到现有响应对象
     * 
     * @param checkInQrCode 签到QR码
     * @param detailQrCode  详情QR码
     */
    public void addQrCodes(String checkInQrCode, String detailQrCode) {
        this.checkInQrCode = checkInQrCode;
        this.detailQrCode = detailQrCode;
    }

    /**
     * 检查是否包含QR码信息
     * 
     * @return 如果包含QR码返回true
     */
    public boolean hasQrCodes() {
        return checkInQrCode != null && !checkInQrCode.isEmpty() &&
                detailQrCode != null && !detailQrCode.isEmpty();
    }

    /**
     * 获取预约持续时间（分钟）
     * 
     * @return 持续时间
     */
    public long getDurationMinutes() {
        if (startTime != null && endTime != null) {
            return java.time.Duration.between(startTime, endTime).toMinutes();
        }
        return 0;
    }

    /**
     * 获取格式化的预约时间
     * 
     * @return 格式化时间字符串
     */
    public String getFormattedTimeRange() {
        if (startTime != null && endTime != null) {
            return String.format("%s - %s",
                    startTime.toString(),
                    endTime.toString());
        }
        return "";
    }

    /**
     * 检查预约是否免费
     * 
     * @return 如果免费返回true
     */
    public boolean isFree() {
        return totalFee != null && totalFee.compareTo(BigDecimal.ZERO) == 0;
    }
}
