package com.qf.service.impl;

import com.qf.dto.request.ReservationCreateRequest;
import com.qf.entity.Reservation;
import com.qf.entity.Space;
import com.qf.entity.User;
import com.qf.entity.enums.ReservationStatus;
import com.qf.entity.enums.SpaceStatus;
import com.qf.repository.ReservationRepository;
import com.qf.repository.SpaceRepository;
import com.qf.repository.UserRepository;
import com.qf.service.ReservationService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.persistence.criteria.Predicate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 预约业务逻辑实现类
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@Service
@Transactional
public class ReservationServiceImpl implements ReservationService {

    @Autowired
    private ReservationRepository reservationRepository;

    @Autowired
    private SpaceRepository spaceRepository;

    @Autowired
    private UserRepository userRepository;

    // 最低信誉分要求
    private static final int MIN_CREDIT_SCORE = 60;

    // ===== 核心预约功能 =====

    @Override
    public Reservation createReservation(ReservationCreateRequest request, User user) {
        log.info("用户创建预约: userId={}, spaceId={}, startTime={}, endTime={}",
                user.getId(), request.getSpaceId(), request.getStartTime(), request.getEndTime());

        // 1. 基本参数校验
        if (!request.isTimeValid()) {
            throw new IllegalArgumentException("预约时间无效：结束时间必须晚于开始时间");
        }

        if (request.getStartTime().isBefore(LocalDateTime.now())) {
            throw new IllegalArgumentException("预约开始时间不能早于当前时间");
        }

        // 2. 检查用户信誉分
        if (!checkUserCreditScore(user)) {
            throw new IllegalArgumentException("信誉分不足，无法预约（需要至少" + MIN_CREDIT_SCORE + "分）");
        }

        // 3. 检查空间是否存在且可用
        Space space = spaceRepository.findById(request.getSpaceId())
                .orElseThrow(() -> new IllegalArgumentException("空间不存在"));

        if (space.getStatus() != SpaceStatus.AVAILABLE) {
            throw new IllegalArgumentException("空间当前不可用");
        }

        // 4. 检查预约时长是否合理
        long durationMinutes = request.getDurationMinutes();
        if (!space.isValidDuration((int) durationMinutes)) {
            throw new IllegalArgumentException(
                    String.format("预约时长不符合要求，应在%d-%d分钟之间",
                            space.getMinBookingDuration(), space.getMaxBookingDuration()));
        }

        // 5. 检查容量是否足够
        if (request.getParticipantsCount() > space.getCapacity()) {
            throw new IllegalArgumentException("参与人数超过空间容量限制");
        }

        // 6. 检查时间冲突
        if (hasTimeConflict(request.getSpaceId(), request.getStartTime(), request.getEndTime(), null)) {
            throw new IllegalArgumentException("预约时间与现有预约冲突");
        }

        // 7. 检查是否在空间开放时间内
        if (!space.isOpenAt(request.getStartTime().toLocalTime()) ||
                !space.isOpenAt(request.getEndTime().toLocalTime())) {
            throw new IllegalArgumentException(
                    String.format("预约时间必须在开放时间内（%s - %s）",
                            space.getOpenTime(), space.getCloseTime()));
        }

        // 8. 创建预约
        Reservation reservation = new Reservation();
        reservation.setUser(user);
        reservation.setSpace(space);
        reservation.setStartTime(request.getStartTime());
        reservation.setEndTime(request.getEndTime());
        reservation.setPurpose(request.getPurpose());
        reservation.setParticipantsCount(request.getParticipantsCount());
        reservation.setRemark(request.getRemark());
        reservation.setStatus(ReservationStatus.PENDING);

        // 计算费用
        reservation.setTotalFee(space.calculateFee((int) durationMinutes));

        Reservation savedReservation = reservationRepository.save(reservation);
        log.info("预约创建成功: reservationId={}", savedReservation.getId());

        return savedReservation;
    }

    @Override
    public Page<Reservation> getUserReservations(User user, Pageable pageable, ReservationStatus status) {
        log.info("查询用户预约列表: userId={}, status={}", user.getId(), status);

        if (status != null) {
            return reservationRepository.findByUserAndStatus(user, status, pageable);
        } else {
            return reservationRepository.findByUser(user, pageable);
        }
    }

    @Override
    public Reservation getReservationById(Long id, User user) {
        log.info("查询预约详情: id={}, userId={}, userRole={}", id, user.getId(), user.getRole());

        Reservation reservation = reservationRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("预约不存在"));

