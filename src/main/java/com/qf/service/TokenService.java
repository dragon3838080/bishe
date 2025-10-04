package com.qf.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

/**
 * Token管理服务
 * 用于管理QR码Token和管理员生成的验证码Token
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@Service
public class TokenService {

    // Token存储（生产环境应使用Redis）
    private final ConcurrentHashMap<String, TokenInfo> tokenStore = new ConcurrentHashMap<>();
    private final ScheduledExecutorService scheduler = Executors.newScheduledThreadPool(1);

    // Token信息内部类
    public static class TokenInfo {
        private final Long reservationId;
        private final LocalDateTime expiresAt;
        private final Long userId;
        private final String tokenType; // "QR" 或 "ADMIN"

        public TokenInfo(Long reservationId, LocalDateTime expiresAt, Long userId, String tokenType) {
            this.reservationId = reservationId;
            this.expiresAt = expiresAt;
            this.userId = userId;
            this.tokenType = tokenType;
        }

        public boolean isExpired() {
            return LocalDateTime.now().isAfter(expiresAt);
        }

        public Long getReservationId() {
            return reservationId;
        }

        public LocalDateTime getExpiresAt() {
            return expiresAt;
        }

        public Long getUserId() {
            return userId;
        }

        public String getTokenType() {
            return tokenType;
        }
    }

    // 启动定时清理过期token的任务
    public TokenService() {
        scheduler.scheduleAtFixedRate(() -> {
            int removedCount = 0;
            for (String key : tokenStore.keySet()) {
                TokenInfo tokenInfo = tokenStore.get(key);
                if (tokenInfo != null && tokenInfo.isExpired()) {
                    tokenStore.remove(key);
                    removedCount++;
                }
            }
            if (removedCount > 0) {
                log.debug("清理了{}个过期token", removedCount);
            }
        }, 1, 1, TimeUnit.MINUTES);
    }

    /**
     * 存储QR码Token
     */
    public void storeQRToken(String token, Long reservationId, LocalDateTime expiresAt, Long userId) {
        TokenInfo tokenInfo = new TokenInfo(reservationId, expiresAt, userId, "QR");
        tokenStore.put(token, tokenInfo);
        log.debug("存储QR码Token: token={}, reservationId={}, userId={}",
                token.substring(0, 8) + "...", reservationId, userId);
    }

    /**
     * 存储管理员生成的Token
     */
    public void storeAdminToken(String token, Long reservationId, LocalDateTime expiresAt) {
        // 管理员生成的token不绑定特定用户，userId设为null
        TokenInfo tokenInfo = new TokenInfo(reservationId, expiresAt, null, "ADMIN");
        tokenStore.put(token, tokenInfo);
        // 安全地截取token用于日志显示
        String maskedToken = token.length() > 3 ? token.substring(0, Math.min(token.length(), 3)) + "..." : token;
        log.debug("存储管理员Token: token={}, reservationId={}", maskedToken, reservationId);
    }

    /**
     * 验证Token
     */
    public TokenInfo validateToken(String token) {
        if (token == null || token.trim().isEmpty()) {
            return null;
        }

        TokenInfo tokenInfo = tokenStore.get(token);
        if (tokenInfo == null) {
            log.warn("Token不存在: {}", token.substring(0, Math.min(8, token.length())) + "...");
            return null;
        }

        if (tokenInfo.isExpired()) {
            log.warn("Token已过期: {}", token.substring(0, Math.min(8, token.length())) + "...");
            tokenStore.remove(token); // 清理过期token
            return null;
        }

        return tokenInfo;
    }

    /**
     * 移除Token（一次性使用）
     */
    public void removeToken(String token) {
        TokenInfo removed = tokenStore.remove(token);
        if (removed != null) {
            log.debug("移除Token: token={}, type={}",
                    token.substring(0, Math.min(8, token.length())) + "...", removed.getTokenType());
        }
    }

    /**
     * 获取Token信息（不移除）
     */
    public TokenInfo getTokenInfo(String token) {
        return tokenStore.get(token);
    }

    /**
     * 清理指定预约的所有Token
     */
    public void clearTokensForReservation(Long reservationId) {
        int removedCount = 0;
        for (String key : tokenStore.keySet()) {
            TokenInfo tokenInfo = tokenStore.get(key);
            if (tokenInfo != null && reservationId.equals(tokenInfo.getReservationId())) {
                tokenStore.remove(key);
                removedCount++;
            }
        }
        if (removedCount > 0) {
            log.debug("清理了预约{}的{}个token", reservationId, removedCount);
        }
    }

    /**
     * 获取当前存储的Token数量
     */
    public int getTokenCount() {
        return tokenStore.size();
    }

    /**
     * 生成简单的数字验证码
     */
    public String generateSimpleToken() {
        // 生成6位数字验证码
        return String.format("%06d", (int) (Math.random() * 1000000));
    }

    /**
     * 生成UUID Token
     */
    public String generateUUIDToken() {
        return java.util.UUID.randomUUID().toString();
    }
}
