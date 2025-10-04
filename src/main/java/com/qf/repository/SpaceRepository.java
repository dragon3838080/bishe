package com.qf.repository;

import com.qf.entity.Space;
import com.qf.entity.enums.SpaceStatus;
import com.qf.entity.enums.SpaceType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalTime;
import java.util.List;
import java.util.Optional;

/**
 * 空间数据访问层
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Repository
public interface SpaceRepository extends JpaRepository<Space, Long>, JpaSpecificationExecutor<Space> {

        /**
         * 根据空间名称查找空间
         * 
         * @param name 空间名称
         * @return 空间信息
         */
        Optional<Space> findByName(String name);

        /**
         * 检查空间名称是否存在
         * 
         * @param name 空间名称
         * @return 是否存在
         */
        boolean existsByName(String name);

        /**
         * 根据空间类型查找空间
         * 
         * @param type 空间类型
         * @return 空间列表
         */
        List<Space> findByType(SpaceType type);

        /**
         * 根据空间状态查找空间
         * 
         * @param status 空间状态
         * @return 空间列表
         */
        List<Space> findByStatus(SpaceStatus status);

        /**
         * 查找所有可用空间
         * 
         * @return 可用空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.status = 'AVAILABLE'")
        List<Space> findAllAvailableSpaces();

        /**
         * 根据位置关键字模糊查询空间
         * 
         * @param location 位置关键字
         * @return 空间列表
         */
        List<Space> findByLocationContaining(String location);

        /**
         * 根据空间名称模糊查询空间
         * 
         * @param name 空间名称关键字
         * @return 空间列表
         */
        List<Space> findByNameContaining(String name);

        /**
         * 根据容纳人数范围查找空间
         * 
         * @param minCapacity 最小容纳人数
         * @param maxCapacity 最大容纳人数
         * @return 空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.capacity BETWEEN :minCapacity AND :maxCapacity AND s.status = 'AVAILABLE'")
        List<Space> findByCapacityBetweenAndAvailable(@Param("minCapacity") Integer minCapacity,
                        @Param("maxCapacity") Integer maxCapacity);

        /**
         * 根据价格范围查找空间
         * 
         * @param minPrice 最小价格
         * @param maxPrice 最大价格
         * @return 空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.pricePerHour BETWEEN :minPrice AND :maxPrice AND s.status = 'AVAILABLE'")
        List<Space> findByPriceRangeAndAvailable(@Param("minPrice") BigDecimal minPrice,
                        @Param("maxPrice") BigDecimal maxPrice);

        /**
         * 查找免费的可用空间
         * 
         * @return 免费空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.pricePerHour = 0.00 AND s.status = 'AVAILABLE'")
        List<Space> findFreeAvailableSpaces();

        /**
         * 根据空间类型和状态查找空间
         * 
         * @param type   空间类型
         * @param status 空间状态
         * @return 空间列表
         */
        List<Space> findByTypeAndStatus(SpaceType type, SpaceStatus status);

        /**
         * 查找指定时间段内开放的可用空间
         * 
         * @param startTime 开始时间
         * @param endTime   结束时间
         * @return 空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.status = 'AVAILABLE' " +
                        "AND s.openTime <= :startTime AND s.closeTime >= :endTime")
        List<Space> findOpenSpacesDuringTime(@Param("startTime") LocalTime startTime,
                        @Param("endTime") LocalTime endTime);

        /**
         * 根据设备关键字查找空间
         * 
         * @param equipment 设备关键字
         * @return 空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.equipment LIKE %:equipment% AND s.status = 'AVAILABLE'")
        List<Space> findByEquipmentContaining(@Param("equipment") String equipment);

        /**
         * 统计不同类型的空间数量
         * 
         * @param type 空间类型
         * @return 空间数量
         */
        long countByType(SpaceType type);

        /**
         * 统计不同状态的空间数量
         * 
         * @param status 空间状态
         * @return 空间数量
         */
        long countByStatus(SpaceStatus status);

        /**
         * 统计可用空间数量
         * 
         * @return 可用空间数量
         */
        @Query("SELECT COUNT(s) FROM Space s WHERE s.status = 'AVAILABLE'")
        long countAvailableSpaces();

        /**
         * 根据最小容纳人数查找空间
         * 
         * @param minCapacity 最小容纳人数
         * @return 空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.capacity >= :minCapacity AND s.status = 'AVAILABLE'")
        List<Space> findByMinimumCapacityAndAvailable(@Param("minCapacity") Integer minCapacity);

        /**
         * 查找支持长时间预约的空间
         * 
         * @param minDuration 最小预约时长(分钟)
         * @return 空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.maxBookingDuration >= :minDuration AND s.status = 'AVAILABLE'")
        List<Space> findByMinimumDurationAndAvailable(@Param("minDuration") Integer minDuration);

        /**
         * 根据可提前预约天数查找空间
         * 
         * @param days 提前预约天数
         * @return 空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.advanceBookingDays >= :days AND s.status = 'AVAILABLE'")
        List<Space> findByAdvanceBookingDaysAndAvailable(@Param("days") Integer days);

        /**
         * 综合条件查询空间
         * 
         * @param type        空间类型（可选）
         * @param minCapacity 最小容纳人数（可选）
         * @param maxPrice    最大价格（可选）
         * @return 空间列表
         */
        @Query("SELECT s FROM Space s WHERE s.status = 'AVAILABLE' " +
                        "AND (:type IS NULL OR s.type = :type) " +
                        "AND (:minCapacity IS NULL OR s.capacity >= :minCapacity) " +
                        "AND (:maxPrice IS NULL OR s.pricePerHour <= :maxPrice)")
        List<Space> findByMultipleConditions(@Param("type") SpaceType type,
                        @Param("minCapacity") Integer minCapacity,
                        @Param("maxPrice") BigDecimal maxPrice);
}
