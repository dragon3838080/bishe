package com.qf.controller;

import com.qf.dto.request.SpaceCreateRequest;
import com.qf.dto.request.SpaceUpdateRequest;
import com.qf.dto.response.ApiResponse;
import com.qf.dto.response.PageResponse;
import com.qf.entity.Space;
import com.qf.entity.enums.SpaceStatus;
import com.qf.entity.enums.SpaceType;
import com.qf.service.SpaceService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.time.LocalDateTime;

/**
 * 空间管理控制器
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@RestController
@Validated
public class SpaceController {

    @Autowired
    private SpaceService spaceService;

    // ===== 管理员空间管理接口 =====

    /**
     * 获取所有空间（管理员）
     */
    @GetMapping("/api/admin/spaces")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<PageResponse<Space>> getAllSpacesForAdmin(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) SpaceType type,
            @RequestParam(required = false) SpaceStatus status) {
        try {
            log.info("管理员查询空间列表: page={}, size={}, keyword={}, type={}, status={}",
                    page, size, keyword, type, status);

            Pageable pageable = PageRequest.of(page, size, Sort.by("createdTime").descending());
            Page<Space> spacePage = spaceService.findSpacesForAdmin(pageable, keyword, type, status);

            PageResponse<Space> pageResponse = PageResponse.of(
                    spacePage.getContent(),
                    page,
                    size,
                    spacePage.getTotalElements());

            return ApiResponse.success("查询成功", pageResponse);
        } catch (Exception e) {
            log.error("管理员查询空间列表异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 根据ID获取空间详情（管理员）
     */
    @GetMapping("/api/admin/spaces/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Space> getSpaceByIdForAdmin(@PathVariable Long id) {
        try {
            log.info("管理员查询空间详情: id={}", id);

            Space space = spaceService.findSpaceById(id);
            if (space == null) {
                return ApiResponse.error("空间不存在");
            }

            return ApiResponse.success("查询成功", space);
        } catch (Exception e) {
            log.error("管理员查询空间详情异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 创建新空间（管理员）
     */
    @PostMapping("/api/admin/spaces")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Space> createSpace(@Valid @RequestBody SpaceCreateRequest request) {
        try {
            log.info("管理员创建空间: name={}", request.getName());

            Space space = new Space();
            BeanUtils.copyProperties(request, space);
            space.setStatus(SpaceStatus.AVAILABLE);

            Space createdSpace = spaceService.createSpace(space);
            return ApiResponse.success("空间创建成功", createdSpace);
        } catch (IllegalArgumentException e) {
            log.warn("管理员创建空间失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("管理员创建空间异常", e);
            return ApiResponse.error("创建失败，请稍后重试");
        }
    }

    /**
     * 更新空间信息（管理员）
     */
    @PutMapping("/api/admin/spaces/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Space> updateSpace(@PathVariable Long id, @Valid @RequestBody SpaceUpdateRequest request) {
        try {
            log.info("管理员更新空间: id={}", id);

            Space existingSpace = spaceService.findSpaceById(id);
            if (existingSpace == null) {
                return ApiResponse.error("空间不存在");
            }

            // 复制非空属性
            if (request.getName() != null)
                existingSpace.setName(request.getName());
            if (request.getLocation() != null)
                existingSpace.setLocation(request.getLocation());
            if (request.getType() != null)
                existingSpace.setType(request.getType());
            if (request.getDescription() != null)
                existingSpace.setDescription(request.getDescription());
            if (request.getCapacity() != null)
                existingSpace.setCapacity(request.getCapacity());
            if (request.getHourlyRate() != null)
                existingSpace.setPricePerHour(request.getHourlyRate());
            if (request.getEquipment() != null)
                existingSpace.setEquipment(request.getEquipment());
            if (request.getRules() != null)
                existingSpace.setRules(request.getRules());
            if (request.getStatus() != null)
                existingSpace.setStatus(request.getStatus());

            Space updatedSpace = spaceService.updateSpace(existingSpace);
            return ApiResponse.success("空间更新成功", updatedSpace);
        } catch (IllegalArgumentException e) {
            log.warn("管理员更新空间失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("管理员更新空间异常", e);
            return ApiResponse.error("更新失败，请稍后重试");
        }
    }

    /**
     * 删除空间（管理员）
     */
    @DeleteMapping("/api/admin/spaces/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    public ApiResponse<Void> deleteSpace(@PathVariable Long id) {
        try {
            log.info("管理员删除空间: id={}", id);

            boolean deleted = spaceService.deleteSpace(id);
            if (deleted) {
                return ApiResponse.success("空间删除成功", (Void) null);
            } else {
                return ApiResponse.error("删除失败，可能存在关联的预约记录");
            }
        } catch (IllegalArgumentException e) {
            log.warn("管理员删除空间失败: {}", e.getMessage());
            return ApiResponse.error(e.getMessage());
        } catch (Exception e) {
            log.error("管理员删除空间异常", e);
            return ApiResponse.error("删除失败，请稍后重试");
        }
    }

    // ===== 公共空间查询接口 =====

    /**
     * 获取可用空间列表（公共接口）
     */
    @GetMapping("/api/spaces")
    public ApiResponse<PageResponse<Space>> getAvailableSpaces(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(required = false) SpaceType type,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime startTime,
            @RequestParam(required = false) @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss") LocalDateTime endTime) {
        try {
            log.info("公共查询可用空间: page={}, size={}, type={}, keyword={}, startTime={}, endTime={}",
                    page, size, type, keyword, startTime, endTime);

            Pageable pageable = PageRequest.of(page, size, Sort.by("name"));
            Page<Space> spacePage = spaceService.findAvailableSpaces(pageable, type, keyword, startTime, endTime);

            PageResponse<Space> pageResponse = PageResponse.of(
                    spacePage.getContent(),
                    page,
                    size,
                    spacePage.getTotalElements());

            return ApiResponse.success("查询成功", pageResponse);
        } catch (Exception e) {
            log.error("公共查询可用空间异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

    /**
     * 获取空间详情（公共接口）
     */
    @GetMapping("/api/spaces/{id}")
    public ApiResponse<Space> getSpaceById(@PathVariable Long id) {
        try {
            log.info("公共查询空间详情: id={}", id);

            Space space = spaceService.findAvailableSpaceById(id);
            if (space == null) {
                return ApiResponse.error("空间不存在或不可用");
            }

            return ApiResponse.success("查询成功", space);
        } catch (Exception e) {
            log.error("公共查询空间详情异常", e);
            return ApiResponse.error("查询失败，请稍后重试");
        }
    }

}
