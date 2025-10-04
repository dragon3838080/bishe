package com.qf.task;

import com.qf.entity.Reservation;
import com.qf.entity.enums.ReservationStatus;
import com.qf.repository.ReservationRepository;
import com.qf.service.UserService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 预约清理定时任务
 * 处理逾期预约和相关信誉分扣减
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@Component
public class ReservationCleanupTask {

    @Autowired
    private ReservationRepository reservationRepository;

    @Autowired
    private UserService userService;

    // 逾期预约信誉分惩罚
    private static final int CREDIT_PENALTY_OVERDUE = 10;
    // 长时间逾期的额外惩罚
    private static final int CREDIT_PENALTY_LONG_OVERDUE = 20;

    /**
     * 每分钟执行一次的逾期预约清理任务
     */
    @Scheduled(fixedRate = 60000) // 每60秒执行一次
    @Transactional
    public void processOverdueReservations() {
        try {
            log.debug("开始执行逾期预约清理任务");

            LocalDateTime now = LocalDateTime.now();

            // 查找所有超时的待使用预约（预约开始时间+15分钟后仍未签到）
            LocalDateTime cutoffTime = now.minusMinutes(15);
            List<Reservation> overdueReservations = reservationRepository
                    .findPendingReservationsBeforeTime(cutoffTime);

            if (overdueReservations.isEmpty()) {
                log.debug("无逾期预约需要处理");
                return;
            }

            int processedCount = 0;
            int totalPenalty = 0;

            for (Reservation reservation : overdueReservations) {
                try {
                    processOverdueReservation(reservation, now);
                    processedCount++;
                    totalPenalty += CREDIT_PENALTY_OVERDUE;
                } catch (Exception e) {
                    log.error("处理逾期预约失败: reservationId={}", reservation.getId(), e);
                }
            }

            log.info("逾期预约清理完成: 处理数量={}, 总扣分={}", processedCount, totalPenalty);

        } catch (Exception e) {
            log.error("逾期预约清理任务执行失败", e);
        }
    }

    /**
     * 每小时执行一次的长时间逾期预约清理
     */
    // @Scheduled(fixedRate = 3600000) // 每小时执行一次 - 临时禁用
    @Transactional
    public void processLongOverdueReservations() {
        try {
            log.info("开始执行长时间逾期预约清理任务");

            LocalDateTime cutoffTime = LocalDateTime.now().minusHours(24); // 24小时前

            // 查找超过24小时的逾期预约
            // 使用现有的方法查找逾期预约，然后在代码中过滤
            List<Reservation> allOverdueReservations = reservationRepository
                    .findByStatus(ReservationStatus.OVERDUE);

            List<Reservation> longOverdueReservations = allOverdueReservations.stream()
                    .filter(r -> r.getStartTime().isBefore(cutoffTime))
                    .collect(java.util.stream.Collectors.toList());

            if (longOverdueReservations.isEmpty()) {
                log.info("无长时间逾期预约需要处理");
                return;
            }

            int processedCount = 0;
            int totalExtraPenalty = 0;

            for (Reservation reservation : longOverdueReservations) {
                try {
                    processLongOverdueReservation(reservation);
                    processedCount++;
                    totalExtraPenalty += CREDIT_PENALTY_LONG_OVERDUE;
                } catch (Exception e) {
                    log.error("处理长时间逾期预约失败: reservationId={}", reservation.getId(), e);
                }
            }

            log.info("长时间逾期预约清理完成: 处理数量={}, 总额外扣分={}", processedCount, totalExtraPenalty);

        } catch (Exception e) {
            log.error("长时间逾期预约清理任务执行失败", e);
        }
    }

    /**
     * 每天凌晨清理已完成的预约记录中的敏感信息
     */
    @Scheduled(cron = "0 0 2 * * ?") // 每天凌晨2点执行
    public void cleanupCompletedReservations() {
        try {
            log.info("开始执行已完成预约清理任务");

            LocalDateTime cutoffTime = LocalDateTime.now().minusDays(30); // 30天前

            // 这里可以添加清理30天前已完成预约的逻辑
            // 例如：归档到历史表、清理敏感信息等

            log.info("已完成预约清理任务执行完成");

        } catch (Exception e) {
            log.error("已完成预约清理任务执行失败", e);
        }
    }

