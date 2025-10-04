package com.qf.repository;

import com.qf.entity.Reservation;
import com.qf.entity.Space;
import com.qf.entity.User;
import com.qf.entity.enums.ReservationStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

/**
 * 预约数据访问层
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Repository
public interface ReservationRepository extends JpaRepository<Reservation, Long>, JpaSpecificationExecutor<Reservation> {

        /**
         * 根据用户查找预约记录
         * 
         * @param user 用户
         * @return 预约列表
         */
        List<Reservation> findByUser(User user);

        /**
         * 分页查找用户预约记录
         * 
         * @param user     用户
         * @param pageable 分页参数
         * @return 预约分页列表
         */
        Page<Reservation> findByUser(User user, Pageable pageable);

        /**
         * 根据用户ID查找预约记录
         * 
         * @param userId 用户ID
         * @return 预约列表
         */
        List<Reservation> findByUserId(Long userId);

        /**
         * 根据空间查找预约记录
         * 
         * @param space 空间
         * @return 预约列表
         */
        List<Reservation> findBySpace(Space space);

        /**
         * 根据空间ID查找预约记录
         * 
         * @param spaceId 空间ID
         * @return 预约列表
         */
        List<Reservation> findBySpaceId(Long spaceId);

        /**
         * 根据预约状态查找预约记录
         * 
         * @param status 预约状态
         * @return 预约列表
         */
        List<Reservation> findByStatus(ReservationStatus status);

        /**
         * 根据用户和状态查找预约记录
         * 
         * @param user   用户
         * @param status 预约状态
         * @return 预约列表
         */
        List<Reservation> findByUserAndStatus(User user, ReservationStatus status);

        /**
         * 分页查找用户指定状态的预约记录
         * 
         * @param user     用户
         * @param status   预约状态
         * @param pageable 分页参数
         * @return 预约分页列表
         */
        Page<Reservation> findByUserAndStatus(User user, ReservationStatus status, Pageable pageable);

        /**
         * 根据用户ID和状态查找预约记录
         * 
         * @param userId 用户ID
         * @param status 预约状态
         * @return 预约列表
         */
        List<Reservation> findByUserIdAndStatus(Long userId, ReservationStatus status);

        /**
         * 根据空间ID和状态查找预约记录
         * 
         * @param spaceId 空间ID
         * @param status  预约状态
         * @return 预约列表
         */
        List<Reservation> findBySpaceIdAndStatus(Long spaceId, ReservationStatus status);

        /**
         * ========== 需求中的特殊查询方法 ==========
         */

        /**
         * 【需求1】查找在指定时间段内与指定空间冲突的预约
         * 用于检查新预约是否与现有预约冲突
         * 
         * @param spaceId   空间ID
         * @param startTime 开始时间
         * @param endTime   结束时间
         * @return 冲突的预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.space.id = :spaceId " +
                        "AND r.status IN ('PENDING', 'ACTIVE') " +
                        "AND r.startTime < :endTime AND r.endTime > :startTime")
        List<Reservation> findConflictingReservations(@Param("spaceId") Long spaceId,
                        @Param("startTime") LocalDateTime startTime,
                        @Param("endTime") LocalDateTime endTime);

        /**
         * 【需求2】查找所有状态为'PENDING'且开始时间早于指定时间的预约
         * 用于查找逾期未签到的预约
         * 
         * @param time 指定时间
         * @return 逾期预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.status = 'PENDING' " +
                        "AND r.startTime < :time")
        List<Reservation> findPendingReservationsBeforeTime(@Param("time") LocalDateTime time);

        /**
         * 根据状态和时间范围查找预约记录
         * 
         * @param status    预约状态
         * @param startTime 开始时间
         * @param endTime   结束时间
         * @return 预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.status = :status " +
                        "AND r.startTime >= :startTime AND r.startTime <= :endTime")
        List<Reservation> findByStatusAndStartTimeBetween(@Param("status") ReservationStatus status,
                        @Param("startTime") LocalDateTime startTime,
                        @Param("endTime") LocalDateTime endTime);

        /**
         * ========== 其他常用查询方法 ==========
         */

        /**
         * 根据时间范围查找预约记录
         * 
         * @param startTime 开始时间
         * @param endTime   结束时间
         * @return 预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.startTime >= :startTime AND r.endTime <= :endTime")
        List<Reservation> findByTimeRange(@Param("startTime") LocalDateTime startTime,
                        @Param("endTime") LocalDateTime endTime);

        /**
         * 查找用户的当前活跃预约
         * 
         * @param userId 用户ID
         * @param now    当前时间
         * @return 活跃预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.user.id = :userId " +
                        "AND r.status = 'ACTIVE' " +
                        "AND r.startTime <= :now AND r.endTime > :now")
        List<Reservation> findActiveReservationsByUser(@Param("userId") Long userId,
                        @Param("now") LocalDateTime now);

        /**
         * 查找空间的当前活跃预约
         * 
         * @param spaceId 空间ID
         * @param now     当前时间
         * @return 活跃预约
         */
        @Query("SELECT r FROM Reservation r WHERE r.space.id = :spaceId " +
                        "AND r.status = 'ACTIVE' " +
                        "AND r.startTime <= :now AND r.endTime > :now")
        Optional<Reservation> findActiveReservationBySpace(@Param("spaceId") Long spaceId,
                        @Param("now") LocalDateTime now);

        /**
         * 查找用户未来的预约
         * 
         * @param userId 用户ID
         * @param now    当前时间
         * @return 未来预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.user.id = :userId " +
                        "AND r.startTime > :now " +
                        "AND r.status IN ('PENDING', 'ACTIVE') " +
                        "ORDER BY r.startTime ASC")
        List<Reservation> findFutureReservationsByUser(@Param("userId") Long userId,
                        @Param("now") LocalDateTime now);

        /**
         * 查找空间未来的预约
         * 
         * @param spaceId 空间ID
         * @param now     当前时间
         * @return 未来预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.space.id = :spaceId " +
                        "AND r.startTime > :now " +
                        "AND r.status IN ('PENDING', 'ACTIVE') " +
                        "ORDER BY r.startTime ASC")
        List<Reservation> findFutureReservationsBySpace(@Param("spaceId") Long spaceId,
                        @Param("now") LocalDateTime now);

        /**
         * 查找今日的预约
         * 
         * @param startOfDay 今日开始时间
         * @param endOfDay   今日结束时间
         * @return 今日预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.startTime >= :startOfDay " +
                        "AND r.startTime < :endOfDay " +
                        "ORDER BY r.startTime ASC")
        List<Reservation> findTodayReservations(@Param("startOfDay") LocalDateTime startOfDay,
                        @Param("endOfDay") LocalDateTime endOfDay);

        /**
         * 查找需要签退的预约（已超过结束时间但未签退）
         * 
         * @param now 当前时间
         * @return 需要签退的预约列表
         */
        @Query("SELECT r FROM Reservation r WHERE r.status = 'ACTIVE' " +
                        "AND r.endTime < :now " +
                        "AND r.checkOutTime IS NULL")
        List<Reservation> findReservationsNeedingCheckOut(@Param("now") LocalDateTime now);

        /**
         * 统计用户的预约数量
         * 
         * @param userId 用户ID
         * @param status 预约状态（可选）
         * @return 预约数量
         */
        @Query("SELECT COUNT(r) FROM Reservation r WHERE r.user.id = :userId " +
                        "AND (:status IS NULL OR r.status = :status)")
        long countReservationsByUser(@Param("userId") Long userId,
                        @Param("status") ReservationStatus status);

        /**
         * 统计空间的预约数量
         * 
         * @param spaceId 空间ID
         * @param status  预约状态（可选）
         * @return 预约数量
         */
        @Query("SELECT COUNT(r) FROM Reservation r WHERE r.space.id = :spaceId " +
                        "AND (:status IS NULL OR r.status = :status)")
        long countReservationsBySpace(@Param("spaceId") Long spaceId,
                        @Param("status") ReservationStatus status);

        /**
         * 统计时间段内的预约数量
         * 
         * @param startTime 开始时间
         * @param endTime   结束时间
         * @param status    预约状态（可选）
         * @return 预约数量
         */
        @Query("SELECT COUNT(r) FROM Reservation r WHERE r.startTime >= :startTime " +
                        "AND r.startTime < :endTime " +
                        "AND (:status IS NULL OR r.status = :status)")
        long countReservationsInTimeRange(@Param("startTime") LocalDateTime startTime,
                        @Param("endTime") LocalDateTime endTime,
                        @Param("status") ReservationStatus status);

        /**
         * 查找用户最近的预约记录
         * 
         * @param userId 用户ID
         * @param limit  记录数量限制
         * @return 最近的预约列表
         */
        @Query(value = "SELECT * FROM t_reservation WHERE user_id = :userId " +
                        "ORDER BY created_time DESC LIMIT :limit", nativeQuery = true)
        List<Reservation> findRecentReservationsByUser(@Param("userId") Long userId,
                        @Param("limit") int limit);

        /**
         * 查找热门空间（按预约次数排序）
         * 
         * @param startTime 统计开始时间
         * @param endTime   统计结束时间
         * @param limit     返回数量限制
         * @return 空间ID和预约次数的统计结果
         */
        @Query("SELECT r.space.id, COUNT(r) as reservationCount FROM Reservation r " +
                        "WHERE r.createdTime >= :startTime AND r.createdTime < :endTime " +
                        "GROUP BY r.space.id " +
                        "ORDER BY reservationCount DESC")
        List<Object[]> findPopularSpaces(@Param("startTime") LocalDateTime startTime,
                        @Param("endTime") LocalDateTime endTime);
}
