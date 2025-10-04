package com.qf.dao;

import com.qf.entity.Space;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 空间数据访问层接口
 * 对应数据库表：t_space
 */
@Mapper
@Repository
public interface SpaceDao {

    /**
     * 添加新空间
     * 
     * @param space 空间信息
     * @return 影响行数
     */
    int insertSpace(Space space);

    /**
     * 根据空间ID查询空间
     * 
     * @param id 空间ID
     * @return 空间信息
     */
    Space selectSpaceById(@Param("id") Long id);

    /**
     * 查询所有空间列表
     * 
     * @return 空间列表
     */
    List<Space> selectAllSpaces();

    /**
     * 根据空间类型查询空间列表
     * 
     * @param type 空间类型
     * @return 空间列表
     */
    List<Space> selectSpacesByType(@Param("type") String type);

    /**
     * 根据空间状态查询空间列表
     * 
     * @param status 空间状态
     * @return 空间列表
     */
    List<Space> selectSpacesByStatus(@Param("status") String status);

    /**
     * 查询可用空间（在指定时间段内未被预约）
     * 
     * @param startTime 开始时间
     * @param endTime   结束时间
     * @param spaceType 空间类型（可选）
     * @return 可用空间列表
     */
    List<Space> selectAvailableSpaces(@Param("startTime") LocalDateTime startTime,
            @Param("endTime") LocalDateTime endTime,
            @Param("spaceType") String spaceType);

    /**
     * 分页查询空间列表
     * 
     * @param offset  偏移量
     * @param limit   限制条数
     * @param keyword 搜索关键词（可选）
     * @param type    空间类型（可选）
     * @return 空间列表
     */
    List<Space> selectSpacesByPage(@Param("offset") int offset,
            @Param("limit") int limit,
            @Param("keyword") String keyword,
            @Param("type") String type);

    /**
     * 更新空间信息
     * 
     * @param space 空间信息
     * @return 影响行数
     */
    int updateSpace(Space space);

    /**
     * 更新空间状态
     * 
     * @param id     空间ID
     * @param status 新状态
     * @return 影响行数
     */
    int updateSpaceStatus(@Param("id") Long id, @Param("status") String status);

    /**
     * 删除空间
     * 
     * @param id 空间ID
     * @return 影响行数
     */
    int deleteSpace(@Param("id") Long id);

    /**
     * 统计空间总数
     * 
     * @return 空间总数
     */
    int countSpaces();

    /**
     * 根据位置搜索空间
     * 
     * @param location 位置关键词
     * @return 空间列表
     */
    List<Space> selectSpacesByLocation(@Param("location") String location);

    /**
     * 查询热门空间（预约次数最多）
     * 
     * @param limit 限制数量
     * @return 热门空间列表
     */
    List<Space> selectPopularSpaces(@Param("limit") int limit);
}