    /**
     * 处理单个逾期预约
     * 
     * @param reservation 预约记录
     * @param now         当前时间
     */
    private void processOverdueReservation(Reservation reservation, LocalDateTime now) {
        log.info("处理逾期预约: reservationId={}, userId={}, startTime={}",
                reservation.getId(), reservation.getUser().getId(), reservation.getStartTime());

        // 1. 更新预约状态为逾期
        reservation.setStatus(ReservationStatus.OVERDUE);
        reservationRepository.save(reservation);

        // 2. 扣减用户信誉分
        Long userId = reservation.getUser().getId();
        // TODO: 实现扣减用户信誉分的方法
        // boolean penaltyApplied = userService.deductUserCreditScore(userId,
        // CREDIT_PENALTY_OVERDUE);
        boolean penaltyApplied = false;

        if (penaltyApplied) {
            log.info("逾期预约处理完成并扣减信誉分: reservationId={}, userId={}, penalty={}",
                    reservation.getId(), userId, CREDIT_PENALTY_OVERDUE);
        } else {
            log.warn("逾期预约状态已更新但信誉分扣减失败: reservationId={}, userId={}",
                    reservation.getId(), userId);
        }

        // 3. 可以在这里添加通知逻辑
        // notificationService.sendOverdueNotification(reservation);
    }

    /**
     * 处理长时间逾期预约
     * 
     * @param reservation 预约记录
     */
    private void processLongOverdueReservation(Reservation reservation) {
        log.info("处理长时间逾期预约: reservationId={}, userId={}",
                reservation.getId(), reservation.getUser().getId());

        // 对长时间逾期的用户额外扣分
        Long userId = reservation.getUser().getId();
        // TODO: 实现扣减用户信誉分的方法
        // boolean extraPenaltyApplied = userService.deductUserCreditScore(userId,
        // CREDIT_PENALTY_LONG_OVERDUE);
        boolean extraPenaltyApplied = false;

        if (extraPenaltyApplied) {
            log.info("长时间逾期额外扣分完成: reservationId={}, userId={}, extraPenalty={}",
                    reservation.getId(), userId, CREDIT_PENALTY_LONG_OVERDUE);
        } else {
            log.warn("长时间逾期额外扣分失败: reservationId={}, userId={}",
                    reservation.getId(), userId);
        }

        // 可以考虑暂时禁用用户预约权限
        // userService.suspendUserReservationPrivilege(userId, 7); // 禁用7天
    }

    /**
     * 手动触发逾期预约清理（用于管理员操作或测试）
     */
    public int manualCleanupOverdueReservations() {
        log.info("手动触发逾期预约清理");

        LocalDateTime now = LocalDateTime.now();
        List<Reservation> overdueReservations = reservationRepository
                .findPendingReservationsBeforeTime(now);

        int processedCount = 0;
        for (Reservation reservation : overdueReservations) {
            try {
                processOverdueReservation(reservation, now);
                processedCount++;
            } catch (Exception e) {
                log.error("手动处理逾期预约失败: reservationId={}", reservation.getId(), e);
            }
        }

        log.info("手动逾期预约清理完成: 处理数量={}", processedCount);
        return processedCount;
    }

    /**
     * 获取当前逾期预约统计信息
     */
    public OverdueStatistics getOverdueStatistics() {
        LocalDateTime now = LocalDateTime.now();

        // 当前逾期的预约
        List<Reservation> currentOverdue = reservationRepository
                .findPendingReservationsBeforeTime(now);

        // 历史逾期的预约
        List<Reservation> historicalOverdueList = reservationRepository
                .findByStatus(ReservationStatus.OVERDUE);
        int historicalOverdue = historicalOverdueList.size();

        return new OverdueStatistics(currentOverdue.size(), historicalOverdue);
    }

    /**
     * 逾期统计信息
     */
    public static class OverdueStatistics {
        private final int currentOverdueCount;
        private final int totalOverdueCount;

        public OverdueStatistics(int currentOverdueCount, int totalOverdueCount) {
            this.currentOverdueCount = currentOverdueCount;
            this.totalOverdueCount = totalOverdueCount;
        }

        public int getCurrentOverdueCount() {
            return currentOverdueCount;
        }

        public int getTotalOverdueCount() {
            return totalOverdueCount;
        }
    }
}
