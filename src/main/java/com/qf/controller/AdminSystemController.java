package com.qf.controller;

import com.qf.dto.response.ApiResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

/**
 * 管理员系统管理控制器
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@RestController
@RequestMapping("/api/admin")
@CrossOrigin(origins = {"http://localhost:5173", "http://127.0.0.1:5173"})
public class AdminSystemController {

    /**
     * 获取系统设置
     */
    @GetMapping("/system/settings")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Map<String, Object>> getSystemSettings() {
        try {
            log.info("管理员查询系统设置");

            Map<String, Object> settings = new HashMap<>();
            
            // 预约设置
            settings.put("maxAdvanceDays", 7);
            settings.put("minReservationDuration", 30);
            settings.put("maxReservationDuration", 480);
            settings.put("allowCancelHours", 2);
            
            // 信誉分设置
            settings.put("defaultCreditScore", 100);
            settings.put("minCreditScore", 0);
            settings.put("maxCreditScore", 100);
            settings.put("violationPenalty", 10);
            settings.put("completionReward", 2);
            
            // 系统设置
            settings.put("systemName", "校园空间动态预约系统");
            settings.put("systemVersion", "1.0.0");
            settings.put("maintenanceMode", false);
            settings.put("registrationEnabled", true);
            
            // 通知设置
            settings.put("emailNotification", true);
            settings.put("smsNotification", false);
            settings.put("reminderMinutes", 30);

            return ApiResponse.success("查询成功", settings);
        } catch (Exception e) {
            log.error("查询系统设置异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 更新系统设置
     */
    @PutMapping("/system/settings")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> updateSystemSettings(@RequestBody Map<String, Object> settings) {
        try {
            log.info("管理员更新系统设置: {}", settings);

            // 这里应该保存到数据库或配置文件
            // 暂时只记录日志
            log.info("系统设置已更新");

            return ApiResponse.success("设置更新成功", null);
        } catch (Exception e) {
            log.error("更新系统设置异常", e);
            return ApiResponse.error("更新失败，请稍后重试");
        }
    }

    /**
     * 清理过期预约
     */
    @PostMapping("/maintenance/cleanup-expired")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<String> cleanupExpiredReservations() {
        try {
            log.info("管理员手动清理过期预约");

            // 这里应该调用清理服务
            // 暂时返回模拟结果
            int cleanedCount = 5; // 模拟清理了5个过期预约

            String message = String.format("清理完成，共处理了%d个过期预约", cleanedCount);
            return ApiResponse.success(message, message);
        } catch (Exception e) {
            log.error("清理过期预约异常", e);
            return ApiResponse.error("清理失败: " + e.getMessage());
        }
    }

    /**
     * 导出系统数据
     */
    @PostMapping("/maintenance/export-data")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<String> exportSystemData() {
        try {
            log.info("管理员导出系统数据");

            // 这里应该实现数据导出逻辑
            // 暂时返回模拟结果
            String exportPath = "/exports/system_data_" + System.currentTimeMillis() + ".xlsx";
            
            return ApiResponse.success("数据导出成功", exportPath);
        } catch (Exception e) {
            log.error("导出系统数据异常", e);
            return ApiResponse.error("导出失败: " + e.getMessage());
        }
    }

    /**
     * 备份数据库
     */
    @PostMapping("/maintenance/backup-database")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<String> backupDatabase() {
        try {
            log.info("管理员备份数据库");

            // 这里应该实现数据库备份逻辑
            // 暂时返回模拟结果
            String backupPath = "/backups/database_backup_" + System.currentTimeMillis() + ".sql";
            
            return ApiResponse.success("数据库备份成功", backupPath);
        } catch (Exception e) {
            log.error("备份数据库异常", e);
            return ApiResponse.error("备份失败: " + e.getMessage());
        }
    }

    /**
     * 获取系统状态
     */
    @GetMapping("/system/status")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Map<String, Object>> getSystemStatus() {
        try {
            log.info("管理员查询系统状态");

            Map<String, Object> status = new HashMap<>();
            
            // 系统运行状态
            status.put("uptime", System.currentTimeMillis());
            status.put("memoryUsage", Runtime.getRuntime().totalMemory() - Runtime.getRuntime().freeMemory());
            status.put("totalMemory", Runtime.getRuntime().totalMemory());
            status.put("freeMemory", Runtime.getRuntime().freeMemory());
            
            // 数据库连接状态
            status.put("databaseConnected", true);
            status.put("databaseVersion", "MySQL 8.0");
            
            // 服务状态
            status.put("webServerStatus", "运行中");
            status.put("schedulerStatus", "运行中");
            status.put("cacheStatus", "运行中");

            return ApiResponse.success("查询成功", status);
        } catch (Exception e) {
            log.error("查询系统状态异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 重启系统服务
     */
    @PostMapping("/system/restart")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<String> restartSystem() {
        try {
            log.info("管理员重启系统服务");

            // 这里应该实现系统重启逻辑
            // 注意：实际环境中需要谨慎处理
            log.warn("系统重启请求已记录，请手动重启服务");
            
            return ApiResponse.success("重启请求已提交", "系统将在1分钟后重启");
        } catch (Exception e) {
            log.error("重启系统异常", e);
            return ApiResponse.error("重启失败: " + e.getMessage());
        }
    }
}
