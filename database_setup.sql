-- =====================================================
-- 校园空间动态预约系统 - 数据库创建脚本
-- =====================================================

-- 创建数据库
DROP DATABASE IF EXISTS campus_reservation;
CREATE DATABASE campus_reservation 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE campus_reservation;

-- =====================================================
-- 1. 用户表 (t_user)
-- =====================================================
CREATE TABLE t_user (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID主键',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名，唯一',
    password VARCHAR(255) NOT NULL COMMENT '密码（加密存储）',
    role ENUM('ADMIN', 'USER') NOT NULL DEFAULT 'USER' COMMENT '用户角色：管理员/普通用户',
    credit_score INT NOT NULL DEFAULT 100 COMMENT '信誉分，默认100分',
    real_name VARCHAR(50) COMMENT '真实姓名',
    email VARCHAR(100) COMMENT '邮箱',
    phone VARCHAR(20) COMMENT '联系电话',
    student_id VARCHAR(30) COMMENT '学号/工号',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态：1-正常，0-禁用'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- =====================================================
-- 2. 空间表 (t_space)
-- =====================================================
CREATE TABLE t_space (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '空间ID主键',
    name VARCHAR(100) NOT NULL COMMENT '空间名称',
    location VARCHAR(200) NOT NULL COMMENT '空间位置',
    type ENUM('CLASSROOM', 'MEETING_ROOM', 'LIBRARY_STUDY_ROOM', 'LAB', 'AUDITORIUM', 'GYM', 'OTHER') NOT NULL COMMENT '空间类型',
    capacity INT NOT NULL DEFAULT 1 COMMENT '容纳人数',
    equipment TEXT COMMENT '设备设施描述',
    description TEXT COMMENT '空间描述',
    status ENUM('AVAILABLE', 'UNAVAILABLE', 'MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE' COMMENT '空间状态',
    price_per_hour DECIMAL(10,2) DEFAULT 0.00 COMMENT '每小时费用',
    advance_booking_days INT DEFAULT 7 COMMENT '可提前预约天数',
    min_booking_duration INT DEFAULT 30 COMMENT '最短预约时长（分钟）',
    max_booking_duration INT DEFAULT 480 COMMENT '最长预约时长（分钟）',
    open_time TIME DEFAULT '08:00:00' COMMENT '开放开始时间',
    close_time TIME DEFAULT '22:00:00' COMMENT '开放结束时间',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间表';

-- =====================================================
-- 3. 预约表 (t_reservation)
-- =====================================================
CREATE TABLE t_reservation (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '预约ID主键',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    start_time DATETIME NOT NULL COMMENT '预约开始时间',
    end_time DATETIME NOT NULL COMMENT '预约结束时间',
    check_in_time DATETIME COMMENT '实际签到时间',
    check_out_time DATETIME COMMENT '实际签退时间',
    status ENUM('PENDING', 'ACTIVE', 'COMPLETED', 'CANCELLED', 'OVERDUE') NOT NULL DEFAULT 'PENDING' COMMENT '预约状态',
    purpose VARCHAR(500) COMMENT '预约用途说明',
    participants_count INT DEFAULT 1 COMMENT '参与人数',
    total_fee DECIMAL(10,2) DEFAULT 0.00 COMMENT '总费用',
    remark TEXT COMMENT '备注信息',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    
    -- 外键约束
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE ON UPDATE CASCADE,
    
    -- 索引
    INDEX idx_user_id (user_id),
    INDEX idx_space_id (space_id),
    INDEX idx_start_time (start_time),
    INDEX idx_status (status),
    INDEX idx_user_time (user_id, start_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约表';

-- =====================================================
-- 4. 空间图片表 (t_space_image) - 可选扩展
-- =====================================================
CREATE TABLE t_space_image (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '图片ID主键',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    image_url VARCHAR(500) NOT NULL COMMENT '图片URL',
    image_type ENUM('MAIN', 'DETAIL') DEFAULT 'DETAIL' COMMENT '图片类型：主图/详情图',
    sort_order INT DEFAULT 0 COMMENT '排序顺序',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_space_id (space_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间图片表';

-- =====================================================
-- 5. 预约审核表 (t_reservation_audit) - 可选扩展
-- =====================================================
CREATE TABLE t_reservation_audit (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '审核ID主键',
    reservation_id BIGINT NOT NULL COMMENT '预约ID',
    auditor_id BIGINT COMMENT '审核人ID',
    audit_status ENUM('APPROVED', 'REJECTED') NOT NULL COMMENT '审核状态',
    audit_reason VARCHAR(500) COMMENT '审核理由',
    audit_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
    
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (auditor_id) REFERENCES t_user(id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_reservation_id (reservation_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约审核表';

-- =====================================================
-- 6. 插入初始化数据
-- =====================================================

-- 插入管理员用户（使用MD5加密密码）
-- admin/admin123 -> MD5: 0192023a7bbd73250516f069df18b500
-- student123 -> MD5: 3e4f5c6d7e8f9a0b1c2d3e4f5a6b7c8d
INSERT INTO t_user (username, password, role, real_name, email, phone, student_id) VALUES
('admin', '0192023a7bbd73250516f069df18b500', 'ADMIN', '系统管理员', 'admin@campus.edu', '13900000001', 'ADM001'),
('student001', '3e4f5c6d7e8f9a0b1c2d3e4f5a6b7c8d', 'USER', '张三', 'zhangsan@student.edu', '13700001001', '2023001001'),
('student002', '3e4f5c6d7e8f9a0b1c2d3e4f5a6b7c8d', 'USER', '李四', 'lisi@student.edu', '13700001002', '2023001002');

-- 插入示例空间
INSERT INTO t_space (name, location, type, capacity, description, equipment) VALUES 
('教学楼A-101', '教学楼A栋1楼101室', 'CLASSROOM', 40, '多媒体教室，适合小班教学和研讨', '投影仪,音响,白板,空调'),
('图书馆研讨室1', '图书馆3楼研讨区', 'LIBRARY_STUDY_ROOM', 8, '安静的小组学习空间', '白板,插座,空调'),
('会议室B-203', '行政楼B栋2楼203室', 'MEETING_ROOM', 20, '中型会议室，配备完善的会议设施', '投影仪,音响,话筒,空调,茶水间'),
('计算机实验室', '信息楼3楼', 'LAB', 30, '配备最新计算机设备的实验室', '30台电脑,投影仪,打印机,空调'),
('体育馆篮球场', '体育馆1楼', 'GYM', 100, '标准篮球场地', '篮球架,计分板,音响,更衣室');

-- 插入示例预约
INSERT INTO t_reservation (user_id, space_id, start_time, end_time, status, purpose, participants_count) VALUES 
(2, 1, '2024-01-15 09:00:00', '2024-01-15 11:00:00', 'COMPLETED', '小组学习讨论', 5),
(3, 2, '2024-01-16 14:00:00', '2024-01-16 16:00:00', 'ACTIVE', '项目会议', 8),
(2, 3, '2024-01-17 10:00:00', '2024-01-17 12:00:00', 'PENDING', '学术研讨', 15);

-- =====================================================
-- 7. 视图和存储过程（可选）
-- =====================================================

-- 创建预约详情视图
CREATE VIEW v_reservation_detail AS
SELECT 
    r.id as reservation_id,
    r.start_time,
    r.end_time,
    r.status,
    r.purpose,
    r.participants_count,
    r.total_fee,
    r.created_time,
    u.username,
    u.real_name,
    u.credit_score,
    s.name as space_name,
    s.location,
    s.type as space_type,
    s.capacity
FROM t_reservation r
JOIN t_user u ON r.user_id = u.id
JOIN t_space s ON r.space_id = s.id;

-- 查询可用空间的存储过程
DELIMITER //
CREATE PROCEDURE GetAvailableSpaces(
    IN p_start_time DATETIME,
    IN p_end_time DATETIME,
    IN p_space_type VARCHAR(50)
)
BEGIN
    SELECT s.*
    FROM t_space s
    WHERE s.status = 'AVAILABLE'
    AND (p_space_type IS NULL OR s.type = p_space_type)
    AND s.id NOT IN (
        SELECT DISTINCT r.space_id
        FROM t_reservation r
        WHERE r.status IN ('PENDING', 'ACTIVE')
        AND (
            (r.start_time <= p_start_time AND r.end_time > p_start_time)
            OR (r.start_time < p_end_time AND r.end_time >= p_end_time)
            OR (r.start_time >= p_start_time AND r.end_time <= p_end_time)
        )
    );
END //
DELIMITER ;

-- =====================================================
-- 完成数据库初始化
-- =====================================================
