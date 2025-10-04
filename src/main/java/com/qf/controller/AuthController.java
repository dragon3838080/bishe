package com.qf.controller;

import com.qf.dto.request.UserLoginRequest;
import com.qf.dto.request.UserRegisterRequest;
import com.qf.dto.response.ApiResponse;
import com.qf.dto.response.UserLoginResponse;
import com.qf.entity.User;
import com.qf.service.AuthService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;

/**
 * 认证控制器
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@RestController
@RequestMapping("/api/auth")
@Validated
public class AuthController {

    @Autowired
    private AuthService authService;

    /**
     * 用户注册
     */
    @PostMapping("/register")
    public ApiResponse<User> register(@Valid @RequestBody UserRegisterRequest request) {
        try {
            log.info("收到用户注册请求: username={}", request.getUsername());

            User user = authService.register(request);

            // 不返回密码等敏感信息
            user.setPassword(null);

            return ApiResponse.success("注册成功", user);
        } catch (IllegalArgumentException e) {
            log.warn("用户注册失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("用户注册异常", e);
            return ApiResponse.error("注册失败，请稍后重试");
        }
    }

    /**
     * 用户登录
     */
    @PostMapping("/login")
    public ApiResponse<UserLoginResponse> login(@Valid @RequestBody UserLoginRequest request) {
        try {
            log.info("收到用户登录请求: username={}", request.getUsername());

            UserLoginResponse response = authService.login(request);

            return ApiResponse.success("登录成功", response);
        } catch (IllegalArgumentException e) {
            log.warn("用户登录失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("用户登录异常", e);
            return ApiResponse.error("登录失败，请稍后重试");
        }
    }

    /**
     * 检查用户名是否可用
     */
    @GetMapping("/check-username")
    public ApiResponse<Boolean> checkUsername(@RequestParam String username) {
        try {
            boolean exists = authService.isUsernameExists(username);
            return ApiResponse.success("检查完成", !exists);
        } catch (Exception e) {
            log.error("检查用户名异常", e);
            return ApiResponse.error("检查失败，请稍后重试");
        }
    }

    /**
     * 检查邮箱是否可用
     */
    @GetMapping("/check-email")
    public ApiResponse<Boolean> checkEmail(@RequestParam String email) {
        try {
            boolean exists = authService.isEmailExists(email);
            return ApiResponse.success("检查完成", !exists);
        } catch (Exception e) {
            log.error("检查邮箱异常", e);
            return ApiResponse.error("检查失败，请稍后重试");
        }
    }

    /**
     * 检查学号是否可用
     */
    @GetMapping("/check-student-id")
    public ApiResponse<Boolean> checkStudentId(@RequestParam String studentId) {
        try {
            boolean exists = authService.isStudentIdExists(studentId);
            return ApiResponse.success("检查完成", !exists);
        } catch (Exception e) {
            log.error("检查学号异常", e);
            return ApiResponse.error("检查失败，请稍后重试");
        }
    }
}
