package com.qf.entity;

import com.qf.entity.enums.UserRole;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.AllArgsConstructor;
import lombok.EqualsAndHashCode;

import javax.persistence.*;
import javax.validation.constraints.*;
import java.time.LocalDateTime;
import java.util.List;
import com.fasterxml.jackson.annotation.JsonIgnore;

/**
 * 用户实体类
 * 对应数据库表 t_user
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Entity
@Table(name = "t_user")
@Data
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode(callSuper = false)
public class User {

    /**
     * 用户ID，主键，自增
     */
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    /**
     * 用户名，唯一，非空
     */
    @Column(name = "username", nullable = false, unique = true, length = 50)
    @NotBlank(message = "用户名不能为空")
    @Size(min = 3, max = 50, message = "用户名长度必须在3-50个字符之间")
    private String username;

    /**
     * 密码，非空
     */
    @Column(name = "password", nullable = false)
    @NotBlank(message = "密码不能为空")
    @Size(min = 6, message = "密码长度不能少于6位")
    private String password;

    /**
     * 用户角色，默认为USER
     */
    @Enumerated(EnumType.STRING)
    @Column(name = "role", nullable = false, length = 20)
    @NotNull(message = "用户角色不能为空")
    private UserRole role = UserRole.USER;

    /**
     * 信誉分，默认100分
     */
    @Column(name = "credit_score", nullable = false)
    @Min(value = 0, message = "信誉分不能为负数")
    @Max(value = 1000, message = "信誉分不能超过1000")
    private Integer creditScore = 100;

    /**
     * 真实姓名
     */
    @Column(name = "real_name", length = 50)
    @Size(max = 50, message = "真实姓名长度不能超过50个字符")
    private String realName;

    /**
     * 邮箱
     */
    @Column(name = "email", length = 100)
    @Email(message = "邮箱格式不正确")
    @Size(max = 100, message = "邮箱长度不能超过100个字符")
    private String email;

    /**
     * 电话号码
     */
    @Column(name = "phone", length = 20)
    @Pattern(regexp = "^[1][3-9][0-9]{9}$", message = "手机号格式不正确")
    private String phone;

    /**
     * 学号
     */
    @Column(name = "student_id", length = 30)
    @Size(max = 30, message = "学号长度不能超过30个字符")
    private String studentId;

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
     * 用户状态，1:正常，0:禁用
     */
    @Column(name = "status", nullable = false)
    @Min(value = 0, message = "状态值不能为负数")
    @Max(value = 1, message = "状态值只能是0或1")
    private Integer status = 1;

    /**
     * 用户的预约记录（一对多关系）
     */
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, fetch = FetchType.LAZY)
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
     * 检查用户是否为管理员
     * 
     * @return 如果是管理员返回true
     */
    public boolean isAdmin() {
        return UserRole.ADMIN.equals(this.role);
    }

    /**
     * 检查用户是否为正常状态
     * 
     * @return 如果状态正常返回true
     */
    public boolean isActive() {
        return Integer.valueOf(1).equals(this.status);
    }

    /**
     * 检查信誉分是否足够
     * 
     * @param requiredScore 需要的信誉分
     * @return 如果信誉分足够返回true
     */
    public boolean hasEnoughCredit(int requiredScore) {
        return this.creditScore >= requiredScore;
    }

    /**
     * 扣减信誉分
     * 
     * @param points 扣减的分数
     */
    public void deductCredit(int points) {
        this.creditScore = Math.max(0, this.creditScore - points);
    }

    /**
     * 增加信誉分
     * 
     * @param points 增加的分数
     */
    public void addCredit(int points) {
        this.creditScore = Math.min(1000, this.creditScore + points);
    }
}
