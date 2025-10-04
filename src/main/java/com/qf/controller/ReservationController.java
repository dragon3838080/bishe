package com.qf.controller;

import com.qf.dto.request.ReservationCreateRequest;
import com.qf.dto.request.QRCheckInRequest;
import com.qf.dto.request.StaticQRCheckInRequest;
import com.qf.dto.response.ApiResponse;
import com.qf.dto.response.PageResponse;
import com.qf.dto.response.QRTokenResponse;
import com.qf.dto.ReservationDTO;
import com.qf.entity.Reservation;
import com.qf.entity.User;
import com.qf.entity.enums.ReservationStatus;
import com.qf.repository.ReservationRepository;
import com.qf.security.JwtUtils;
import com.qf.service.ReservationService;
import com.qf.service.UserService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import javax.persistence.criteria.Predicate;
import javax.servlet.http.HttpServletRequest;
import javax.validation.Valid;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * 预约管理控制器
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@RestController
@RequestMapping("/api/reservations")
@Validated
public class ReservationController {

    @Autowired
    private ReservationService reservationService;

    @Autowired
    private UserService userService;

    @Autowired
    private JwtUtils jwtUtils;

    @Autowired
    private ReservationRepository reservationRepository;

    @Autowired
    private com.qf.service.TokenService tokenService;

    /**
     * 创建预约
     */
    @PostMapping
    public ApiResponse<Reservation> createReservation(@Valid @RequestBody ReservationCreateRequest request,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("用户创建预约: userId={}, spaceId={}", currentUser.getId(), request.getSpaceId());

            Reservation reservation = reservationService.createReservation(request, currentUser);

            // 移除敏感信息
            reservation.getUser().setPassword(null);

            return ApiResponse.success("预约创建成功", reservation);
        } catch (IllegalArgumentException e) {
            log.warn("创建预约失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("创建预约异常", e);
            return ApiResponse.error("创建失败，请稍后重试");
        }
    }

    /**
     * 转换Reservation为DTO，避免循环引用
     */
    private ReservationDTO convertToDTO(Reservation reservation) {
        ReservationDTO dto = new ReservationDTO();
        dto.setId(reservation.getId());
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
        dto.setPurpose(reservation.getPurpose());
        dto.setStatus(reservation.getStatus());
        dto.setCreatedTime(reservation.getCreatedTime());
        dto.setUpdatedTime(reservation.getUpdatedTime());
        dto.setCheckInTime(reservation.getCheckInTime());
        dto.setCheckOutTime(reservation.getCheckOutTime());

        // 用户信息（避免循环引用）
        dto.setUserId(reservation.getUser().getId());
        dto.setUserName(reservation.getUser().getUsername());
        dto.setUserRealName(reservation.getUser().getRealName());

        return dto;
    }

    /**
     * 获取当前用户的预约列表
     */
    @GetMapping("/my")
    public ApiResponse<PageResponse<ReservationDTO>> getMyReservations(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) ReservationStatus status,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("查询用户预约列表: userId={}, status={}", currentUser.getId(), status);

            Pageable pageable = PageRequest.of(page, size, Sort.by("createdTime").descending());
            Page<Reservation> reservationPage = reservationService.getUserReservations(currentUser, pageable, status);

