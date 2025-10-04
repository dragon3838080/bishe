package com.qf.dao;

import com.qf.entity.Reservation;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 预约数据访问层接口
 * 对应数据库表：t_reservation
 */
@Mapper
@Repository
public interface ReservationDao {

    /**
     * 创建新预约
     * 
     * @param reservation 预约信息
     * @return 影响行数
     */
    int insertReservation(Reservation reservation);

    /**
     * 根据预约ID查询预约详情
     * 
     * @param id 预约ID
     * @return 预约信息
     */
    Reservation selectReservationById(@Param("id") Long id);

    /**
     * 查询用户的预约列表
     * 
     * @param userId 用户ID
     * @param status 预约状态（可选）
     * @return 预约列表
     */
    List<Reservation> selectReservationsByUserId(@Param("userId") Long userId, @Param("status") String status);

    /**
     * 查询空间的预约列表
     * 
     * @param spaceId   空间ID
     * @param startTime 开始时间（可选）
     * @param endTime   结束时间（可选）
     * @return 预约列表
     */
    List<Reservation> selectReservationsBySpaceId(@Param("spaceId") Long spaceId,
            @Param("startTime") LocalDateTime startTime,
            @Param("endTime") LocalDateTime endTime);

    /**
     * 检查时间段冲突的预约
     * 
     * @param spaceId   空间ID
     * @param startTime 开始时间
     * @param endTime   结束时间
     * @param excludeId 排除的预约ID（用于更新时排除自己）
     * @return 冲突的预约列表
     */
    List<Reservation> selectConflictingReservations(@Param("spaceId") Long spaceId,
            @Param("startTime") LocalDateTime startTime,
            @Param("endTime") LocalDateTime endTime,
            @Param("excludeId") Long excludeId);

    /**
     * 分页查询所有预约
     * 
     * @param offset 偏移量
     * @param limit  限制条数
     * @param status 预约状态（可选）
     * @return 预约列表
     */
    List<Reservation> selectReservationsByPage(@Param("offset") int offset,
            @Param("limit") int limit,
            @Param("status") String status);

    /**
     * 更新预约信息
     * 
     * @param reservation 预约信息
     * @return 影响行数
     */
    int updateReservation(Reservation reservation);

    /**
     * 更新预约状态
     * 
     * @param id     预约ID
     * @param status 新状态
     * @return 影响行数
     */
    int updateReservationStatus(@Param("id") Long id, @Param("status") String status);

    /**
     * 签到
     * 
     * @param id          预约ID
     * @param checkInTime 签到时间
     * @return 影响行数
     */
    int updateCheckInTime(@Param("id") Long id, @Param("checkInTime") LocalDateTime checkInTime);

    /**
     * 签退
     * 
     * @param id           预约ID
     * @param checkOutTime 签退时间
     * @return 影响行数
     */
    int updateCheckOutTime(@Param("id") Long id, @Param("checkOutTime") LocalDateTime checkOutTime);

    /**
     * 取消预约
     * 
     * @param id 预约ID
     * @return 影响行数
     */
    int cancelReservation(@Param("id") Long id);

    /**
     * 删除预约
     * 
     * @param id 预约ID
     * @return 影响行数
     */
    int deleteReservation(@Param("id") Long id);

    /**
     * 统计预约总数
     * 
     * @return 预约总数
     */
    int countReservations();

    /**
     * 统计用户预约次数
     * 
     * @param userId 用户ID
     * @return 预约次数
     */
    int countUserReservations(@Param("userId") Long userId);

    /**
     * 查询即将开始的预约（用于提醒）
     * 
     * @param minutes 提前分钟数
     * @return 即将开始的预约列表
     */
    List<Reservation> selectUpcomingReservations(@Param("minutes") int minutes);

    /**
     * 查询逾期未签到的预约
     * 
     * @param minutes 逾期分钟数
     * @return 逾期预约列表
     */
    List<Reservation> selectOverdueReservations(@Param("minutes") int minutes);

    /**
     * 查询预约详情（包含用户和空间信息）
     * 
     * @param id 预约ID
     * @return 预约详情
     */
    Reservation selectReservationWithDetails(@Param("id") Long id);

    /**
     * 查询用户预约历史统计
     * 
     * @param userId 用户ID
     * @return 预约统计信息
     */
    List<Reservation> selectUserReservationHistory(@Param("userId") Long userId);
}
