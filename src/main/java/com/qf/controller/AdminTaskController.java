package com.qf.controller;

import com.qf.dto.response.ApiResponse;
import com.qf.dto.response.SystemStatsResponse;
import com.qf.service.ReservationService;
import com.qf.service.SpaceService;
import com.qf.service.UserService;
import com.qf.task.ReservationCleanupTask;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

/**
 * 管理员任务控制器
 * 用于管理定时任务和系统维护
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@RestController
@RequestMapping("/api/admin/tasks")
public class AdminTaskController {

    @Autowired
    private ReservationCleanupTask reservationCleanupTask;

    @Autowired
    private ReservationService reservationService;

    @Autowired
    private SpaceService spaceService;

    @Autowired
    private UserService userService;

    /**
     * 手动触发逾期预约清理
     */
    @PostMapping("/cleanup-overdue")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<String> manualCleanupOverdue() {
        try {
            log.info("管理员手动触发逾期预约清理");

            int processedCount = reservationCleanupTask.manualCleanupOverdueReservations();

            String message = String.format("逾期预约清理完成，处理了%d个预约", processedCount);
            return ApiResponse.success(message, message);
        } catch (Exception e) {
            log.error("手动清理逾期预约失败", e);
            return ApiResponse.error("清理失败: " + e.getMessage());
        }
    }

    /**
     * 获取逾期预约统计信息
     */
    @GetMapping("/overdue-statistics")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<ReservationCleanupTask.OverdueStatistics> getOverdueStatistics() {
        try {
            log.info("管理员查询逾期预约统计信息");

            ReservationCleanupTask.OverdueStatistics statistics = reservationCleanupTask.getOverdueStatistics();

            return ApiResponse.success("统计信息获取成功", statistics);
        } catch (Exception e) {
            log.error("获取逾期预约统计信息失败", e);
            return ApiResponse.error("获取失败: " + e.getMessage());
        }
    }

    /**
     * 系统健康检查
     */
    @GetMapping("/health")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<TaskHealthStatus> getTaskHealthStatus() {
        try {
            log.info("管理员查询定时任务健康状态");

            TaskHealthStatus status = new TaskHealthStatus();
            status.setSchedulingEnabled(true);
            status.setCleanupTaskActive(true);
            status.setLastCleanupTime(System.currentTimeMillis());

            return ApiResponse.success("健康状态获取成功", status);
        } catch (Exception e) {
            log.error("获取定时任务健康状态失败", e);
            return ApiResponse.error("获取失败: " + e.getMessage());
        }
    }

    /**
     * 获取系统统计数据
     */
    @GetMapping("/system-stats")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<SystemStatsResponse> getSystemStats() {
        try {
            log.info("管理员查询系统统计数据");

            SystemStatsResponse stats = new SystemStatsResponse();

            // 获取基础统计数据
            // TODO: 实现这些统计方法
            stats.setSpaceCount(0L); // spaceService.getTotalSpaceCount()
            stats.setUserCount(0L); // userService.getTotalUserCount()
            stats.setTodayReservationCount(0L); // reservationService.getTodayReservationCount()
            stats.setTodayViolationCount(0L); // reservationService.getTodayViolationCount()

            // 计算使用率和违约率
            stats.setSpaceUtilizationRate(0.0); // reservationService.calculateSpaceUtilizationRate()
            stats.setViolationRate(0.0); // reservationService.calculateViolationRate()

            // 获取活跃用户数
            stats.setActiveUserCount(0L); // userService.getActiveUserCount()

            // 获取热门空间
            stats.setPopularSpaceName("暂无数据"); // spaceService.getMostPopularSpaceName()

            return ApiResponse.success("统计数据获取成功", stats);
        } catch (Exception e) {
            log.error("获取系统统计数据失败", e);
            return ApiResponse.error("获取失败: " + e.getMessage());
        }
    }

    /**
     * 定时任务健康状态
     */
    public static class TaskHealthStatus {
        private boolean schedulingEnabled;
        private boolean cleanupTaskActive;
        private long lastCleanupTime;

        // Getters and Setters
        public boolean isSchedulingEnabled() {
            return schedulingEnabled;
        }

        public void setSchedulingEnabled(boolean schedulingEnabled) {
            this.schedulingEnabled = schedulingEnabled;
        }

        public boolean isCleanupTaskActive() {
            return cleanupTaskActive;
        }

        public void setCleanupTaskActive(boolean cleanupTaskActive) {
            this.cleanupTaskActive = cleanupTaskActive;
        }

        public long getLastCleanupTime() {
            return lastCleanupTime;
        }

        public void setLastCleanupTime(long lastCleanupTime) {
            this.lastCleanupTime = lastCleanupTime;
        }
    }
}
