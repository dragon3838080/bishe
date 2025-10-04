package com.qf.repository;

import com.qf.entity.User;
import com.qf.entity.enums.UserRole;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

/**
 * 用户数据访问层
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Repository
public interface UserRepository extends JpaRepository<User, Long> {

        /**
         * 根据用户名查找用户
         * 
         * @param username 用户名
         * @return 用户信息
         */
        Optional<User> findByUsername(String username);

        /**
         * 根据邮箱查找用户
         * 
         * @param email 邮箱
         * @return 用户信息
         */
        Optional<User> findByEmail(String email);

        /**
         * 根据学号查找用户
         * 
         * @param studentId 学号
         * @return 用户信息
         */
        Optional<User> findByStudentId(String studentId);

        /**
         * 根据手机号查找用户
         * 
         * @param phone 手机号
         * @return 用户信息
         */
        Optional<User> findByPhone(String phone);

        /**
         * 检查用户名是否存在
         * 
         * @param username 用户名
         * @return 是否存在
         */
        boolean existsByUsername(String username);

        /**
         * 检查邮箱是否存在
         * 
         * @param email 邮箱
         * @return 是否存在
         */
        boolean existsByEmail(String email);

        /**
         * 检查学号是否存在
         * 
         * @param studentId 学号
         * @return 是否存在
         */
        boolean existsByStudentId(String studentId);

        /**
         * 根据角色查找用户
         * 
         * @param role 用户角色
         * @return 用户列表
         */
        List<User> findByRole(UserRole role);

        /**
         * 根据状态查找用户
         * 
         * @param status 用户状态
         * @return 用户列表
         */
        List<User> findByStatus(Integer status);

        /**
         * 查找所有活跃用户
         * 
         * @return 活跃用户列表
         */
        @Query("SELECT u FROM User u WHERE u.status = 1")
        List<User> findAllActiveUsers();

        /**
         * 根据信誉分范围查找用户
         * 
         * @param minCredit 最小信誉分
         * @param maxCredit 最大信誉分
         * @return 用户列表
         */
        @Query("SELECT u FROM User u WHERE u.creditScore BETWEEN :minCredit AND :maxCredit")
        List<User> findByeCreditScoreBetween(@Param("minCredit") Integer minCredit,
                        @Param("maxCredit") Integer maxCredit);

        /**
         * 查找信誉分低于指定值的用户
         * 
         * @param creditScore 信誉分阈值
         * @return 用户列表
         */
        List<User> findByCreditScoreLessThan(Integer creditScore);

        /**
         * 根据真实姓名模糊查询用户
         * 
         * @param realName 真实姓名关键字
         * @return 用户列表
         */
        List<User> findByRealNameContaining(String realName);

        /**
         * 统计指定角色的用户数量
         * 
         * @param role 用户角色
         * @return 用户数量
         */
        long countByRole(UserRole role);

        /**
         * 统计活跃用户数量
         * 
         * @return 活跃用户数量
         */
        @Query("SELECT COUNT(u) FROM User u WHERE u.status = 1")
        long countActiveUsers();

        /**
         * 根据用户名和密码查找用户（用于登录验证）
         *
         * @param username 用户名
         * @param password 密码
         * @return 用户信息
         */
        @Query("SELECT u FROM User u WHERE u.username = :username AND u.password = :password AND u.status = 1")
        Optional<User> findByUsernameAndPasswordAndStatusActive(@Param("username") String username,
                        @Param("password") String password);

        /**
         * 根据用户名、真实姓名或邮箱进行模糊查询
         *
         * @param username 用户名
         * @param realName 真实姓名
         * @param email    邮箱
         * @param pageable 分页参数
         * @return 用户分页结果
         */
        @Query("SELECT u FROM User u WHERE u.username LIKE %:username% OR u.realName LIKE %:realName% OR u.email LIKE %:email%")
        Page<User> findByUsernameContainingOrRealNameContainingOrEmailContaining(
                        @Param("username") String username,
                        @Param("realName") String realName,
                        @Param("email") String email,
                        Pageable pageable);

        /**
         * 重置所有用户信誉分为100
         */
        @Modifying
        @Query("UPDATE User u SET u.creditScore = 100")
        void resetAllCreditScores();
}
