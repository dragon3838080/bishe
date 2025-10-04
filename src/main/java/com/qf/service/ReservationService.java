package com.qf.service;

import com.qf.dto.request.ReservationCreateRequest;
import com.qf.entity.Reservation;
import com.qf.entity.User;
import com.qf.entity.enums.ReservationStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * 预约业务逻辑接口
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
public interface ReservationService {

    // ===== 核心预约功能 =====

    /**
     * 创建预约（包含信誉分检查和冲突检测）
     * 
     * @param request 预约创建请求
     * @param user    当前用户
     * @return 创建的预约
     * @throws IllegalArgumentException 当预约参数无效或有冲突时
     */
    Reservation createReservation(ReservationCreateRequest request, User user);

    /**
     * 获取当前用户的预约列表
     * 
     * @param user     当前用户
     * @param pageable 分页参数
     * @param status   预约状态过滤（可选）
     * @return 用户预约分页列表
     */
    Page<Reservation> getUserReservations(User user, Pageable pageable, ReservationStatus status);

    /**
     * 根据ID获取预约详情（验证用户权限）
     * 
     * @param id   预约ID
     * @param user 当前用户
     * @return 预约详情
     */
    Reservation getReservationById(Long id, User user);

    /**
     * 取消预约
     * 
     * @param id   预约ID
     * @param user 当前用户
     * @return 是否成功取消
     */
    boolean cancelReservation(Long id, User user);

    /**
     * 用户签到
     * 
     * @param id   预约ID
     * @param user 当前用户
     * @return 是否签到成功
     */
    boolean checkIn(Long id, User user);

    /**
     * 用户签退
     * 
     * @param id   预约ID
     * @param user 当前用户
     * @return 是否签退成功
     */
    boolean checkOut(Long id, User user);

    // ===== 管理员功能 =====

    /**
     * 分页查询所有预约（管理员）
     * 
     * @param pageable 分页参数
     * @param status   状态过滤（可选）
     * @param spaceId  空间ID过滤（可选）
     * @param userId   用户ID过滤（可选）
     * @return 预约分页列表
     */
    Page<Reservation> getAllReservations(Pageable pageable, ReservationStatus status, Long spaceId, Long userId);

    /**
     * 更新预约状态（管理员）
     * 
     * @param id     预约ID
     * @param status 新状态
     * @return 是否更新成功
     */
    boolean updateReservationStatus(Long id, ReservationStatus status);

    // ===== 业务校验 =====

    /**
     * 检查用户信誉分是否足够
     * 
     * @param user 用户
     * @return 是否可以预约
     */
    boolean checkUserCreditScore(User user);

    /**
     * 检查预约时间是否冲突
     * 
     * @param spaceId              空间ID
     * @param startTime            开始时间
     * @param endTime              结束时间
     * @param excludeReservationId 排除的预约ID（编辑时使用）
     * @return 是否有冲突
     */
    boolean hasTimeConflict(Long spaceId, LocalDateTime startTime, LocalDateTime endTime, Long excludeReservationId);

    // ===== 系统维护 =====

    /**
     * 处理逾期预约（定时任务调用）
     * 
     * @return 处理的预约数量
     */
    int processOverdueReservations();

    /**
     * 发送预约提醒（定时任务调用）
     *
     * @param minutesBefore 提前分钟数
     * @return 发送的提醒数量
     */
    int sendReservationReminders(int minutesBefore);

    /**
     * 静态QR码签到（扫描桌上的物理QR码）
     *
     * @param spaceId 空间ID
     * @param userId  用户ID
     * @return 签到结果信息
     * @throws IllegalArgumentException 当签到条件不满足时
     */
    Map<String, Object> checkInWithStaticQR(Long spaceId, Long userId);
}