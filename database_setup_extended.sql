-- =====================================================
-- 校园空间动态预约系统 - 扩展版数据库创建脚本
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
    role ENUM('ADMIN', 'USER', 'TEACHER', 'STUDENT') NOT NULL DEFAULT 'USER' COMMENT '用户角色',
    credit_score INT NOT NULL DEFAULT 100 COMMENT '信誉分，默认100分',
    real_name VARCHAR(50) COMMENT '真实姓名',
    email VARCHAR(100) COMMENT '邮箱',
    phone VARCHAR(20) COMMENT '联系电话',
    student_id VARCHAR(30) COMMENT '学号/工号',
    department_id BIGINT COMMENT '所属部门ID',
    avatar_url VARCHAR(500) COMMENT '头像URL',
    last_login_time DATETIME COMMENT '最后登录时间',
    login_count INT DEFAULT 0 COMMENT '登录次数',
    is_email_verified TINYINT DEFAULT 0 COMMENT '邮箱是否验证',
    is_phone_verified TINYINT DEFAULT 0 COMMENT '手机是否验证',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态：1-正常，0-禁用',
    
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_department (department_id),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- =====================================================
-- 2. 部门表 (t_department)
-- =====================================================
CREATE TABLE t_department (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '部门ID主键',
    name VARCHAR(100) NOT NULL COMMENT '部门名称',
    code VARCHAR(50) UNIQUE COMMENT '部门编码',
    parent_id BIGINT COMMENT '父部门ID',
    level INT DEFAULT 1 COMMENT '部门层级',
    description TEXT COMMENT '部门描述',
    manager_id BIGINT COMMENT '部门负责人ID',
    contact_phone VARCHAR(20) COMMENT '联系电话',
    contact_email VARCHAR(100) COMMENT '联系邮箱',
    sort_order INT DEFAULT 0 COMMENT '排序',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态：1-正常，0-禁用',
    
    INDEX idx_parent_id (parent_id),
    INDEX idx_code (code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='部门表';

-- =====================================================
-- 3. 建筑物表 (t_building)
-- =====================================================
CREATE TABLE t_building (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '建筑物ID主键',
    name VARCHAR(100) NOT NULL COMMENT '建筑物名称',
    code VARCHAR(50) UNIQUE COMMENT '建筑物编码',
    address VARCHAR(200) COMMENT '详细地址',
    floors INT DEFAULT 1 COMMENT '楼层数',
    description TEXT COMMENT '建筑物描述',
    manager_id BIGINT COMMENT '管理员ID',
    contact_phone VARCHAR(20) COMMENT '联系电话',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态：1-正常，0-维护'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='建筑物表';

-- =====================================================
-- 4. 空间表 (t_space)
-- =====================================================
CREATE TABLE t_space (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '空间ID主键',
    name VARCHAR(100) NOT NULL COMMENT '空间名称',
    code VARCHAR(50) UNIQUE COMMENT '空间编码',
    building_id BIGINT NOT NULL COMMENT '所属建筑物ID',
    floor INT COMMENT '楼层',
    room_number VARCHAR(20) COMMENT '房间号',
    location VARCHAR(200) NOT NULL COMMENT '空间位置',
    type ENUM('CLASSROOM', 'MEETING_ROOM', 'LIBRARY_STUDY_ROOM', 'LAB', 'AUDITORIUM', 'GYM', 'OFFICE', 'OTHER') NOT NULL COMMENT '空间类型',
    capacity INT NOT NULL DEFAULT 1 COMMENT '容纳人数',
    area DECIMAL(8,2) COMMENT '面积（平方米）',
    equipment TEXT COMMENT '设备设施描述',
    description TEXT COMMENT '空间描述',
    status ENUM('AVAILABLE', 'UNAVAILABLE', 'MAINTENANCE') NOT NULL DEFAULT 'AVAILABLE' COMMENT '空间状态',
    price_per_hour DECIMAL(10,2) DEFAULT 0.00 COMMENT '每小时费用',
    advance_booking_days INT DEFAULT 7 COMMENT '可提前预约天数',
    min_booking_duration INT DEFAULT 30 COMMENT '最短预约时长（分钟）',
    max_booking_duration INT DEFAULT 480 COMMENT '最长预约时长（分钟）',
    open_time TIME DEFAULT '08:00:00' COMMENT '开放开始时间',
    close_time TIME DEFAULT '22:00:00' COMMENT '开放结束时间',
    need_approval TINYINT DEFAULT 0 COMMENT '是否需要审批',
    manager_id BIGINT COMMENT '空间管理员ID',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    
    FOREIGN KEY (building_id) REFERENCES t_building(id) ON DELETE CASCADE,
    INDEX idx_building_id (building_id),
    INDEX idx_type (type),
    INDEX idx_status (status),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间表';

-- =====================================================
-- 5. 预约表 (t_reservation)
-- =====================================================
CREATE TABLE t_reservation (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '预约ID主键',
    reservation_no VARCHAR(50) UNIQUE NOT NULL COMMENT '预约编号',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    start_time DATETIME NOT NULL COMMENT '预约开始时间',
    end_time DATETIME NOT NULL COMMENT '预约结束时间',
    check_in_time DATETIME COMMENT '实际签到时间',
    check_out_time DATETIME COMMENT '实际签退时间',
    status ENUM('PENDING', 'APPROVED', 'REJECTED', 'ACTIVE', 'COMPLETED', 'CANCELLED', 'OVERDUE', 'NO_SHOW') NOT NULL DEFAULT 'PENDING' COMMENT '预约状态',
    purpose VARCHAR(500) COMMENT '预约用途说明',
    participants_count INT DEFAULT 1 COMMENT '参与人数',
    contact_phone VARCHAR(20) COMMENT '联系电话',
    special_requirements TEXT COMMENT '特殊需求',
    total_fee DECIMAL(10,2) DEFAULT 0.00 COMMENT '总费用',
    actual_fee DECIMAL(10,2) DEFAULT 0.00 COMMENT '实际费用',
    payment_status ENUM('UNPAID', 'PAID', 'REFUNDED') DEFAULT 'UNPAID' COMMENT '支付状态',
    remark TEXT COMMENT '备注信息',
    cancel_reason VARCHAR(500) COMMENT '取消原因',
    rating INT COMMENT '评分（1-5分）',
    feedback TEXT COMMENT '反馈意见',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_space_id (space_id),
    INDEX idx_start_time (start_time),
    INDEX idx_status (status),
    INDEX idx_reservation_no (reservation_no),
    INDEX idx_user_time (user_id, start_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约表';

-- =====================================================
-- 6. 空间图片表 (t_space_image)
-- =====================================================
CREATE TABLE t_space_image (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '图片ID主键',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    image_url VARCHAR(500) NOT NULL COMMENT '图片URL',
    image_name VARCHAR(200) COMMENT '图片名称',
    image_type ENUM('MAIN', 'DETAIL', 'EQUIPMENT') DEFAULT 'DETAIL' COMMENT '图片类型',
    file_size BIGINT COMMENT '文件大小（字节）',
    sort_order INT DEFAULT 0 COMMENT '排序顺序',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE,
    INDEX idx_space_id (space_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间图片表';

-- =====================================================
-- 7. 预约审核表 (t_reservation_audit)
-- =====================================================
CREATE TABLE t_reservation_audit (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '审核ID主键',
    reservation_id BIGINT NOT NULL COMMENT '预约ID',
    auditor_id BIGINT COMMENT '审核人ID',
    audit_status ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL COMMENT '审核状态',
    audit_reason VARCHAR(500) COMMENT '审核理由',
    audit_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
    
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE CASCADE,
    FOREIGN KEY (auditor_id) REFERENCES t_user(id) ON DELETE SET NULL,
    INDEX idx_reservation_id (reservation_id),
    INDEX idx_auditor_id (auditor_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约审核表';

-- =====================================================
-- 8. 设备表 (t_equipment)
-- =====================================================
CREATE TABLE t_equipment (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '设备ID主键',
    name VARCHAR(100) NOT NULL COMMENT '设备名称',
    code VARCHAR(50) UNIQUE COMMENT '设备编码',
    category ENUM('PROJECTOR', 'COMPUTER', 'AUDIO', 'VIDEO', 'NETWORK', 'FURNITURE', 'OTHER') COMMENT '设备类别',
    brand VARCHAR(50) COMMENT '品牌',
    model VARCHAR(100) COMMENT '型号',
    purchase_date DATE COMMENT '购买日期',
    warranty_date DATE COMMENT '保修截止日期',
    status ENUM('NORMAL', 'MAINTENANCE', 'DAMAGED', 'SCRAPPED') DEFAULT 'NORMAL' COMMENT '设备状态',
    description TEXT COMMENT '设备描述',
    manager_id BIGINT COMMENT '设备管理员ID',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    
    INDEX idx_code (code),
    INDEX idx_category (category),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备表';

-- =====================================================
-- 9. 空间设备关联表 (t_space_equipment)
-- =====================================================
CREATE TABLE t_space_equipment (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '关联ID主键',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    equipment_id BIGINT NOT NULL COMMENT '设备ID',
    quantity INT DEFAULT 1 COMMENT '数量',
    installation_date DATE COMMENT '安装日期',
    remark VARCHAR(200) COMMENT '备注',
    
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE,
    FOREIGN KEY (equipment_id) REFERENCES t_equipment(id) ON DELETE CASCADE,
    UNIQUE KEY uk_space_equipment (space_id, equipment_id),
    INDEX idx_space_id (space_id),
    INDEX idx_equipment_id (equipment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间设备关联表';

-- =====================================================
-- 10. 通知公告表 (t_notification)
-- =====================================================
CREATE TABLE t_notification (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '通知ID主键',
    title VARCHAR(200) NOT NULL COMMENT '通知标题',
    content TEXT NOT NULL COMMENT '通知内容',
    type ENUM('SYSTEM', 'RESERVATION', 'MAINTENANCE', 'ANNOUNCEMENT') DEFAULT 'SYSTEM' COMMENT '通知类型',
    target_type ENUM('ALL', 'USER', 'DEPARTMENT', 'ROLE') DEFAULT 'ALL' COMMENT '目标类型',
    target_id BIGINT COMMENT '目标ID',
    priority ENUM('LOW', 'NORMAL', 'HIGH', 'URGENT') DEFAULT 'NORMAL' COMMENT '优先级',
    sender_id BIGINT COMMENT '发送者ID',
    publish_time DATETIME COMMENT '发布时间',
    expire_time DATETIME COMMENT '过期时间',
    is_read TINYINT DEFAULT 0 COMMENT '是否已读',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (sender_id) REFERENCES t_user(id) ON DELETE SET NULL,
    INDEX idx_type (type),
    INDEX idx_target (target_type, target_id),
    INDEX idx_publish_time (publish_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通知公告表';

-- =====================================================
-- 11. 用户通知关联表 (t_user_notification)
-- =====================================================
CREATE TABLE t_user_notification (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '关联ID主键',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    notification_id BIGINT NOT NULL COMMENT '通知ID',
    is_read TINYINT DEFAULT 0 COMMENT '是否已读',
    read_time DATETIME COMMENT '阅读时间',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    FOREIGN KEY (notification_id) REFERENCES t_notification(id) ON DELETE CASCADE,
    UNIQUE KEY uk_user_notification (user_id, notification_id),
    INDEX idx_user_id (user_id),
    INDEX idx_notification_id (notification_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户通知关联表';

-- =====================================================
-- 12. 操作日志表 (t_operation_log)
-- =====================================================
CREATE TABLE t_operation_log (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '日志ID主键',
    user_id BIGINT COMMENT '操作用户ID',
    operation_type ENUM('LOGIN', 'LOGOUT', 'CREATE', 'UPDATE', 'DELETE', 'APPROVE', 'REJECT', 'CHECKIN', 'CHECKOUT') COMMENT '操作类型',
    target_type VARCHAR(50) COMMENT '操作对象类型',
    target_id BIGINT COMMENT '操作对象ID',
    operation_desc VARCHAR(500) COMMENT '操作描述',
    ip_address VARCHAR(50) COMMENT 'IP地址',
    user_agent TEXT COMMENT '用户代理',
    request_params TEXT COMMENT '请求参数',
    response_result TEXT COMMENT '响应结果',
    operation_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
    
    INDEX idx_user_id (user_id),
    INDEX idx_operation_type (operation_type),
    INDEX idx_operation_time (operation_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

-- =====================================================
-- 13. 系统配置表 (t_system_config)
-- =====================================================
CREATE TABLE t_system_config (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '配置ID主键',
    config_key VARCHAR(100) UNIQUE NOT NULL COMMENT '配置键',
    config_value TEXT COMMENT '配置值',
    config_desc VARCHAR(200) COMMENT '配置描述',
    config_type ENUM('STRING', 'NUMBER', 'BOOLEAN', 'JSON') DEFAULT 'STRING' COMMENT '配置类型',
    is_system TINYINT DEFAULT 0 COMMENT '是否系统配置',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    
    INDEX idx_config_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统配置表';

-- =====================================================
-- 14. 用户收藏表 (t_user_favorite)
-- =====================================================
CREATE TABLE t_user_favorite (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '收藏ID主键',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE,
    UNIQUE KEY uk_user_space (user_id, space_id),
    INDEX idx_user_id (user_id),
    INDEX idx_space_id (space_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户收藏表';

-- =====================================================
-- 15. 预约参与者表 (t_reservation_participant)
-- =====================================================
CREATE TABLE t_reservation_participant (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '参与者ID主键',
    reservation_id BIGINT NOT NULL COMMENT '预约ID',
    participant_name VARCHAR(50) NOT NULL COMMENT '参与者姓名',
    participant_phone VARCHAR(20) COMMENT '参与者电话',
    participant_email VARCHAR(100) COMMENT '参与者邮箱',
    participant_type ENUM('ORGANIZER', 'PARTICIPANT', 'GUEST') DEFAULT 'PARTICIPANT' COMMENT '参与者类型',
    check_in_time DATETIME COMMENT '签到时间',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE CASCADE,
    INDEX idx_reservation_id (reservation_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约参与者表';

-- =====================================================
-- 添加外键约束
-- =====================================================
ALTER TABLE t_user ADD FOREIGN KEY (department_id) REFERENCES t_department(id) ON DELETE SET NULL;
ALTER TABLE t_department ADD FOREIGN KEY (parent_id) REFERENCES t_department(id) ON DELETE SET NULL;
ALTER TABLE t_department ADD FOREIGN KEY (manager_id) REFERENCES t_user(id) ON DELETE SET NULL;
ALTER TABLE t_building ADD FOREIGN KEY (manager_id) REFERENCES t_user(id) ON DELETE SET NULL;
ALTER TABLE t_space ADD FOREIGN KEY (manager_id) REFERENCES t_user(id) ON DELETE SET NULL;
ALTER TABLE t_equipment ADD FOREIGN KEY (manager_id) REFERENCES t_user(id) ON DELETE SET NULL;

-- =====================================================
-- 创建视图
-- =====================================================

-- 预约详情视图
CREATE VIEW v_reservation_detail AS
SELECT 
    r.id as reservation_id,
    r.reservation_no,
    r.start_time,
    r.end_time,
    r.status,
    r.purpose,
    r.participants_count,
    r.total_fee,
    r.payment_status,
    r.rating,
    r.created_time,
    u.username,
    u.real_name,
    u.credit_score,
    u.phone as user_phone,
    s.name as space_name,
    s.location,
    s.type as space_type,
    s.capacity,
    b.name as building_name,
    d.name as department_name
FROM t_reservation r
JOIN t_user u ON r.user_id = u.id
JOIN t_space s ON r.space_id = s.id
JOIN t_building b ON s.building_id = b.id
LEFT JOIN t_department d ON u.department_id = d.id;

-- 空间使用统计视图
CREATE VIEW v_space_usage_stats AS
SELECT 
    s.id as space_id,
    s.name as space_name,
    s.type as space_type,
    b.name as building_name,
    COUNT(r.id) as total_reservations,
    COUNT(CASE WHEN r.status = 'COMPLETED' THEN 1 END) as completed_reservations,
    COUNT(CASE WHEN r.status = 'CANCELLED' THEN 1 END) as cancelled_reservations,
    ROUND(AVG(r.rating), 2) as avg_rating,
    SUM(r.total_fee) as total_revenue
FROM t_space s
LEFT JOIN t_reservation r ON s.id = r.space_id
LEFT JOIN t_building b ON s.building_id = b.id
GROUP BY s.id, s.name, s.type, b.name;

-- =====================================================
-- 插入初始化数据
-- =====================================================

-- 插入部门数据
INSERT INTO t_department (name, code, parent_id, level, description) VALUES 
('校长办公室', 'PRESIDENT', NULL, 1, '学校最高管理部门'),
('教务处', 'ACADEMIC', NULL, 1, '负责教学管理'),
('学生处', 'STUDENT', NULL, 1, '负责学生管理'),
('后勤处', 'LOGISTICS', NULL, 1, '负责后勤保障'),
('信息技术中心', 'IT', NULL, 1, '负责信息化建设'),
('计算机科学系', 'CS', 2, 2, '计算机科学与技术专业'),
('数学系', 'MATH', 2, 2, '数学与应用数学专业'),
('物理系', 'PHYSICS', 2, 2, '物理学专业');

-- 插入建筑物数据
INSERT INTO t_building (name, code, address, floors, description) VALUES 
('教学楼A栋', 'BUILDING_A', '校园中心区域', 5, '主要教学楼，包含普通教室和多媒体教室'),
('教学楼B栋', 'BUILDING_B', '校园东区', 4, '专业教室和实验室'),
('图书馆', 'LIBRARY', '校园北区', 6, '学校图书馆，包含研讨室和自习室'),
('行政楼', 'ADMIN', '校园西区', 3, '行政办公楼'),
('体育馆', 'GYM', '校园南区', 2, '体育运动场馆'),
('学生活动中心', 'STUDENT_CENTER', '校园中心区域', 3, '学生活动和社团场所');

-- 插入用户数据
INSERT INTO t_user (username, password, role, real_name, email, phone, student_id, department_id) VALUES 
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8ioctKi7Z4culPp.HsXx5HsBFm7Pu', 'ADMIN', '系统管理员', 'admin@campus.edu', '13800000001', 'A001', 5),
('teacher001', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8ioctKi7Z4culPp.HsXx5HsBFm7Pu', 'TEACHER', '张教授', 'zhang@campus.edu', '13800000002', 'T001', 6),
('teacher002', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8ioctKi7Z4culPp.HsXx5HsBFm7Pu', 'TEACHER', '李教授', 'li@campus.edu', '13800000003', 'T002', 7),
('student001', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8ioctKi7Z4culPp.HsXx5HsBFm7Pu', 'STUDENT', '王小明', 'wang@student.edu', '13800000004', 'S001', 6),
('student002', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8ioctKi7Z4culPp.HsXx5HsBFm7Pu', 'STUDENT', '刘小红', 'liu@student.edu', '13800000005', 'S002', 7),
('student003', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8ioctKi7Z4culPp.HsXx5HsBFm7Pu', 'STUDENT', '陈小华', 'chen@student.edu', '13800000006', 'S003', 8);

-- 插入空间数据
INSERT INTO t_space (name, code, building_id, floor, room_number, location, type, capacity, area, equipment, description, need_approval) VALUES 
('教学楼A-101', 'A101', 1, 1, '101', '教学楼A栋1楼101室', 'CLASSROOM', 40, 80.5, '投影仪,音响,白板,空调', '多媒体教室，适合小班教学和研讨', 0),
('教学楼A-201', 'A201', 1, 2, '201', '教学楼A栋2楼201室', 'CLASSROOM', 60, 120.0, '投影仪,音响,白板,空调,话筒', '大型教室，适合大班授课', 0),
('教学楼A-301', 'A301', 1, 3, '301', '教学楼A栋3楼301室', 'LAB', 30, 90.0, '30台电脑,投影仪,打印机,空调', '计算机实验室', 1),
('图书馆研讨室1', 'LIB_R1', 3, 3, 'R301', '图书馆3楼研讨区1室', 'LIBRARY_STUDY_ROOM', 8, 25.0, '白板,插座,空调', '安静的小组学习空间', 0),
('图书馆研讨室2', 'LIB_R2', 3, 3, 'R302', '图书馆3楼研讨区2室', 'LIBRARY_STUDY_ROOM', 12, 35.0, '白板,插座,空调,投影仪', '中型研讨室', 0),
('图书馆多功能厅', 'LIB_HALL', 3, 4, 'H401', '图书馆4楼多功能厅', 'AUDITORIUM', 200, 300.0, '投影仪,音响,话筒,灯光设备', '大型活动场所', 1),
('会议室B-203', 'B203', 4, 2, '203', '行政楼B栋2楼203室', 'MEETING_ROOM', 20, 50.0, '投影仪,音响,话筒,空调,茶水间', '中型会议室，配备完善的会议设施', 1),
('体育馆篮球场1', 'GYM_B1', 5, 1, 'B101', '体育馆1楼篮球场1', 'GYM', 100, 400.0, '篮球架,计分板,音响,更衣室', '标准篮球场地', 0),
('体育馆篮球场2', 'GYM_B2', 5, 1, 'B102', '体育馆1楼篮球场2', 'GYM', 100, 400.0, '篮球架,计分板,音响,更衣室', '标准篮球场地', 0),
('学生活动中心舞蹈室', 'SC_DANCE', 6, 2, 'D201', '学生活动中心2楼舞蹈室', 'OTHER', 30, 80.0, '镜子,音响,空调,更衣室', '舞蹈练习室', 0);

-- 插入设备数据
INSERT INTO t_equipment (name, code, category, brand, model, status, description) VALUES 
('索尼投影仪', 'PROJ_001', 'PROJECTOR', '索尼', 'VPL-EX435', 'NORMAL', '高清投影仪'),
('爱普生投影仪', 'PROJ_002', 'PROJECTOR', '爱普生', 'CB-X05', 'NORMAL', '商用投影仪'),
('联想台式机', 'PC_001', 'COMPUTER', '联想', 'ThinkCentre M720q', 'NORMAL', '教学用台式机'),
('惠普打印机', 'PRINT_001', 'OTHER', '惠普', 'LaserJet Pro M404dn', 'NORMAL', '激光打印机'),
('JBL音响', 'AUDIO_001', 'AUDIO', 'JBL', 'EON612', 'NORMAL', '专业音响设备');

-- 插入空间设备关联数据
INSERT INTO t_space_equipment (space_id, equipment_id, quantity) VALUES 
(1, 1, 1), (1, 5, 1),
(2, 2, 1), (2, 5, 2),
(3, 1, 1), (3, 3, 30), (3, 4, 1),
(4, 1, 1),
(5, 2, 1),
(6, 2, 2), (6, 5, 4),
(7, 1, 1), (7, 5, 1);

-- 插入系统配置数据
INSERT INTO t_system_config (config_key, config_value, config_desc, config_type) VALUES 
('system.name', '校园空间动态预约系统', '系统名称', 'STRING'),
('system.version', '2.0.0', '系统版本', 'STRING'),
('reservation.advance_days', '7', '最大提前预约天数', 'NUMBER'),
('reservation.max_duration', '480', '最大预约时长（分钟）', 'NUMBER'),
('credit.initial_score', '100', '用户初始信誉分', 'NUMBER'),
('credit.penalty_no_show', '10', '爽约扣分', 'NUMBER'),
('email.smtp_host', 'smtp.campus.edu', '邮件服务器地址', 'STRING'),
('sms.enabled', 'false', '是否启用短信通知', 'BOOLEAN');

-- 插入示例预约数据
INSERT INTO t_reservation (reservation_no, user_id, space_id, start_time, end_time, status, purpose, participants_count, contact_phone) VALUES 
('R202501150001', 4, 1, '2025-01-15 09:00:00', '2025-01-15 11:00:00', 'COMPLETED', '小组学习讨论', 5, '13800000004'),
('R202501160001', 5, 4, '2025-01-16 14:00:00', '2025-01-16 16:00:00', 'ACTIVE', '项目会议', 8, '13800000005'),
('R202501170001', 4, 7, '2025-01-17 10:00:00', '2025-01-17 12:00:00', 'PENDING', '学术研讨', 15, '13800000004'),
('R202501180001', 6, 8, '2025-01-18 16:00:00', '2025-01-18 18:00:00', 'APPROVED', '篮球训练', 20, '13800000006'),
('R202501190001', 2, 6, '2025-01-19 19:00:00', '2025-01-19 21:00:00', 'PENDING', '学术报告会', 150, '13800000002');

-- 插入通知数据
INSERT INTO t_notification (title, content, type, priority, sender_id, publish_time) VALUES 
('系统维护通知', '系统将于本周末进行维护升级，预计停机2小时，请提前做好相关准备。', 'SYSTEM', 'HIGH', 1, NOW()),
('新功能上线', '预约系统新增了移动端支持和微信通知功能，欢迎体验使用。', 'ANNOUNCEMENT', 'NORMAL', 1, NOW()),
('空间使用规范', '请各位用户严格遵守空间使用规范，爱护公共设施，共同维护良好的使用环境。', 'ANNOUNCEMENT', 'NORMAL', 1, NOW());

-- =====================================================
-- 完成数据库初始化
-- =====================================================
SELECT '数据库初始化完成！' AS message;
SELECT COUNT(*) AS table_count FROM information_schema.tables WHERE table_schema = 'campus_reservation';