        // 验证用户权限：预约创建者或管理员可以访问
        if (!reservation.getUser().getId().equals(user.getId()) && !user.getRole().name().equals("ADMIN")) {
            throw new IllegalArgumentException("无权访问此预约");
        }

        return reservation;
    }

    @Override
    public boolean cancelReservation(Long id, User user) {
        log.info("用户取消预约: id={}, userId={}", id, user.getId());

        Reservation reservation = getReservationById(id, user);

        // 只有待确认或进行中的预约可以取消
        if (reservation.getStatus() != ReservationStatus.PENDING &&
                reservation.getStatus() != ReservationStatus.ACTIVE) {
            throw new IllegalArgumentException("当前状态的预约无法取消");
        }

        // 检查是否可以取消（例如开始前30分钟内不能取消）
        if (reservation.getStartTime().isBefore(LocalDateTime.now().plusMinutes(30))) {
            throw new IllegalArgumentException("开始前30分钟内无法取消预约");
        }

        reservation.setStatus(ReservationStatus.CANCELLED);
        reservationRepository.save(reservation);

        log.info("预约取消成功: id={}", id);
        return true;
    }

    @Override
    public boolean checkIn(Long id, User user) {
        log.info("用户签到: id={}, userId={}", id, user.getId());

        Reservation reservation = getReservationById(id, user);

        if (reservation.getStatus() != ReservationStatus.PENDING) {
            throw new IllegalArgumentException("只有待确认的预约可以签到");
        }

        LocalDateTime now = LocalDateTime.now();

        // 检查签到时间（允许提前15分钟签到）
        if (now.isBefore(reservation.getStartTime().minusMinutes(15))) {
            throw new IllegalArgumentException("签到时间过早，请在开始前15分钟内签到");
        }

        // 检查是否超时（开始后30分钟内仍可签到）
        if (now.isAfter(reservation.getStartTime().plusMinutes(30))) {
            throw new IllegalArgumentException("签到时间过晚，预约已失效");
        }

        reservation.setStatus(ReservationStatus.ACTIVE);
        reservation.setCheckInTime(now);
        reservationRepository.save(reservation);

        log.info("用户签到成功: id={}", id);
        return true;
    }

    @Override
    public boolean checkOut(Long id, User user) {
        log.info("用户签退: id={}, userId={}", id, user.getId());

        Reservation reservation = getReservationById(id, user);

        if (reservation.getStatus() != ReservationStatus.ACTIVE) {
            throw new IllegalArgumentException("只有进行中的预约可以签退");
        }

        reservation.setStatus(ReservationStatus.COMPLETED);
        reservation.setCheckOutTime(LocalDateTime.now());
        reservationRepository.save(reservation);

        log.info("用户签退成功: id={}", id);
        return true;
    }

    // ===== 管理员功能 =====

    @Override
    public Page<Reservation> getAllReservations(Pageable pageable, ReservationStatus status, Long spaceId,
            Long userId) {
        log.info("管理员查询预约列表: status={}, spaceId={}, userId={}", status, spaceId, userId);

        Specification<Reservation> spec = (root, query, criteriaBuilder) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (status != null) {
                predicates.add(criteriaBuilder.equal(root.get("status"), status));
            }

            if (spaceId != null) {
                predicates.add(criteriaBuilder.equal(root.get("space").get("id"), spaceId));
            }

            if (userId != null) {
                predicates.add(criteriaBuilder.equal(root.get("user").get("id"), userId));
            }

            return criteriaBuilder.and(predicates.toArray(new Predicate[0]));
        };

        return reservationRepository.findAll(spec, pageable);
    }

    @Override
    public boolean updateReservationStatus(Long id, ReservationStatus status) {
        log.info("管理员更新预约状态: id={}, status={}", id, status);

        Reservation reservation = reservationRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("预约不存在"));

        reservation.setStatus(status);
        reservationRepository.save(reservation);

        log.info("预约状态更新成功: id={}", id);
        return true;
    }

    // ===== 业务校验 =====

    @Override
    public boolean checkUserCreditScore(User user) {
        return user.getCreditScore() >= MIN_CREDIT_SCORE;
    }

    @Override
    public boolean hasTimeConflict(Long spaceId, LocalDateTime startTime, LocalDateTime endTime,
            Long excludeReservationId) {
        log.debug("检查时间冲突: spaceId={}, startTime={}, endTime={}, excludeId={}",
                spaceId, startTime, endTime, excludeReservationId);

        List<Reservation> conflictingReservations = reservationRepository
                .findConflictingReservations(spaceId, startTime, endTime);

        // 如果有排除的预约ID，从结果中移除
        if (excludeReservationId != null) {
            conflictingReservations.removeIf(r -> r.getId().equals(excludeReservationId));
        }

        boolean hasConflict = !conflictingReservations.isEmpty();
        log.debug("时间冲突检查结果: spaceId={}, hasConflict={}, conflictCount={}",
                spaceId, hasConflict, conflictingReservations.size());

        return hasConflict;
    }

    // ===== 系统维护 =====

    @Override
    public int processOverdueReservations() {
        log.info("开始处理逾期预约");

        LocalDateTime cutoffTime = LocalDateTime.now();
        List<Reservation> overdueReservations = reservationRepository
                .findPendingReservationsBeforeTime(cutoffTime);

        int processedCount = 0;
        for (Reservation reservation : overdueReservations) {
            reservation.setStatus(ReservationStatus.OVERDUE);
            reservationRepository.save(reservation);
            processedCount++;

            log.debug("预约标记为逾期: id={}, userId={}",
                    reservation.getId(), reservation.getUser().getId());
        }

        log.info("逾期预约处理完成: processedCount={}", processedCount);
        return processedCount;
    }

    @Override
    public int sendReservationReminders(int minutesBefore) {
        log.info("开始发送预约提醒: minutesBefore={}", minutesBefore);

        LocalDateTime reminderTime = LocalDateTime.now().plusMinutes(minutesBefore);

        // 查找即将开始的预约
        List<Reservation> upcomingReservations = reservationRepository
                .findByStatusAndStartTimeBetween(
                        ReservationStatus.PENDING,
                        reminderTime.minusMinutes(5),
                        reminderTime.plusMinutes(5));

        int sentCount = 0;
        for (Reservation reservation : upcomingReservations) {
            // 这里可以集成短信或邮件服务发送提醒
            log.info("发送预约提醒: userId={}, reservationId={}, startTime={}",
                    reservation.getUser().getId(), reservation.getId(), reservation.getStartTime());
            sentCount++;
        }

        log.info("预约提醒发送完成: sentCount={}", sentCount);
        return sentCount;
    }

    @Override
    public Map<String, Object> checkInWithStaticQR(Long spaceId, Long userId) {
        log.info("静态QR码签到: spaceId={}, userId={}", spaceId, userId);

        // 1. 验证空间是否存在
        Space space = spaceRepository.findById(spaceId)
                .orElseThrow(() -> new IllegalArgumentException("空间不存在"));

        // 2. 获取用户信息
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("用户不存在"));

        // 3. 查找用户当前有效的预约
        LocalDateTime now = LocalDateTime.now();
        List<Reservation> userReservations = reservationRepository.findByUserIdAndStatus(userId,
                ReservationStatus.PENDING);

        Reservation targetReservation = null;
        for (Reservation reservation : userReservations) {
            // 检查是否是同一个空间的预约
            if (reservation.getSpace().getId().equals(spaceId)) {
                // 检查是否在签到时间范围内（提前15分钟到开始后30分钟）
                LocalDateTime earliestCheckIn = reservation.getStartTime().minusMinutes(15);
                LocalDateTime latestCheckIn = reservation.getStartTime().plusMinutes(30);

                if (now.isAfter(earliestCheckIn) && now.isBefore(latestCheckIn)) {
                    targetReservation = reservation;
                    break;
                }
            }
        }

        if (targetReservation == null) {
            throw new IllegalArgumentException("您在此空间没有可签到的预约，或不在签到时间范围内");
        }

        // 4. 执行签到
        targetReservation.setStatus(ReservationStatus.ACTIVE);
        targetReservation.setCheckInTime(now);
        reservationRepository.save(targetReservation);

        // 5. 更新用户信誉分（签到奖励）
        user.setCreditScore(user.getCreditScore() + 5);
        userRepository.save(user);

        // 6. 构建返回结果
        Map<String, Object> result = new HashMap<>();
        result.put("message", "签到成功");
        result.put("spaceName", space.getName());
        result.put("spaceLocation", space.getLocation());
        result.put("checkInTime", now);
        result.put("reservationId", targetReservation.getId());
        result.put("creditScore", user.getCreditScore());
        result.put("creditRewarded", true);
        result.put("rewardPoints", 5);

        log.info("静态QR码签到成功: reservationId={}, userId={}, spaceId={}",
                targetReservation.getId(), userId, spaceId);

        return result;
    }
}