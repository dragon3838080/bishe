package com.qf.service.impl;

import com.qf.entity.Reservation;
import com.qf.entity.Space;
import com.qf.entity.enums.ReservationStatus;
import com.qf.entity.enums.SpaceStatus;
import com.qf.entity.enums.SpaceType;
import com.qf.repository.ReservationRepository;
import com.qf.repository.SpaceRepository;
import com.qf.service.SpaceService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import javax.persistence.criteria.Predicate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * 空间业务逻辑实现类
 * 
 * @author 校园空间动态预约系统
 * @since 1.0
 */
@Slf4j
@Service
@Transactional
public class SpaceServiceImpl implements SpaceService {

    @Autowired
    private SpaceRepository spaceRepository;

    @Autowired
    private ReservationRepository reservationRepository;

    // ===== 管理员功能 =====

    @Override
    public Page<Space> findSpacesForAdmin(Pageable pageable, String keyword, SpaceType type, SpaceStatus status) {
        log.info("管理员分页查询空间: keyword={}, type={}, status={}", keyword, type, status);

        Specification<Space> spec = (root, query, criteriaBuilder) -> {
            List<Predicate> predicates = new ArrayList<>();

            // 关键词搜索（名称或位置）
            if (StringUtils.hasText(keyword)) {
                Predicate namePredicate = criteriaBuilder.like(
                        criteriaBuilder.lower(root.get("name")),
                        "%" + keyword.toLowerCase() + "%");
                Predicate locationPredicate = criteriaBuilder.like(
                        criteriaBuilder.lower(root.get("location")),
                        "%" + keyword.toLowerCase() + "%");
                predicates.add(criteriaBuilder.or(namePredicate, locationPredicate));
            }

            // 类型过滤
            if (type != null) {
                predicates.add(criteriaBuilder.equal(root.get("type"), type));
            }

            // 状态过滤
            if (status != null) {
                predicates.add(criteriaBuilder.equal(root.get("status"), status));
            }

            return criteriaBuilder.and(predicates.toArray(new Predicate[0]));
        };

        return spaceRepository.findAll(spec, pageable);
    }

    @Override
    public Space findSpaceById(Long id) {
        log.info("根据ID查询空间: id={}", id);

        if (id == null || id <= 0) {
            throw new IllegalArgumentException("空间ID不能为空或无效");
        }

        return spaceRepository.findById(id).orElse(null);
    }

    @Override
    public Space createSpace(Space space) {
        log.info("创建新空间: name={}", space.getName());

        // 校验空间名称唯一性
        if (spaceRepository.existsByName(space.getName())) {
            throw new IllegalArgumentException("空间名称已存在");
        }

        // 设置默认值
        if (space.getStatus() == null) {
            space.setStatus(SpaceStatus.AVAILABLE);
        }

        return spaceRepository.save(space);
    }

    @Override
    public Space updateSpace(Space space) {
        log.info("更新空间信息: id={}", space.getId());

        if (space.getId() == null) {
            throw new IllegalArgumentException("空间ID不能为空");
        }

        Space existingSpace = spaceRepository.findById(space.getId())
                .orElseThrow(() -> new IllegalArgumentException("空间不存在"));

        // 如果名称发生变化，检查唯一性
        if (!existingSpace.getName().equals(space.getName()) &&
                spaceRepository.existsByName(space.getName())) {
            throw new IllegalArgumentException("空间名称已存在");
        }

        return spaceRepository.save(space);
    }

    @Override
    public boolean deleteSpace(Long id) {
        log.info("删除空间: id={}", id);

        if (id == null || id <= 0) {
            throw new IllegalArgumentException("空间ID不能为空或无效");
        }

        Space space = spaceRepository.findById(id)
                .orElseThrow(() -> new IllegalArgumentException("空间不存在"));

        // 检查是否有进行中的预约
        List<Reservation> activeReservations = reservationRepository.findBySpaceIdAndStatus(id,
                ReservationStatus.ACTIVE);
        if (!activeReservations.isEmpty()) {
            throw new IllegalArgumentException("存在进行中的预约，无法删除空间");
        }

        // 检查是否有待确认的预约
        List<Reservation> pendingReservations = reservationRepository.findBySpaceIdAndStatus(id,
                ReservationStatus.PENDING);
        if (!pendingReservations.isEmpty()) {
            throw new IllegalArgumentException("存在待确认的预约，无法删除空间");
        }

        spaceRepository.deleteById(id);
        return true;
    }

    // ===== 公共功能 =====

    @Override
    public Page<Space> findAvailableSpaces(Pageable pageable, SpaceType type, String keyword,
            LocalDateTime startTime, LocalDateTime endTime) {
        log.info("公共查询可用空间: type={}, keyword={}, startTime={}, endTime={}",
                type, keyword, startTime, endTime);

        Specification<Space> spec = (root, query, criteriaBuilder) -> {
            List<Predicate> predicates = new ArrayList<>();

            // 只返回可用状态的空间
            predicates.add(criteriaBuilder.equal(root.get("status"), SpaceStatus.AVAILABLE));

            // 类型过滤
            if (type != null) {
                predicates.add(criteriaBuilder.equal(root.get("type"), type));
            }

            // 关键词搜索
            if (StringUtils.hasText(keyword)) {
                Predicate namePredicate = criteriaBuilder.like(
                        criteriaBuilder.lower(root.get("name")),
                        "%" + keyword.toLowerCase() + "%");
                Predicate locationPredicate = criteriaBuilder.like(
                        criteriaBuilder.lower(root.get("location")),
                        "%" + keyword.toLowerCase() + "%");
                predicates.add(criteriaBuilder.or(namePredicate, locationPredicate));
            }

            return criteriaBuilder.and(predicates.toArray(new Predicate[0]));
        };

        Page<Space> spacePage = spaceRepository.findAll(spec, pageable);

        // 如果指定了时间范围，过滤掉在该时间段有冲突预约的空间
        if (startTime != null && endTime != null) {
            List<Space> availableSpaces = new ArrayList<>();
            for (Space space : spacePage.getContent()) {
                if (isSpaceAvailable(space.getId(), startTime, endTime)) {
                    availableSpaces.add(space);
                }
            }
            spacePage.getContent().clear();
            spacePage.getContent().addAll(availableSpaces);
        }

        return spacePage;
    }

    @Override
    public Space findAvailableSpaceById(Long id) {
        log.info("公共查询空间详情: id={}", id);

        if (id == null || id <= 0) {
            return null;
        }

        Space space = spaceRepository.findById(id).orElse(null);

        // 只返回可用状态的空间
        if (space != null && space.getStatus() == SpaceStatus.AVAILABLE) {
            return space;
        }

        return null;
    }

    // ===== 辅助功能 =====

    @Override
    public boolean isSpaceAvailable(Long spaceId, LocalDateTime startTime, LocalDateTime endTime) {
        log.debug("检查空间可用性: spaceId={}, startTime={}, endTime={}", spaceId, startTime, endTime);

        if (spaceId == null || startTime == null || endTime == null) {
            return false;
        }

        if (startTime.isAfter(endTime) || startTime.isBefore(LocalDateTime.now())) {
            return false;
        }

        // 查找冲突的预约
        List<Reservation> conflictingReservations = reservationRepository
                .findConflictingReservations(spaceId, startTime, endTime);

        boolean available = conflictingReservations.isEmpty();
        log.debug("空间可用性检查结果: spaceId={}, available={}, conflictCount={}",
                spaceId, available, conflictingReservations.size());

        return available;
    }
}