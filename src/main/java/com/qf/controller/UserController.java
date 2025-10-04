package com.qf.controller;

import com.qf.entity.User;
import com.qf.service.UserService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import javax.annotation.Resource;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 用户管理控制器
 */
@Slf4j
@RestController
@RequestMapping("/user")
public class UserController {

    @Resource
    private UserService userService;

    /**
     * 用户注册
     */
    @PostMapping("/register")
    public Map<String, Object> registerUser(@RequestBody User user) {
        Map<String, Object> result = new HashMap<>();
        try {
            log.info("用户注册请求: {}", user.getUsername());

            boolean success = userService.registerUser(user);
            if (success) {
                result.put("success", true);
                result.put("message", "注册成功");
                result.put("data", user);
            } else {
                result.put("success", false);
                result.put("message", "注册失败，用户名可能已存在");
            }
        } catch (Exception e) {
            log.error("用户注册异常", e);
            result.put("success", false);
            result.put("message", "注册异常：" + e.getMessage());
        }
        return result;
    }

    /**
     * 用户登录
     */
    @PostMapping("/login")
    public Map<String, Object> loginUser(@RequestBody Map<String, String> loginRequest) {
        Map<String, Object> result = new HashMap<>();
        try {
            String username = loginRequest.get("username");
            String password = loginRequest.get("password");

            log.info("用户登录请求: {}", username);

            User user = userService.loginUser(username, password);
            if (user != null) {
                result.put("success", true);
                result.put("message", "登录成功");
                result.put("data", user);
            } else {
                result.put("success", false);
                result.put("message", "登录失败，用户名或密码错误");
            }
        } catch (Exception e) {
            log.error("用户登录异常", e);
            result.put("success", false);
            result.put("message", "登录异常：" + e.getMessage());
        }
        return result;
    }

    /**
     * 根据ID查询用户
     */
    @GetMapping("/{id}")
    public Map<String, Object> getUserById(@PathVariable Long id) {
        Map<String, Object> result = new HashMap<>();
        try {
            User user = userService.getUserById(id);
            if (user != null) {
                result.put("success", true);
                result.put("data", user);
            } else {
                result.put("success", false);
                result.put("message", "用户不存在");
            }
        } catch (Exception e) {
            log.error("查询用户异常", e);
            result.put("success", false);
            result.put("message", "查询异常：" + e.getMessage());
        }
        return result;
    }

    /**
     * 更新用户信息
     */
    @PutMapping("/update")
    public Map<String, Object> updateUser(@RequestBody User user) {
        Map<String, Object> result = new HashMap<>();
        try {
            log.info("更新用户信息: {}", user.getId());

            boolean success = userService.updateUser(user);
            if (success) {
                result.put("success", true);
                result.put("message", "更新成功");
            } else {
                result.put("success", false);
                result.put("message", "更新失败");
            }
        } catch (Exception e) {
            log.error("更新用户异常", e);
            result.put("success", false);
            result.put("message", "更新异常：" + e.getMessage());
        }
        return result;
    }

    /**
     * 删除用户
     */
    @DeleteMapping("/{id}")
    public Map<String, Object> deleteUser(@PathVariable Long id) {
        Map<String, Object> result = new HashMap<>();
        try {
            log.info("删除用户: {}", id);

            boolean success = userService.deleteUser(id);
            if (success) {
                result.put("success", true);
                result.put("message", "删除成功");
            } else {
                result.put("success", false);
                result.put("message", "删除失败");
            }
        } catch (Exception e) {
            log.error("删除用户异常", e);
            result.put("success", false);
            result.put("message", "删除异常：" + e.getMessage());
        }
        return result;
    }

    /**
     * 查询用户列表（分页）
     */
    @GetMapping("/list")
    public Map<String, Object> getUserList(@RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "10") int size) {
        Map<String, Object> result = new HashMap<>();
        try {
            List<User> userList = userService.getUserList(page, size);
            int total = userService.getUserCount();

            result.put("success", true);
            result.put("data", userList);
            result.put("total", total);
            result.put("page", page);
            result.put("size", size);
        } catch (Exception e) {
            log.error("查询用户列表异常", e);
            result.put("success", false);
            result.put("message", "查询异常：" + e.getMessage());
        }
        return result;
    }

    /**
     * 根据角色查询用户
     */
    @GetMapping("/role/{role}")
    public Map<String, Object> getUsersByRole(@PathVariable String role) {
        Map<String, Object> result = new HashMap<>();
        try {
            List<User> userList = userService.getUsersByRole(role);
            result.put("success", true);
            result.put("data", userList);
        } catch (Exception e) {
            log.error("根据角色查询用户异常", e);
            result.put("success", false);
            result.put("message", "查询异常：" + e.getMessage());
        }
        return result;
    }

    /**
     * 修改密码
     */
    @PostMapping("/change-password")
    public Map<String, Object> changePassword(@RequestBody Map<String, Object> request) {
        Map<String, Object> result = new HashMap<>();
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            String oldPassword = request.get("oldPassword").toString();
            String newPassword = request.get("newPassword").toString();

            log.info("修改密码请求: userId={}", userId);

            boolean success = userService.changePassword(userId, oldPassword, newPassword);
            if (success) {
                result.put("success", true);
                result.put("message", "密码修改成功");
            } else {
                result.put("success", false);
                result.put("message", "密码修改失败，请检查旧密码");
            }
        } catch (Exception e) {
            log.error("修改密码异常", e);
            result.put("success", false);
            result.put("message", "修改异常：" + e.getMessage());
        }
        return result;
    }

    /**
     * 更新用户信誉分
     */
    @PostMapping("/update-credit")
    public Map<String, Object> updateCreditScore(@RequestBody Map<String, Object> request) {
        Map<String, Object> result = new HashMap<>();
        try {
            Long userId = Long.valueOf(request.get("userId").toString());
            Integer creditScore = Integer.valueOf(request.get("creditScore").toString());

            log.info("更新用户信誉分: userId={}, creditScore={}", userId, creditScore);

            boolean success = userService.updateUserCreditScore(userId, creditScore);
            if (success) {
                result.put("success", true);
                result.put("message", "信誉分更新成功");
            } else {
                result.put("success", false);
                result.put("message", "信誉分更新失败");
            }
        } catch (Exception e) {
            log.error("更新信誉分异常", e);
            result.put("success", false);
            result.put("message", "更新异常：" + e.getMessage());
        }
        return result;
    }
}
