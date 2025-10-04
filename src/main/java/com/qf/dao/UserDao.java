package com.qf.dao;

import com.qf.entity.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

/**
 * 用户数据访问层接口
 * 对应数据库表：t_user
 */
@Mapper
@Repository
public interface UserDao {

    /**
     * 用户注册 - 插入新用户
     * 
     * @param user 用户信息
     * @return 影响行数
     */
    int insertUser(User user);

    /**
     * 根据用户名查询用户
     * 
     * @param username 用户名
     * @return 用户信息
     */
    User selectUserByUsername(@Param("username") String username);

    /**
     * 根据用户ID查询用户
     * 
     * @param id 用户ID
     * @return 用户信息
     */
    User selectUserById(@Param("id") Long id);

    /**
     * 用户登录验证
     * 
     * @param username 用户名
     * @param password 密码
     * @return 用户信息（验证成功）或 null（验证失败）
     */
    User selectUserForLogin(@Param("username") String username, @Param("password") String password);

    /**
     * 更新用户信息
     * 
     * @param user 用户信息
     * @return 影响行数
     */
    int updateUser(User user);

    /**
     * 更新用户信誉分
     * 
     * @param userId      用户ID
     * @param creditScore 新的信誉分
     * @return 影响行数
     */
    int updateUserCreditScore(@Param("userId") Long userId, @Param("creditScore") Integer creditScore);

    /**
     * 删除用户
     * 
     * @param id 用户ID
     * @return 影响行数
     */
    int deleteUser(@Param("id") Long id);

    /**
     * 查询所有用户列表（分页）
     * 
     * @param offset 偏移量
     * @param limit  限制条数
     * @return 用户列表
     */
    List<User> selectUserList(@Param("offset") int offset, @Param("limit") int limit);

    /**
     * 根据角色查询用户列表
     * 
     * @param role 用户角色
     * @return 用户列表
     */
    List<User> selectUsersByRole(@Param("role") String role);

    /**
     * 统计用户总数
     * 
     * @return 用户总数
     */
    int countUsers();

    /**
     * 检查用户名是否存在
     * 
     * @param username 用户名
     * @return 存在数量
     */
    int checkUsernameExists(@Param("username") String username);
}
