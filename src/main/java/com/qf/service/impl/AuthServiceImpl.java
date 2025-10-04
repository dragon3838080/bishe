package com.qf.service.impl;

import com.qf.dto.request.UserLoginRequest;
import com.qf.dto.request.UserRegisterRequest;
import com.qf.dto.response.UserLoginResponse;
import com.qf.entity.User;
import com.qf.entity.enums.UserRole;
import com.qf.repository.UserRepository;
import com.qf.security.JwtUtils;
import com.qf.service.AuthService;
import cn.hutool.crypto.digest.DigestUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Optional;

/**
 * 认证服务实现类
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@Service
public class AuthServiceImpl implements AuthService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private JwtUtils jwtUtils;

    @Override
    @Transactional
    public User register(UserRegisterRequest request) {
        log.info("用户注册: username={}", request.getUsername());

        // 验证密码是否一致
        if (!request.isPasswordMatch()) {
            throw new IllegalArgumentException("密码与确认密码不一致");
        }

        // 检查用户名是否已存在
        if (isUsernameExists(request.getUsername())) {
            throw new IllegalArgumentException("用户名已存在");
        }

        // 检查邮箱是否已存在
        if (isEmailExists(request.getEmail())) {
            throw new IllegalArgumentException("邮箱已被注册");
        }

        // 检查学号是否已存在
        if (isStudentIdExists(request.getStudentId())) {
            throw new IllegalArgumentException("学号已被注册");
        }

        // 创建新用户
        User user = new User();
        user.setUsername(request.getUsername());
        user.setPassword(DigestUtil.md5Hex(request.getPassword())); // MD5加密密码
        user.setRealName(request.getRealName());
        user.setEmail(request.getEmail());
        user.setPhone(request.getPhone());
        user.setStudentId(request.getStudentId());
        user.setRole(UserRole.USER); // 默认为普通用户
        user.setCreditScore(100); // 默认信誉分100
        user.setStatus(1); // 默认状态为正常

        // 保存用户
        User savedUser = userRepository.save(user);
        log.info("用户注册成功: userId={}, username={}", savedUser.getId(), savedUser.getUsername());

        return savedUser;
    }

    @Override
    public UserLoginResponse login(UserLoginRequest request) {
        log.info("用户登录: username={}", request.getUsername());

        // 暂时使用明文密码进行验证（便于测试）
        String password = request.getPassword();
        log.info("登录密码: {}", password);

        // 验证用户名和密码
        Optional<User> userOptional = userRepository.findByUsernameAndPasswordAndStatusActive(
                request.getUsername(), password);

        if (!userOptional.isPresent()) {
            log.warn("用户登录失败: 用户名或密码错误, username={}", request.getUsername());
            throw new IllegalArgumentException("用户名或密码错误");
        }

        User user = userOptional.get();

        // 检查用户状态
        if (!user.isActive()) {
            log.warn("用户登录失败: 账户已被禁用, userId={}", user.getId());
            throw new IllegalArgumentException("账户已被禁用，请联系管理员");
        }

        // 生成JWT Token
        String token = jwtUtils.generateToken(user.getId(), user.getUsername(), user.getRole().name());

        // 构建响应
        UserLoginResponse response = new UserLoginResponse();
        response.setUserId(user.getId());
        response.setUsername(user.getUsername());
        response.setRealName(user.getRealName());
        response.setEmail(user.getEmail());
        response.setRole(user.getRole());
        response.setCreditScore(user.getCreditScore());
        response.setToken(token);
        response.setTokenType("Bearer");
        response.setExpiresIn(jwtUtils.getExpirationTime());

        log.info("用户登录成功: userId={}, username={}", user.getId(), user.getUsername());
        return response;
    }

    @Override
    public boolean isUsernameExists(String username) {
        return userRepository.existsByUsername(username);
    }

    @Override
    public boolean isEmailExists(String email) {
        return userRepository.existsByEmail(email);
    }

    @Override
    public boolean isStudentIdExists(String studentId) {
        return userRepository.existsByStudentId(studentId);
    }
}
