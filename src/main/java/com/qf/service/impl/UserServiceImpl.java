package com.qf.service.impl;

import cn.hutool.crypto.digest.DigestUtil;
import com.qf.dao.UserDao;
import com.qf.entity.User;
import com.qf.entity.enums.UserRole;
import com.qf.service.UserService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import javax.annotation.Resource;
import java.util.List;

/**
 * 用户业务逻辑实现类
 */
@Slf4j
@Service
public class UserServiceImpl implements UserService {

    @Resource
    private UserDao userDao;

    @Override
    public boolean registerUser(User user) {
        try {
            // 检查用户名是否已存在
            if (isUsernameExist(user.getUsername())) {
                log.warn("用户名已存在: {}", user.getUsername());
                return false;
            }

            // 密码加密
            if (user.getPassword() != null) {
                user.setPassword(DigestUtil.md5Hex(user.getPassword()));
            }

            // 设置默认值
            if (user.getRole() == null) {
                user.setRole(UserRole.USER);
            }
            if (user.getCreditScore() == null) {
                user.setCreditScore(100);
            }
            if (user.getStatus() == null) {
                user.setStatus(1);
            }

            int result = userDao.insertUser(user);
            log.info("用户注册结果: userId={}, result={}", user.getId(), result);
            return result > 0;
        } catch (Exception e) {
            log.error("用户注册失败", e);
            return false;
        }
    }

    @Override
    public User loginUser(String username, String password) {
        try {
            // 密码加密
            String encryptedPassword = DigestUtil.md5Hex(password);
            User user = userDao.selectUserForLogin(username, encryptedPassword);

            if (user != null) {
                log.info("用户登录成功: {}", username);
            } else {
                log.warn("用户登录失败: {}", username);
            }

            return user;
        } catch (Exception e) {
            log.error("用户登录异常", e);
            return null;
        }
    }

    @Override
    public User getUserByUsername(String username) {
        try {
            return userDao.selectUserByUsername(username);
        } catch (Exception e) {
            log.error("根据用户名查询用户失败: {}", username, e);
            return null;
        }
    }

    @Override
    public User getUserById(Long id) {
        try {
            return userDao.selectUserById(id);
        } catch (Exception e) {
            log.error("根据ID查询用户失败: {}", id, e);
            return null;
        }
    }

    @Override
    public boolean updateUser(User user) {
        try {
            // 如果密码不为空，则加密
            if (user.getPassword() != null && !user.getPassword().isEmpty()) {
                user.setPassword(DigestUtil.md5Hex(user.getPassword()));
            }

            int result = userDao.updateUser(user);
            log.info("更新用户信息结果: userId={}, result={}", user.getId(), result);
            return result > 0;
        } catch (Exception e) {
            log.error("更新用户信息失败", e);
            return false;
        }
    }

    @Override
    public boolean updateUserCreditScore(Long userId, Integer creditScore) {
        try {
            int result = userDao.updateUserCreditScore(userId, creditScore);
            log.info("更新用户信誉分结果: userId={}, creditScore={}, result={}", userId, creditScore, result);
            return result > 0;
        } catch (Exception e) {
            log.error("更新用户信誉分失败", e);
            return false;
        }
    }

    @Override
    public boolean deleteUser(Long id) {
        try {
            int result = userDao.deleteUser(id);
            log.info("删除用户结果: userId={}, result={}", id, result);
            return result > 0;
        } catch (Exception e) {
            log.error("删除用户失败", e);
            return false;
        }
    }

    @Override
    public List<User> getUserList(int page, int size) {
        try {
            int offset = (page - 1) * size;
            return userDao.selectUserList(offset, size);
        } catch (Exception e) {
            log.error("查询用户列表失败", e);
            return null;
        }
    }

    @Override
    public List<User> getUsersByRole(String role) {
        try {
            return userDao.selectUsersByRole(role);
        } catch (Exception e) {
            log.error("根据角色查询用户失败: {}", role, e);
            return null;
        }
    }

    @Override
    public int getUserCount() {
        try {
            return userDao.countUsers();
        } catch (Exception e) {
            log.error("统计用户总数失败", e);
            return 0;
        }
    }

    @Override
    public boolean isUsernameExist(String username) {
        try {
            int count = userDao.checkUsernameExists(username);
            return count > 0;
        } catch (Exception e) {
            log.error("检查用户名是否存在失败: {}", username, e);
            return false;
        }
    }

    @Override
    public boolean changePassword(Long userId, String oldPassword, String newPassword) {
        try {
            // 验证旧密码
            User user = getUserById(userId);
            if (user == null) {
                log.warn("用户不存在: {}", userId);
                return false;
            }

            String encryptedOldPassword = DigestUtil.md5Hex(oldPassword);
            if (!encryptedOldPassword.equals(user.getPassword())) {
                log.warn("旧密码错误: userId={}", userId);
                return false;
            }

            // 更新新密码
            user.setPassword(DigestUtil.md5Hex(newPassword));
            int result = userDao.updateUser(user);
            log.info("修改密码结果: userId={}, result={}", userId, result);
            return result > 0;
        } catch (Exception e) {
            log.error("修改密码失败", e);
            return false;
        }
    }
}