            // 转换为DTO，避免循环引用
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
            log.error("查询用户预约列表异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 获取预约详情
     */
    @GetMapping("/{id}")
    public ApiResponse<Reservation> getReservationDetail(@PathVariable Long id,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("查询预约详情: id={}, userId={}", id, currentUser.getId());

            Reservation reservation = reservationService.getReservationById(id, currentUser);

            // 移除敏感信息
            reservation.getUser().setPassword(null);

            return ApiResponse.success("查询成功", reservation);
        } catch (IllegalArgumentException e) {
            log.warn("查询预约详情失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("查询预约详情异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 取消预约
     */
    @PutMapping("/{id}/cancel")
    public ApiResponse<Void> cancelReservation(@PathVariable Long id,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("用户取消预约: id={}, userId={}", id, currentUser.getId());

            boolean success = reservationService.cancelReservation(id, currentUser);
            if (success) {
                return ApiResponse.success("预约取消成功", (Void) null);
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
     * 获取QR码Token
     */
    @GetMapping("/{id}/qr-token")
    public ApiResponse<QRTokenResponse> getQRToken(@PathVariable Long id,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("获取QR码Token: id={}, userId={}", id, currentUser.getId());

            // 获取预约信息
            Reservation reservation = reservationService.getReservationById(id, currentUser);

            // 生成QR码Token（有效期15分钟）
            String token = tokenService.generateUUIDToken();
            java.time.LocalDateTime expiresAt = java.time.LocalDateTime.now().plusMinutes(15);

            // 存储token信息
            tokenService.storeQRToken(token, id, expiresAt, reservation.getUser().getId());

            QRTokenResponse response = new QRTokenResponse();
            response.setToken(token);
            response.setExpiresAt(expiresAt);
            response.setReservationId(id);
            response.setSpaceName(reservation.getSpace().getName());
            response.setExpired(false);

            // 安全地截取token用于日志显示
            String maskedToken = token.length() > 3 ? token.substring(0, Math.min(token.length(), 3)) + "..." : token;
            log.info("QR码Token生成成功: token={}, reservationId={}, userId={}",
                    maskedToken, id, reservation.getUser().getId());

            return ApiResponse.success("获取QR码Token成功", response);
        } catch (IllegalArgumentException e) {
            log.warn("获取QR码Token失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("获取QR码Token异常", e);
            return ApiResponse.error("获取QR码Token失败，请稍后重试");
        }
    }

    /**
     * 刷新QR码Token
     */
    @PostMapping("/{id}/refresh-qr-token")
    public ApiResponse<QRTokenResponse> refreshQRToken(@PathVariable Long id,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("刷新QR码Token: id={}, userId={}", id, currentUser.getId());

            // 获取预约信息
            Reservation reservation = reservationService.getReservationById(id, currentUser);

            // 生成新的QR码Token（有效期15分钟）
            String token = tokenService.generateUUIDToken();
            java.time.LocalDateTime expiresAt = java.time.LocalDateTime.now().plusMinutes(15);

            // 存储新token信息
            tokenService.storeQRToken(token, id, expiresAt, reservation.getUser().getId());

            QRTokenResponse response = new QRTokenResponse();
            response.setToken(token);
            response.setExpiresAt(expiresAt);
            response.setReservationId(id);
            response.setSpaceName(reservation.getSpace().getName());
            response.setExpired(false);

            // 安全地截取token用于日志显示
            String maskedToken = token.length() > 3 ? token.substring(0, Math.min(token.length(), 3)) + "..." : token;
            log.info("QR码Token刷新成功: token={}, reservationId={}, userId={}",
                    maskedToken, id, reservation.getUser().getId());

            return ApiResponse.success("刷新QR码Token成功", response);
        } catch (IllegalArgumentException e) {
            log.warn("刷新QR码Token失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("刷新QR码Token异常", e);
            return ApiResponse.error("刷新QR码Token失败，请稍后重试");
        }
    }

    /**
     * QR码签到（POST接口）
     */
    @PostMapping("/checkin")
    public ApiResponse<java.util.Map<String, Object>> qrCheckIn(@Valid @RequestBody QRCheckInRequest request,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            // 安全地截取token用于日志显示
            String maskedToken = "null";
            if (request.getToken() != null) {
                maskedToken = request.getToken().length() > 3
                        ? request.getToken().substring(0, Math.min(request.getToken().length(), 3)) + "..."
                        : request.getToken();
            }
            log.info("QR码签到: reservationId={}, userId={}, token={}",
                    request.getReservationId(), currentUser.getId(), maskedToken);

            // 验证Token
            if (request.getToken() == null || request.getToken().trim().isEmpty()) {
                return ApiResponse.error("验证码不能为空");
            }

            com.qf.service.TokenService.TokenInfo tokenInfo = tokenService.validateToken(request.getToken());
            if (tokenInfo == null) {
                return ApiResponse.error("验证码无效或已过期");
            }

            // 验证token对应的预约ID
            if (!tokenInfo.getReservationId().equals(request.getReservationId())) {
                log.warn("验证码与预约ID不匹配: tokenReservationId={}, requestReservationId={}",
                        tokenInfo.getReservationId(), request.getReservationId());
                return ApiResponse.error("验证码与预约不匹配");
            }

            // 对于管理员生成的token，需要额外验证用户权限
            if ("ADMIN".equals(tokenInfo.getTokenType())) {
                // 管理员token允许任何用户使用，但需要验证预约存在
                log.info("使用管理员生成的验证码进行签到: reservationId={}, userId={}",
                        request.getReservationId(), currentUser.getId());
            } else {
                // QR码token需要验证用户匹配
                if (tokenInfo.getUserId() != null && !tokenInfo.getUserId().equals(currentUser.getId())) {
                    log.warn("QR码token用户不匹配: tokenUserId={}, currentUserId={}",
                            tokenInfo.getUserId(), currentUser.getId());
                    return ApiResponse.error("验证码与用户不匹配");
                }
            }

            // 验证预约归属（允许预约创建者签到）
            Reservation reservation = reservationService.getReservationById(request.getReservationId(), currentUser);

            // 执行签到
            boolean success = reservationService.checkIn(request.getReservationId(), currentUser);
            if (success) {
                // 签到成功后移除token（一次性使用）
                tokenService.removeToken(request.getToken());

                java.util.Map<String, Object> result = new java.util.HashMap<>();
                result.put("message", "签到成功");
                result.put("spaceName", reservation.getSpace().getName());
                result.put("checkInTime", java.time.LocalDateTime.now());
                result.put("creditScore", currentUser.getCreditScore());
                result.put("creditRewarded", true);
                result.put("rewardPoints", 2);

                log.info("QR码签到成功: reservationId={}, userId={}", request.getReservationId(), currentUser.getId());
                return ApiResponse.success("签到成功", result);
            } else {
                return ApiResponse.error("签到失败");
            }
        } catch (IllegalArgumentException e) {
            log.warn("QR码签到失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("QR码签到异常", e);
            return ApiResponse.error("签到失败，请稍后重试");
        }
    }

    /**
     * 静态QR码签到（扫描桌上的物理QR码）
     */
    @PostMapping("/static-checkin")
    public ApiResponse<java.util.Map<String, Object>> staticQRCheckIn(
            @Valid @RequestBody StaticQRCheckInRequest request,
            HttpServletRequest httpRequest) {
        try {
            log.info("静态QR码签到请求: spaceId={}", request.getSpaceId());

            // 获取当前用户
            User currentUser = getCurrentUser(httpRequest);
            log.info("当前用户: {} (ID: {})", currentUser.getUsername(), currentUser.getId());

            // 调用服务进行静态QR码签到
            java.util.Map<String, Object> result = reservationService.checkInWithStaticQR(request.getSpaceId(),
                    currentUser.getId());

            return ApiResponse.success("签到成功", result);
        } catch (IllegalArgumentException e) {
            log.warn("静态QR码签到失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("静态QR码签到异常", e);
            return ApiResponse.error("签到失败: " + e.getMessage());
        }
    }

    /**
     * 预约签到（PUT接口，保持兼容性）
     */
    @PutMapping("/{id}/checkin")
    public ApiResponse<Void> checkIn(@PathVariable Long id,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("用户签到: id={}, userId={}", id, currentUser.getId());

            boolean success = reservationService.checkIn(id, currentUser);
            if (success) {
                return ApiResponse.success("签到成功", (Void) null);
            } else {
                return ApiResponse.error("签到失败");
            }
        } catch (IllegalArgumentException e) {
            log.warn("签到失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("签到异常", e);
            return ApiResponse.error("签到失败，请稍后重试");
        }
    }

    /**
     * 获取用户签到历史记录
     */
    @GetMapping("/sign-in/history")
    public ApiResponse<Page<java.util.Map<String, Object>>> getSignInHistory(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("查询签到历史: userId={}, page={}, size={}", currentUser.getId(), page, size);

            // 创建分页参数
            Pageable pageable = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "checkInTime"));

            // 构建查询条件
            Specification<Reservation> spec = (root, query, criteriaBuilder) -> {
                List<Predicate> predicates = new ArrayList<>();

                // 只查询当前用户的预约
                predicates.add(criteriaBuilder.equal(root.get("user").get("id"), currentUser.getId()));

                // 只查询已签到的预约（check_in_time不为空）
                predicates.add(criteriaBuilder.isNotNull(root.get("checkInTime")));

                // 日期范围过滤
                if (startDate != null && !startDate.trim().isEmpty()) {
                    try {
                        LocalDate start = LocalDate.parse(startDate);
                        predicates.add(criteriaBuilder.greaterThanOrEqualTo(
                                root.get("checkInTime"), start.atStartOfDay()));
                    } catch (Exception e) {
                        log.warn("解析开始日期失败: {}", startDate);
                    }
                }

                if (endDate != null && !endDate.trim().isEmpty()) {
                    try {
                        LocalDate end = LocalDate.parse(endDate);
                        predicates.add(criteriaBuilder.lessThanOrEqualTo(
                                root.get("checkInTime"), end.atTime(23, 59, 59)));
                    } catch (Exception e) {
                        log.warn("解析结束日期失败: {}", endDate);
                    }
                }

                return criteriaBuilder.and(predicates.toArray(new Predicate[0]));
            };

            // 查询数据
            Page<Reservation> reservations = reservationRepository.findAll(spec, pageable);

            // 转换为前端需要的格式
            Page<java.util.Map<String, Object>> result = reservations.map(reservation -> {
                java.util.Map<String, Object> item = new java.util.HashMap<>();
                item.put("id", reservation.getId());
                item.put("spaceName", reservation.getSpace().getName());
                item.put("spaceLocation", reservation.getSpace().getLocation());
                item.put("reservationStart", reservation.getStartTime());
                item.put("reservationEnd", reservation.getEndTime());
                item.put("signInTime", reservation.getCheckInTime());

                // 判断是否准时签到（开始时间前15分钟到开始时间后15分钟内签到算准时）
                LocalDateTime signInTime = reservation.getCheckInTime();
                LocalDateTime startTime = reservation.getStartTime();
                boolean onTime = signInTime != null &&
                        !signInTime.isBefore(startTime.minusMinutes(15)) &&
                        !signInTime.isAfter(startTime.plusMinutes(15));
                item.put("onTime", onTime);

                // 信誉分变化（准时签到+5分，迟到签到+2分）
                item.put("creditChange", onTime ? 5 : 2);

                return item;
            });

            log.info("查询签到历史成功: userId={}, 总记录数={}", currentUser.getId(), result.getTotalElements());
            return ApiResponse.success("查询成功", result);

        } catch (Exception e) {
            log.error("查询签到历史失败", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 预约签退
     */
    @PutMapping("/{id}/checkout")
    public ApiResponse<Void> checkOut(@PathVariable Long id,
            HttpServletRequest httpRequest) {
        try {
            User currentUser = getCurrentUser(httpRequest);
            log.info("用户签退: id={}, userId={}", id, currentUser.getId());

            boolean success = reservationService.checkOut(id, currentUser);
            if (success) {
                return ApiResponse.success("签退成功", (Void) null);
            } else {
                return ApiResponse.error("签退失败");
            }
        } catch (IllegalArgumentException e) {
            log.warn("签退失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("签退异常", e);
            return ApiResponse.error("签退失败，请稍后重试");
        }
    }

    // ===== 管理员功能 =====

    /**
     * 获取所有预约（管理员）
     */
    @GetMapping("/admin/all")
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<PageResponse<ReservationDTO>> getAllReservations(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) ReservationStatus status,
            @RequestParam(required = false) Long spaceId,
            @RequestParam(required = false) Long userId) {
        try {
            log.info("管理员查询预约列表: status={}, spaceId={}, userId={}", status, spaceId, userId);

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
     * 更新预约状态（管理员）
     */
    @PutMapping("/admin/{id}/status")
    @org.springframework.security.access.prepost.PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> updateReservationStatus(@PathVariable Long id,
            @RequestParam ReservationStatus status) {
        try {
            log.info("管理员更新预约状态: id={}, status={}", id, status);

            boolean success = reservationService.updateReservationStatus(id, status);
            if (success) {
                return ApiResponse.success("状态更新成功", (Void) null);
            } else {
                return ApiResponse.error("更新失败");
            }
        } catch (IllegalArgumentException e) {
            log.warn("更新预约状态失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("更新预约状态异常", e);
            return ApiResponse.error("更新失败，请稍后重试");
        }
    }

    // ===== 工具方法 =====

    /**
     * 获取当前登录用户
     */
    private User getCurrentUser(HttpServletRequest request) {
        String token = jwtUtils.getTokenFromRequest(request);
        if (token == null) {
            throw new IllegalArgumentException("未登录或token无效");
        }

        String username = jwtUtils.getUsernameFromToken(token);
        if (username == null) {
            throw new IllegalArgumentException("token无效");
        }

        User user = userService.getUserByUsername(username);
        if (user == null) {
            throw new IllegalArgumentException("用户不存在");
        }

        return user;
    }
}