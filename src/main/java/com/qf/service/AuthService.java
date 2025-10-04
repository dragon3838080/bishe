package com.qf.service;

import com.qf.dto.request.UserLoginRequest;
import com.qf.dto.request.UserRegisterRequest;
import com.qf.dto.response.UserLoginResponse;
import com.qf.entity.User;

/**
 * 认证服务接口
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
public interface AuthService {

    /**
     * 用户注册
     * 
     * @param request 注册请求
     * @return 注册的用户信息
     */
    User register(UserRegisterRequest request);

    /**
     * 用户登录
     * 
     * @param request 登录请求
     * @return 登录响应（包含Token）
     */
    UserLoginResponse login(UserLoginRequest request);

    /**
     * 验证用户名是否已存在
     * 
     * @param username 用户名
     * @return 是否存在
     */
    boolean isUsernameExists(String username);

    /**
     * 验证邮箱是否已存在
     * 
     * @param email 邮箱
     * @return 是否存在
     */
    boolean isEmailExists(String email);

    /**
     * 验证学号是否已存在
     * 
     * @param studentId 学号
     * @return 是否存在
     */
    boolean isStudentIdExists(String studentId);
}
