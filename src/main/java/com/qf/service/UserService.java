package com.qf.service;

import com.qf.entity.User;

import java.util.List;

/**
 * 用户业务逻辑接口
 */
public interface UserService {

    /**
     * 用户注册
     * 
     * @param user 用户信息
     * @return 注册结果
     */
    boolean registerUser(User user);

    /**
     * 用户登录
     * 
     * @param username 用户名
     * @param password 密码
     * @return 用户信息（登录成功）或 null（登录失败）
     */
    User loginUser(String username, String password);

    /**
     * 根据用户名查询用户
     * 
     * @param username 用户名
     * @return 用户信息
     */
    User getUserByUsername(String username);

    /**
     * 根据用户ID查询用户
     * 
     * @param id 用户ID
     * @return 用户信息
     */
    User getUserById(Long id);

    /**
     * 更新用户信息
     * 
     * @param user 用户信息
     * @return 更新结果
     */
    boolean updateUser(User user);

    /**
     * 更新用户信誉分
     * 
     * @param userId      用户ID
     * @param creditScore 新的信誉分
     * @return 更新结果
     */
    boolean updateUserCreditScore(Long userId, Integer creditScore);

    /**
     * 删除用户
     * 
     * @param id 用户ID
     * @return 删除结果
     */
    boolean deleteUser(Long id);

    /**
     * 查询用户列表（分页）
     * 
     * @param page 页码
     * @param size 页大小
     * @return 用户列表
     */
    List<User> getUserList(int page, int size);

    /**
     * 根据角色查询用户列表
     * 
     * @param role 用户角色
     * @return 用户列表
     */
    List<User> getUsersByRole(String role);

    /**
     * 统计用户总数
     * 
     * @return 用户总数
     */
    int getUserCount();

    /**
     * 检查用户名是否已存在
     * 
     * @param username 用户名
     * @return 是否存在
     */
    boolean isUsernameExist(String username);

    /**
     * 修改用户密码
     * 
     * @param userId      用户ID
     * @param oldPassword 旧密码
     * @param newPassword 新密码
     * @return 修改结果
     */
    boolean changePassword(Long userId, String oldPassword, String newPassword);
}
