package com.qf.controller;

import com.qf.dto.response.PageResponse;
import com.qf.dto.response.ApiResponse;
import com.qf.dto.ReservationDTO;
import com.qf.entity.Reservation;
import com.qf.entity.enums.ReservationStatus;
import com.qf.service.ReservationService;
import com.qf.repository.ReservationRepository;
import com.qf.dto.request.TokenRequest;
import com.qf.dto.response.TokenResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

/**
 * 管理员预约管理控制器
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@RestController
@RequestMapping("/api/admin")
@CrossOrigin(origins = { "http://localhost:5173", "http://127.0.0.1:5173" })
public class AdminReservationController {

    @Autowired
    private ReservationService reservationService;

    @Autowired
    private com.qf.service.TokenService tokenService;

    @Autowired
    private ReservationRepository reservationRepository;

    /**
     * 获取所有预约（管理员）
     */
    @GetMapping("/reservations")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<PageResponse<ReservationDTO>> getAllReservations(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) ReservationStatus status,
            @RequestParam(required = false) Long spaceId,
            @RequestParam(required = false) Long userId) {
        try {
            log.info("管理员查询预约列表: page={}, size={}, status={}, spaceId={}, userId={}",
                    page, size, status, spaceId, userId);

            Pageable pageable = PageRequest.of(page, size, Sort.by("createdTime").descending());
            Page<Reservation> reservationPage = reservationService.getAllReservations(pageable, status, spaceId,
                    userId);

            // 转换为DTO，避免懒加载序列化问题
            java.util.List<ReservationDTO> dtoList = reservationPage.getContent().stream()
                    .map(this::convertToDTO)
                    .collect(java.util.stream.Collectors.toList());

            PageResponse<ReservationDTO> pageResponse = PageResponse.of(
                    dtoList,
                    page,
                    size,
                    reservationPage.getTotalElements());

            return ApiResponse.success("查询成功", pageResponse);
        } catch (Exception e) {
            log.error("管理员查询预约列表异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 通过预约（管理员）
     */
    @PutMapping("/reservations/{id}/approve")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> approveReservation(@PathVariable Long id) {
        try {
            log.info("管理员通过预约: id={}", id);

            boolean success = reservationService.updateReservationStatus(id, ReservationStatus.ACTIVE);
            if (success) {
                return ApiResponse.success("预约已通过", null);
            } else {
                return ApiResponse.error("通过失败");
            }
        } catch (IllegalArgumentException e) {
            log.warn("通过预约失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("通过预约异常", e);
            return ApiResponse.error("通过失败，请稍后重试");
        }
    }

    /**
     * 拒绝预约（管理员）
     */
    @PutMapping("/reservations/{id}/reject")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> rejectReservation(@PathVariable Long id) {
        try {
            log.info("管理员拒绝预约: id={}", id);

            boolean success = reservationService.updateReservationStatus(id, ReservationStatus.CANCELLED);
            if (success) {
                return ApiResponse.success("预约已拒绝", null);
            } else {
                return ApiResponse.error("拒绝失败");
            }
        } catch (IllegalArgumentException e) {
            log.warn("拒绝预约失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("拒绝预约异常", e);
            return ApiResponse.error("拒绝失败，请稍后重试");
        }
    }

    /**
     * 取消预约（管理员）
     */
    @PutMapping("/reservations/{id}/cancel")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> cancelReservation(@PathVariable Long id) {
        try {
            log.info("管理员取消预约: id={}", id);

            boolean success = reservationService.updateReservationStatus(id, ReservationStatus.CANCELLED);
            if (success) {
                return ApiResponse.success("预约已取消", null);
            } else {
                return ApiResponse.error("取消失败");
            }
        } catch (IllegalArgumentException e) {
            log.warn("取消预约失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("取消预约异常", e);
            return ApiResponse.error("取消失败，请稍后重试");
        }
    }

    /**
     * 生成验证码（管理员）
     */
    @PostMapping("/reservations/{id}/generate-token")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<TokenResponse> generateToken(
            @PathVariable Long id,
            @RequestBody TokenRequest request) {
        try {
            log.info("管理员为预约生成验证码: id={}, expiryMinutes={}", id, request.getExpiryMinutes());

            // 验证预约是否存在
            if (!reservationRepository.existsById(id)) {
                return ApiResponse.error("预约不存在");
            }

            // 生成6位数字验证码
            String token = tokenService.generateSimpleToken();
            java.time.LocalDateTime now = java.time.LocalDateTime.now();
            java.time.LocalDateTime expiresAt = now.plusMinutes(request.getExpiryMinutes());

            // 存储管理员生成的验证码
            tokenService.storeAdminToken(token, id, expiresAt);

            TokenResponse response = new TokenResponse();
            response.setToken(token);
            response.setCreatedAt(now);
            response.setExpiresAt(expiresAt);

            log.info("管理员验证码生成成功: reservationId={}, token={}, expiresAt={}",
                    id, token, expiresAt);

            return ApiResponse.success("验证码生成成功", response);
        } catch (Exception e) {
            log.error("生成验证码异常", e);
            return ApiResponse.error("生成失败，请稍后重试");
        }
    }

    /**
     * 刷新验证码（管理员）
     */
    @PostMapping("/reservations/{id}/refresh-token")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<TokenResponse> refreshToken(
            @PathVariable Long id,
            @RequestBody TokenRequest request) {
        try {
            log.info("管理员刷新预约验证码: id={}, expiryMinutes={}", id, request.getExpiryMinutes());

            // 验证预约是否存在
            if (!reservationRepository.existsById(id)) {
                return ApiResponse.error("预约不存在");
            }

            // 清理该预约的所有旧验证码
            tokenService.clearTokensForReservation(id);

            // 生成新的6位数字验证码
            String token = tokenService.generateSimpleToken();
            java.time.LocalDateTime now = java.time.LocalDateTime.now();
            java.time.LocalDateTime expiresAt = now.plusMinutes(request.getExpiryMinutes());

            // 存储新的管理员验证码
            tokenService.storeAdminToken(token, id, expiresAt);

            TokenResponse response = new TokenResponse();
            response.setToken(token);
            response.setCreatedAt(now);
            response.setExpiresAt(expiresAt);

            log.info("管理员验证码刷新成功: reservationId={}, token={}, expiresAt={}",
                    id, token, expiresAt);

            return ApiResponse.success("验证码刷新成功", response);
        } catch (Exception e) {
            log.error("刷新验证码异常", e);
            return ApiResponse.error("刷新失败，请稍后重试");
        }
    }

    /**
     * 转换为DTO
     */
    private ReservationDTO convertToDTO(Reservation reservation) {
        ReservationDTO dto = new ReservationDTO();
        dto.setId(reservation.getId());
        dto.setUserId(reservation.getUser().getId());
        dto.setUserName(reservation.getUser().getUsername());
        dto.setUserRealName(reservation.getUser().getRealName());
        dto.setSpaceName(reservation.getSpace().getName());
        dto.setSpaceLocation(reservation.getSpace().getLocation());

        // 创建space对象（用于前端兼容）
        ReservationDTO.SpaceInfo spaceInfo = new ReservationDTO.SpaceInfo();
        spaceInfo.setId(reservation.getSpace().getId());
        spaceInfo.setName(reservation.getSpace().getName());
        spaceInfo.setLocation(reservation.getSpace().getLocation());
        dto.setSpace(spaceInfo);

        dto.setStartTime(reservation.getStartTime());
        dto.setEndTime(reservation.getEndTime());
        dto.setCheckInTime(reservation.getCheckInTime());
        dto.setCheckOutTime(reservation.getCheckOutTime());
        dto.setPurpose(reservation.getPurpose());
        dto.setStatus(reservation.getStatus());
        dto.setCreatedTime(reservation.getCreatedTime());
        dto.setUpdatedTime(reservation.getUpdatedTime());
        return dto;
    }

    /**
     * Token请求DTO
     */
    public static class TokenRequest {
        private Integer expiryMinutes;

        public Integer getExpiryMinutes() {
            return expiryMinutes;
        }

        public void setExpiryMinutes(Integer expiryMinutes) {
            this.expiryMinutes = expiryMinutes;
        }
    }

    /**
     * Token响应DTO
     */
    public static class TokenResponse {
        private String token;
        private java.time.LocalDateTime createdAt;
        private java.time.LocalDateTime expiresAt;

        public String getToken() {
            return token;
        }

        public void setToken(String token) {
            this.token = token;
        }

        public java.time.LocalDateTime getCreatedAt() {
            return createdAt;
        }

        public void setCreatedAt(java.time.LocalDateTime createdAt) {
            this.createdAt = createdAt;
        }

        public java.time.LocalDateTime getExpiresAt() {
            return expiresAt;
        }

        public void setExpiresAt(java.time.LocalDateTime expiresAt) {
            this.expiresAt = expiresAt;
        }
    }
}
