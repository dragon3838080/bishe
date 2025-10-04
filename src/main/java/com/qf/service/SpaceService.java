package com.qf.service;

import com.qf.entity.Space;
import com.qf.entity.enums.SpaceStatus;
import com.qf.entity.enums.SpaceType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 空间业务逻辑接口
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
public interface SpaceService {

    // ===== 管理员功能 =====

    /**
     * 分页查询空间（管理员）
     */
    Page<Space> findSpacesForAdmin(Pageable pageable, String keyword, SpaceType type, SpaceStatus status);

    /**
     * 根据ID查询空间（管理员）
     */
    Space findSpaceById(Long id);

    /**
     * 创建新空间
     */
    Space createSpace(Space space);

    /**
     * 更新空间信息
     */
    Space updateSpace(Space space);

    /**
     * 删除空间
     */
    boolean deleteSpace(Long id);

    // ===== 公共功能 =====

    /**
     * 分页查询可用空间（公共接口）
     */
    Page<Space> findAvailableSpaces(Pageable pageable, SpaceType type, String keyword,
            LocalDateTime startTime, LocalDateTime endTime);

    /**
     * 根据ID查询可用空间（公共接口）
     */
    Space findAvailableSpaceById(Long id);

    // ===== 辅助功能 =====

    /**
     * 检查空间在指定时间是否可用
     */
    boolean isSpaceAvailable(Long spaceId, LocalDateTime startTime, LocalDateTime endTime);
}
