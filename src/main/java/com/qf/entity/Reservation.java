package com.qf.entity;

import com.qf.entity.enums.ReservationStatus;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.EqualsAndHashCode;

import javax.persistence.*;
import javax.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.Duration;

/**
 * 预约实体类
 * 对应数据库表 t_reservation
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Entity
@Table(name = "t_reservation", indexes = {
        @Index(name = "idx_user_id", columnList = "user_id"),
        @Index(name = "idx_space_id", columnList = "space_id"),
        @Index(name = "idx_start_time", columnList = "start_time"),
        @Index(name = "idx_status", columnList = "status"),
        @Index(name = "idx_space_time", columnList = "space_id, start_time, end_time")
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(callSuper = false)
public class Reservation {

    /**
     * 预约ID，主键，自增
     */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    /**
     * 用户ID，外键关联User表
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false, foreignKey = @ForeignKey(name = "fk_reservation_user"))
    @NotNull(message = "用户不能为空")
    private User user;

    /**
     * 空间ID，外键关联Space表
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "space_id", nullable = false, foreignKey = @ForeignKey(name = "fk_reservation_space"))
    @NotNull(message = "空间不能为空")
    private Space space;

    /**
     * 预约开始时间，非空
     */
    @Column(name = "start_time", nullable = false)
    @NotNull(message = "预约开始时间不能为空")
    private LocalDateTime startTime;

    /**
     * 预约结束时间，非空
     */
    @Column(name = "end_time", nullable = false)
    @NotNull(message = "预约结束时间不能为空")
    private LocalDateTime endTime;

    /**
     * 实际签到时间
     */
    @Column(name = "check_in_time")
    private LocalDateTime checkInTime;

    /**
     * 实际签退时间
     */
    @Column(name = "check_out_time")
    private LocalDateTime checkOutTime;

    /**
     * 预约状态，默认为PENDING
     */
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    @NotNull(message = "预约状态不能为空")
    private ReservationStatus status = ReservationStatus.PENDING;

    /**
     * 预约目的
     */
    @Column(name = "purpose")
    @Size(max = 255, message = "预约目的长度不能超过255个字符")
    private String purpose;

    /**
     * 参与人数，默认1人
     */
    @Column(name = "participants_count", nullable = false)
    @Min(value = 1, message = "参与人数不能少于1人")
    @Max(value = 10000, message = "参与人数不能超过10000人")
    private Integer participantsCount = 1;

    /**
     * 总费用，默认0.00
     */
    @Column(name = "total_fee", nullable = false, precision = 10, scale = 2)
    @DecimalMin(value = "0.00", message = "总费用不能为负数")
    @DecimalMax(value = "99999999.99", message = "总费用不能超过99999999.99")
    private BigDecimal totalFee = BigDecimal.ZERO;

    /**
     * 备注
     */
    @Column(name = "remark", columnDefinition = "TEXT")
    @Size(max = 65535, message = "备注长度不能超过65535个字符")
    private String remark;

    /**
     * 创建时间
     */
    @Column(name = "created_time", nullable = false, updatable = false)
    private LocalDateTime createdTime;

    /**
     * 更新时间
     */
    @Column(name = "updated_time", nullable = false)
    private LocalDateTime updatedTime;

    /**
     * 自动设置创建时间和更新时间
     */
    @PrePersist
    protected void onCreate() {
        LocalDateTime now = LocalDateTime.now();
        createdTime = now;
        updatedTime = now;

        // 验证结束时间必须晚于开始时间
        if (endTime != null && startTime != null && !endTime.isAfter(startTime)) {
            throw new IllegalArgumentException("预约结束时间必须晚于开始时间");
        }
    }

    /**
     * 自动更新修改时间
     */
    @PreUpdate
    protected void onUpdate() {
        updatedTime = LocalDateTime.now();
    }

    /**
     * 获取预约持续时间（分钟）
     * 
     * @return 持续时间(分钟)
     */
    public long getDurationMinutes() {
        if (startTime == null || endTime == null) {
            return 0;
        }
        return Duration.between(startTime, endTime).toMinutes();
    }

    /**
     * 检查预约是否正在进行中
     * 
     * @return 如果正在进行中返回true
     */
    public boolean isActive() {
        LocalDateTime now = LocalDateTime.now();
        return ReservationStatus.ACTIVE.equals(status)
                && !now.isBefore(startTime)
                && !now.isAfter(endTime);
    }

    /**
     * 检查预约是否已过期
     * 
     * @return 如果已过期返回true
     */
    public boolean isOverdue() {
        return ReservationStatus.OVERDUE.equals(status)
                || (ReservationStatus.PENDING.equals(status)
                        && LocalDateTime.now().isAfter(startTime.plusMinutes(15))); // 超过开始时间15分钟未签到视为逾期
    }

    /**
     * 检查是否可以取消
     * 
     * @return 如果可以取消返回true
     */
    public boolean isCancellable() {
        LocalDateTime now = LocalDateTime.now();
        return (ReservationStatus.PENDING.equals(status) || ReservationStatus.ACTIVE.equals(status))
                && now.isBefore(startTime.minusHours(1)); // 开始前1小时内不能取消
    }

    /**
     * 检查是否可以签到
     * 
     * @return 如果可以签到返回true
     */
    public boolean canCheckIn() {
        LocalDateTime now = LocalDateTime.now();
        return ReservationStatus.PENDING.equals(status)
                && !now.isBefore(startTime.minusMinutes(15)) // 提前15分钟可以签到
                && !now.isAfter(startTime.plusMinutes(15)) // 超过开始时间15分钟不能签到
                && checkInTime == null;
    }

    /**
     * 检查是否可以签退
     * 
     * @return 如果可以签退返回true
     */
    public boolean canCheckOut() {
        return ReservationStatus.ACTIVE.equals(status)
                && checkInTime != null
                && checkOutTime == null;
    }

    /**
     * 执行签到操作
     */
    public void checkIn() {
        if (!canCheckIn()) {
            throw new IllegalStateException("当前状态不允许签到");
        }
        checkInTime = LocalDateTime.now();
        status = ReservationStatus.ACTIVE;
    }

    /**
     * 执行签退操作
     */
    public void checkOut() {
        if (!canCheckOut()) {
            throw new IllegalStateException("当前状态不允许签退");
        }
        checkOutTime = LocalDateTime.now();
        status = ReservationStatus.COMPLETED;
    }

    /**
     * 取消预约
     */
    public void cancel() {
        if (!isCancellable()) {
            throw new IllegalStateException("当前状态不允许取消");
        }
        status = ReservationStatus.CANCELLED;
    }

    /**
     * 标记为逾期
     */
    public void markOverdue() {
        if (ReservationStatus.PENDING.equals(status) || ReservationStatus.ACTIVE.equals(status)) {
            status = ReservationStatus.OVERDUE;
        }
    }

    /**
     * 检查是否与指定时间段冲突
     * 
     * @param otherStart 其他预约的开始时间
     * @param otherEnd   其他预约的结束时间
     * @return 如果冲突返回true
     */
    public boolean isConflictWith(LocalDateTime otherStart, LocalDateTime otherEnd) {
        if (startTime == null || endTime == null || otherStart == null || otherEnd == null) {
            return false;
        }

        // 只有活跃状态的预约才算冲突
        if (!status.isActive()) {
            return false;
        }

        // 检查时间段是否重叠
        return startTime.isBefore(otherEnd) && endTime.isAfter(otherStart);
    }
}
