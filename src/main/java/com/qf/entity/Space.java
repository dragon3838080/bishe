package com.qf.entity;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.qf.entity.enums.SpaceStatus;
import com.qf.entity.enums.SpaceType;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.EqualsAndHashCode;

import javax.persistence.*;
import javax.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

/**
 * 空间实体类
 * 对应数据库表 t_space
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Entity
@Table(name = "t_space")
@Data
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(callSuper = false)
public class Space {

    /**
     * 空间ID，主键，自增
     */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    /**
     * 空间名称，唯一，非空
     */
    @Column(name = "name", nullable = false, unique = true, length = 100)
    @NotBlank(message = "空间名称不能为空")
    @Size(min = 2, max = 100, message = "空间名称长度必须在2-100个字符之间")
    private String name;

    /**
     * 位置描述，非空
     */
    @Column(name = "location", nullable = false)
    @NotBlank(message = "位置描述不能为空")
    @Size(max = 255, message = "位置描述长度不能超过255个字符")
    private String location;

    /**
     * 空间类型
     */
    @Enumerated(EnumType.STRING)
    @Column(name = "type", nullable = false, length = 50)
    @NotNull(message = "空间类型不能为空")
    private SpaceType type;

    /**
     * 容纳人数，默认1人
     */
    @Column(name = "capacity", nullable = false)
    @Min(value = 1, message = "容纳人数不能少于1人")
    @Max(value = 10000, message = "容纳人数不能超过10000人")
    private Integer capacity = 1;

    /**
     * 设备列表，文本类型
     */
    @Column(name = "equipment", columnDefinition = "TEXT")
    @Size(max = 65535, message = "设备列表长度不能超过65535个字符")
    private String equipment;

    /**
     * 详细描述
     */
    @Column(name = "description", columnDefinition = "TEXT")
    @Size(max = 65535, message = "详细描述长度不能超过65535个字符")
    private String description;

    /**
     * 使用规则
     */
    @Column(name = "rules", columnDefinition = "TEXT")
    @Size(max = 65535, message = "使用规则长度不能超过65535个字符")
    private String rules;

    /**
     * 空间状态，默认为AVAILABLE
     */
    @Enumerated(EnumType.STRING)
    @Column(name = "status", nullable = false, length = 20)
    @NotNull(message = "空间状态不能为空")
    private SpaceStatus status = SpaceStatus.AVAILABLE;

    /**
     * 每小时价格，默认0.00
     */
    @Column(name = "price_per_hour", nullable = false, precision = 10, scale = 2)
    @DecimalMin(value = "0.00", message = "每小时价格不能为负数")
    @DecimalMax(value = "99999999.99", message = "每小时价格不能超过99999999.99")
    private BigDecimal pricePerHour = BigDecimal.ZERO;

    /**
     * 可提前预约天数，默认7天
     */
    @Column(name = "advance_booking_days", nullable = false)
    @Min(value = 1, message = "可提前预约天数不能少于1天")
    @Max(value = 365, message = "可提前预约天数不能超过365天")
    private Integer advanceBookingDays = 7;

    /**
     * 最小预约时长(分钟)，默认30分钟
     */
    @Column(name = "min_booking_duration", nullable = false)
    @Min(value = 15, message = "最小预约时长不能少于15分钟")
    @Max(value = 1440, message = "最小预约时长不能超过1440分钟")
    private Integer minBookingDuration = 30;

    /**
     * 最大预约时长(分钟)，默认480分钟(8小时)
     */
    @Column(name = "max_booking_duration", nullable = false)
    @Min(value = 30, message = "最大预约时长不能少于30分钟")
    @Max(value = 1440, message = "最大预约时长不能超过1440分钟")
    private Integer maxBookingDuration = 480;

    /**
     * 每日开放时间，默认08:00:00
     */
    @Column(name = "open_time", nullable = false)
    @NotNull(message = "开放时间不能为空")
    private LocalTime openTime = LocalTime.of(8, 0);

    /**
     * 每日关闭时间，默认22:00:00
     */
    @Column(name = "close_time", nullable = false)
    @NotNull(message = "关闭时间不能为空")
    private LocalTime closeTime = LocalTime.of(22, 0);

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
     * 空间的预约记录（一对多关系）
     */
    @OneToMany(mappedBy = "space", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
    @JsonIgnore
    private List<Reservation> reservations;

    /**
     * 自动设置创建时间和更新时间
     */
    @PrePersist
    protected void onCreate() {
        LocalDateTime now = LocalDateTime.now();
        createdTime = now;
        updatedTime = now;
    }

    /**
     * 自动更新修改时间
     */
    @PreUpdate
    protected void onUpdate() {
        updatedTime = LocalDateTime.now();
    }

    /**
     * 检查空间是否可预约
     * 
     * @return 如果可预约返回true
     */
    public boolean isBookable() {
        return SpaceStatus.AVAILABLE.equals(this.status);
    }

    /**
     * 检查是否在开放时间内
     * 
     * @param time 要检查的时间
     * @return 如果在开放时间内返回true
     */
    public boolean isOpenAt(LocalTime time) {
        return !time.isBefore(openTime) && !time.isAfter(closeTime);
    }

    /**
     * 检查预约时长是否合法
     * 
     * @param durationMinutes 预约时长(分钟)
     * @return 如果时长合法返回true
     */
    public boolean isValidDuration(int durationMinutes) {
        return durationMinutes >= minBookingDuration && durationMinutes <= maxBookingDuration;
    }

    /**
     * 检查是否免费空间
     * 
     * @return 如果免费返回true
     */
    public boolean isFree() {
        return BigDecimal.ZERO.compareTo(pricePerHour) == 0;
    }

    /**
     * 计算预约费用
     * 
     * @param durationMinutes 预约时长(分钟)
     * @return 总费用
     */
    public BigDecimal calculateFee(int durationMinutes) {
        if (isFree()) {
            return BigDecimal.ZERO;
        }
        // 按小时计费，不足一小时按一小时计算
        double hours = Math.ceil(durationMinutes / 60.0);
        return pricePerHour.multiply(BigDecimal.valueOf(hours));
    }
}
