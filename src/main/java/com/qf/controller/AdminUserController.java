package com.qf.controller;

import com.qf.dto.response.PageResponse;
import com.qf.dto.response.ApiResponse;
import com.qf.entity.User;
import com.qf.repository.UserRepository;
import com.qf.service.UserService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

/**
 * 管理员用户管理控制器
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@RestController
@RequestMapping("/api/admin")
@CrossOrigin(origins = { "http://localhost:5173", "http://127.0.0.1:5173" })
public class AdminUserController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private UserService userService;

    /**
     * 获取所有用户（管理员）
     */
    @GetMapping("/users")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<PageResponse<User>> getAllUsersForAdmin(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String keyword) {
        try {
            log.info("管理员查询用户列表: page={}, size={}, keyword={}", page, size, keyword);

            Pageable pageable = PageRequest.of(page, size, Sort.by("id").descending());
            Page<User> userPage;

            if (keyword != null && !keyword.trim().isEmpty()) {
                // 如果有关键词，进行模糊查询
                userPage = userRepository.findByUsernameContainingOrRealNameContainingOrEmailContaining(
                        keyword, keyword, keyword, pageable);
            } else {
                // 否则查询所有用户
                userPage = userRepository.findAll(pageable);
            }

            // 隐藏密码信息
            userPage.getContent().forEach(user -> user.setPassword(null));

            PageResponse<User> pageResponse = PageResponse.of(
                    userPage.getContent(),
                    page,
                    size,
                    userPage.getTotalElements());

            return ApiResponse.success("查询成功", pageResponse);
        } catch (Exception e) {
            log.error("管理员查询用户列表异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 根据ID获取用户详情（管理员）
     */
    @GetMapping("/users/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<User> getUserByIdForAdmin(@PathVariable Long id) {
        try {
            log.info("管理员查询用户详情: id={}", id);

            User user = userRepository.findById(id).orElse(null);
            if (user == null) {
                return ApiResponse.error("用户不存在");
            }

            // 隐藏密码信息
            user.setPassword(null);

            return ApiResponse.success("查询成功", user);
        } catch (Exception e) {
            log.error("管理员查询用户详情异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 更新用户信誉分（管理员）
     */
    @PutMapping("/users/{id}/credit-score")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> updateUserCreditScore(
            @PathVariable Long id,
            @RequestParam Integer creditScore,
            @RequestParam(required = false) String reason) {
        try {
            log.info("管理员调整用户信誉分: userId={}, creditScore={}, reason={}", id, creditScore, reason);

            User user = userRepository.findById(id).orElse(null);
            if (user == null) {
                return ApiResponse.error("用户不存在");
            }

            user.setCreditScore(creditScore);
            userRepository.save(user);

            return ApiResponse.success("信誉分调整成功", null);
        } catch (Exception e) {
            log.error("管理员调整用户信誉分异常", e);
            return ApiResponse.error("调整失败，请稍后重试");
        }
    }

    /**
     * 禁用/启用用户（管理员）
     */
    @PutMapping("/users/{id}/status")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> updateUserStatus(
            @PathVariable Long id,
            @RequestParam Integer status) {
        try {
            log.info("管理员更新用户状态: userId={}, status={}", id, status);

            User user = userRepository.findById(id).orElse(null);
            if (user == null) {
                return ApiResponse.error("用户不存在");
            }

            user.setStatus(status);
            userRepository.save(user);

            String message = status == 1 ? "用户启用成功" : "用户禁用成功";
            return ApiResponse.success(message, null);
        } catch (Exception e) {
            log.error("管理员更新用户状态异常", e);
            return ApiResponse.error("更新失败，请稍后重试");
        }
    }

    /**
     * 重置所有用户信誉分（管理员）
     */
    @PostMapping("/maintenance/reset-credit-scores")
    @PreAuthorize("hasRole('ADMIN')")
    @Transactional
    public ApiResponse<Void> resetAllCreditScores() {
        try {
            log.info("管理员重置所有用户信誉分");

            // 将所有用户的信誉分重置为100
            userRepository.resetAllCreditScores();

            return ApiResponse.success("所有用户信誉分已重置为100", null);
        } catch (Exception e) {
            log.error("重置用户信誉分异常", e);
            return ApiResponse.error("重置失败，请稍后重试");
        }
    }
}
