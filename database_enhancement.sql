-- =====================================================
-- 🎓 校园空间动态预约系统 - 毕业设计级数据库扩展
-- =====================================================
-- 版本: 2.0 Enhanced for Graduation Project
-- 新增表: 8个核心业务表 + 3个系统管理表 = 总共14个表
-- =====================================================

USE campus_reservation;

-- =====================================================
-- 4. 院系表 (t_department)
-- =====================================================
CREATE TABLE t_department (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '院系ID',
    name VARCHAR(100) NOT NULL UNIQUE COMMENT '院系名称',
    code VARCHAR(20) NOT NULL UNIQUE COMMENT '院系代码',
    description TEXT COMMENT '院系描述',
    contact_person VARCHAR(50) COMMENT '联系人',
    contact_phone VARCHAR(20) COMMENT '联系电话',
    contact_email VARCHAR(100) COMMENT '联系邮箱',
    building_location VARCHAR(200) COMMENT '主要办公楼位置',
    status TINYINT DEFAULT 1 COMMENT '状态：1-正常，0-禁用',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='院系表';

-- =====================================================
-- 5. 空间分类表 (t_space_category)
-- =====================================================
CREATE TABLE t_space_category (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '分类ID',
    name VARCHAR(50) NOT NULL UNIQUE COMMENT '分类名称',
    description TEXT COMMENT '分类描述',
    icon VARCHAR(100) COMMENT '分类图标',
    color VARCHAR(20) DEFAULT '#409EFF' COMMENT '分类颜色',
    sort_order INT DEFAULT 0 COMMENT '排序顺序',
    status TINYINT DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间分类表';

-- =====================================================
-- 6. 空间图片表 (t_space_image)
-- =====================================================
CREATE TABLE t_space_image (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '图片ID',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    image_url VARCHAR(500) NOT NULL COMMENT '图片URL',
    image_name VARCHAR(200) COMMENT '图片名称',
    image_type ENUM('MAIN', 'DETAIL', 'PANORAMA') DEFAULT 'DETAIL' COMMENT '图片类型',
    file_size BIGINT COMMENT '文件大小(字节)',
    width INT COMMENT '图片宽度',
    height INT COMMENT '图片高度',
    sort_order INT DEFAULT 0 COMMENT '排序顺序',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE,
    INDEX idx_space_id (space_id),
    INDEX idx_image_type (image_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间图片表';

-- =====================================================
-- 7. 预约审核表 (t_reservation_audit)
-- =====================================================
CREATE TABLE t_reservation_audit (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '审核ID',
    reservation_id BIGINT NOT NULL COMMENT '预约ID',
    auditor_id BIGINT COMMENT '审核人ID',
    audit_status ENUM('APPROVED', 'REJECTED', 'PENDING') NOT NULL COMMENT '审核状态',
    audit_reason VARCHAR(500) COMMENT '审核理由',
    audit_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '审核时间',
    remark TEXT COMMENT '审核备注',
    
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE CASCADE,
    FOREIGN KEY (auditor_id) REFERENCES t_user(id) ON DELETE SET NULL,
    INDEX idx_reservation_id (reservation_id),
    INDEX idx_auditor_id (auditor_id),
    INDEX idx_audit_status (audit_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约审核表';

-- =====================================================
-- 8. 用户信誉记录表 (t_credit_record)
-- =====================================================
CREATE TABLE t_credit_record (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '记录ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    reservation_id BIGINT COMMENT '关联预约ID',
    change_type ENUM('REWARD', 'PENALTY', 'ADJUSTMENT') NOT NULL COMMENT '变更类型',
    change_reason VARCHAR(200) NOT NULL COMMENT '变更原因',
    score_change INT NOT NULL COMMENT '分数变化',
    score_before INT NOT NULL COMMENT '变更前分数',
    score_after INT NOT NULL COMMENT '变更后分数',
    operator_id BIGINT COMMENT '操作人ID（管理员调整时）',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE SET NULL,
    FOREIGN KEY (operator_id) REFERENCES t_user(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_reservation_id (reservation_id),
    INDEX idx_change_type (change_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户信誉记录表';

-- =====================================================
-- 9. 通知消息表 (t_notification)
-- =====================================================
CREATE TABLE t_notification (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '通知ID',
    user_id BIGINT NOT NULL COMMENT '接收用户ID',
    title VARCHAR(200) NOT NULL COMMENT '通知标题',
    content TEXT NOT NULL COMMENT '通知内容',
    type ENUM('SYSTEM', 'RESERVATION', 'AUDIT', 'CREDIT', 'REMINDER') NOT NULL COMMENT '通知类型',
    related_id BIGINT COMMENT '关联业务ID',
    is_read TINYINT DEFAULT 0 COMMENT '是否已读：1-已读，0-未读',
    read_time TIMESTAMP NULL COMMENT '阅读时间',
    priority ENUM('LOW', 'NORMAL', 'HIGH', 'URGENT') DEFAULT 'NORMAL' COMMENT '优先级',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_type (type),
    INDEX idx_is_read (is_read),
    INDEX idx_priority (priority)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通知消息表';

-- =====================================================
-- 10. 空间评价表 (t_space_review)
-- =====================================================
CREATE TABLE t_space_review (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '评价ID',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    user_id BIGINT NOT NULL COMMENT '评价用户ID',
    reservation_id BIGINT NOT NULL COMMENT '关联预约ID',
    rating TINYINT NOT NULL COMMENT '评分：1-5分',
    content TEXT COMMENT '评价内容',
    images JSON COMMENT '评价图片URLs',
    is_anonymous TINYINT DEFAULT 0 COMMENT '是否匿名：1-匿名，0-实名',
    reply_content TEXT COMMENT '管理员回复',
    reply_time TIMESTAMP NULL COMMENT '回复时间',
    status ENUM('PUBLISHED', 'HIDDEN', 'PENDING') DEFAULT 'PUBLISHED' COMMENT '状态',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE CASCADE,
    INDEX idx_space_id (space_id),
    INDEX idx_user_id (user_id),
    INDEX idx_rating (rating),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间评价表';

-- =====================================================
-- 11. 设备管理表 (t_equipment)
-- =====================================================
CREATE TABLE t_equipment (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '设备ID',
    name VARCHAR(100) NOT NULL COMMENT '设备名称',
    model VARCHAR(100) COMMENT '设备型号',
    brand VARCHAR(50) COMMENT '品牌',
    category ENUM('MULTIMEDIA', 'COMPUTER', 'FURNITURE', 'SAFETY', 'OTHER') NOT NULL COMMENT '设备类别',
    description TEXT COMMENT '设备描述',
    purchase_date DATE COMMENT '购买日期',
    warranty_date DATE COMMENT '保修到期日期',
    status ENUM('NORMAL', 'MAINTENANCE', 'DAMAGED', 'RETIRED') DEFAULT 'NORMAL' COMMENT '设备状态',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='设备管理表';

-- =====================================================
-- 12. 空间设备关联表 (t_space_equipment)
-- =====================================================
CREATE TABLE t_space_equipment (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '关联ID',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    equipment_id BIGINT NOT NULL COMMENT '设备ID',
    quantity INT DEFAULT 1 COMMENT '设备数量',
    status ENUM('AVAILABLE', 'UNAVAILABLE', 'MAINTENANCE') DEFAULT 'AVAILABLE' COMMENT '设备在该空间的状态',
    location_desc VARCHAR(200) COMMENT '设备在空间中的位置描述',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE,
    FOREIGN KEY (equipment_id) REFERENCES t_equipment(id) ON DELETE CASCADE,
    UNIQUE KEY uk_space_equipment (space_id, equipment_id),
    INDEX idx_space_id (space_id),
    INDEX idx_equipment_id (equipment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间设备关联表';

-- =====================================================
-- 13. 违约记录表 (t_violation_record)
-- =====================================================
CREATE TABLE t_violation_record (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '违约记录ID',
    user_id BIGINT NOT NULL COMMENT '违约用户ID',
    reservation_id BIGINT NOT NULL COMMENT '关联预约ID',
    violation_type ENUM('NO_SHOW', 'LATE_CHECKIN', 'EARLY_CHECKOUT', 'OVERTIME', 'DAMAGE') NOT NULL COMMENT '违约类型',
    violation_desc VARCHAR(500) NOT NULL COMMENT '违约描述',
    penalty_score INT DEFAULT 0 COMMENT '扣除信誉分',
    fine_amount DECIMAL(10,2) DEFAULT 0.00 COMMENT '罚款金额',
    evidence_images JSON COMMENT '证据图片URLs',
    handler_id BIGINT COMMENT '处理人ID',
    handle_time TIMESTAMP NULL COMMENT '处理时间',
    handle_result VARCHAR(500) COMMENT '处理结果',
    status ENUM('PENDING', 'PROCESSED', 'APPEALED', 'CANCELLED') DEFAULT 'PENDING' COMMENT '处理状态',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE CASCADE,
    FOREIGN KEY (handler_id) REFERENCES t_user(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_reservation_id (reservation_id),
    INDEX idx_violation_type (violation_type),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='违约记录表';

-- =====================================================
-- 14. 系统配置表 (t_system_config)
-- =====================================================
CREATE TABLE t_system_config (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '配置ID',
    config_key VARCHAR(100) NOT NULL UNIQUE COMMENT '配置键',
    config_value TEXT NOT NULL COMMENT '配置值',
    config_desc VARCHAR(200) COMMENT '配置描述',
    config_type ENUM('STRING', 'NUMBER', 'BOOLEAN', 'JSON') DEFAULT 'STRING' COMMENT '配置类型',
    is_system TINYINT DEFAULT 0 COMMENT '是否系统配置：1-是，0-否',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统配置表';

-- =====================================================
-- 15. 操作日志表 (t_operation_log)
-- =====================================================
CREATE TABLE t_operation_log (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '日志ID',
    user_id BIGINT COMMENT '操作用户ID',
    operation_type ENUM('LOGIN', 'LOGOUT', 'CREATE', 'UPDATE', 'DELETE', 'APPROVE', 'REJECT') NOT NULL COMMENT '操作类型',
    module VARCHAR(50) NOT NULL COMMENT '操作模块',
    operation_desc VARCHAR(500) NOT NULL COMMENT '操作描述',
    target_id BIGINT COMMENT '操作目标ID',
    ip_address VARCHAR(50) COMMENT 'IP地址',
    user_agent TEXT COMMENT '用户代理',
    request_params JSON COMMENT '请求参数',
    response_result JSON COMMENT '响应结果',
    execution_time INT COMMENT '执行时间(毫秒)',
    status ENUM('SUCCESS', 'FAILURE', 'ERROR') DEFAULT 'SUCCESS' COMMENT '执行状态',
    error_message TEXT COMMENT '错误信息',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_operation_type (operation_type),
    INDEX idx_module (module),
    INDEX idx_created_time (created_time),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

-- =====================================================
-- 16. 预约变更记录表 (t_reservation_change_log)
-- =====================================================
CREATE TABLE t_reservation_change_log (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '变更记录ID',
    reservation_id BIGINT NOT NULL COMMENT '预约ID',
    change_type ENUM('CREATE', 'UPDATE', 'CANCEL', 'APPROVE', 'REJECT', 'CHECKIN', 'CHECKOUT') NOT NULL COMMENT '变更类型',
    old_data JSON COMMENT '变更前数据',
    new_data JSON COMMENT '变更后数据',
    change_reason VARCHAR(500) COMMENT '变更原因',
    operator_id BIGINT COMMENT '操作人ID',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE CASCADE,
    FOREIGN KEY (operator_id) REFERENCES t_user(id) ON DELETE SET NULL,
    INDEX idx_reservation_id (reservation_id),
    INDEX idx_change_type (change_type),
    INDEX idx_operator_id (operator_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约变更记录表';

-- =====================================================
-- 17. 用户收藏表 (t_user_favorite)
-- =====================================================
CREATE TABLE t_user_favorite (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '收藏ID',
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
-- 18. 预约提醒表 (t_reservation_reminder)
-- =====================================================
CREATE TABLE t_reservation_reminder (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '提醒ID',
    reservation_id BIGINT NOT NULL COMMENT '预约ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    reminder_type ENUM('EMAIL', 'SMS', 'SYSTEM') NOT NULL COMMENT '提醒类型',
    reminder_time TIMESTAMP NOT NULL COMMENT '提醒时间',
    title VARCHAR(200) NOT NULL COMMENT '提醒标题',
    content TEXT NOT NULL COMMENT '提醒内容',
    status ENUM('PENDING', 'SENT', 'FAILED') DEFAULT 'PENDING' COMMENT '发送状态',
    sent_time TIMESTAMP NULL COMMENT '发送时间',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (reservation_id) REFERENCES t_reservation(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    INDEX idx_reservation_id (reservation_id),
    INDEX idx_user_id (user_id),
    INDEX idx_reminder_time (reminder_time),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='预约提醒表';

-- =====================================================
-- 19. 空间使用统计表 (t_space_usage_stats)
-- =====================================================
CREATE TABLE t_space_usage_stats (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '统计ID',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    stat_date DATE NOT NULL COMMENT '统计日期',
    total_reservations INT DEFAULT 0 COMMENT '总预约次数',
    successful_reservations INT DEFAULT 0 COMMENT '成功预约次数',
    cancelled_reservations INT DEFAULT 0 COMMENT '取消预约次数',
    no_show_count INT DEFAULT 0 COMMENT '爽约次数',
    total_hours DECIMAL(10,2) DEFAULT 0.00 COMMENT '总使用时长(小时)',
    peak_hour_start TIME COMMENT '高峰时段开始',
    peak_hour_end TIME COMMENT '高峰时段结束',
    utilization_rate DECIMAL(5,2) DEFAULT 0.00 COMMENT '使用率(%)',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    
    FOREIGN KEY (space_id) REFERENCES t_space(id) ON DELETE CASCADE,
    UNIQUE KEY uk_space_date (space_id, stat_date),
    INDEX idx_space_id (space_id),
    INDEX idx_stat_date (stat_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间使用统计表';

-- =====================================================
-- 20. 用户登录记录表 (t_user_login_log)
-- =====================================================
CREATE TABLE t_user_login_log (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '登录记录ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    login_type ENUM('WEB', 'MOBILE', 'API') DEFAULT 'WEB' COMMENT '登录类型',
    ip_address VARCHAR(50) COMMENT 'IP地址',
    location VARCHAR(100) COMMENT '登录地点',
    device_info VARCHAR(500) COMMENT '设备信息',
    user_agent TEXT COMMENT '用户代理',
    login_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '登录时间',
    logout_time TIMESTAMP NULL COMMENT '退出时间',
    session_duration INT COMMENT '会话时长(秒)',
    status ENUM('SUCCESS', 'FAILED', 'LOCKED') DEFAULT 'SUCCESS' COMMENT '登录状态',
    
    FOREIGN KEY (user_id) REFERENCES t_user(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_login_time (login_time),
    INDEX idx_ip_address (ip_address),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户登录记录表';

-- =====================================================
-- 21. 系统公告表 (t_system_announcement)
-- =====================================================
CREATE TABLE t_system_announcement (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '公告ID',
    title VARCHAR(200) NOT NULL COMMENT '公告标题',
    content TEXT NOT NULL COMMENT '公告内容',
    type ENUM('NOTICE', 'MAINTENANCE', 'URGENT', 'EVENT') NOT NULL COMMENT '公告类型',
    priority ENUM('LOW', 'NORMAL', 'HIGH') DEFAULT 'NORMAL' COMMENT '优先级',
    target_users ENUM('ALL', 'STUDENTS', 'TEACHERS', 'ADMINS') DEFAULT 'ALL' COMMENT '目标用户',
    publish_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
    expire_time TIMESTAMP NULL COMMENT '过期时间',
    is_top TINYINT DEFAULT 0 COMMENT '是否置顶：1-置顶，0-普通',
    view_count INT DEFAULT 0 COMMENT '查看次数',
    publisher_id BIGINT NOT NULL COMMENT '发布人ID',
    status ENUM('DRAFT', 'PUBLISHED', 'EXPIRED', 'DELETED') DEFAULT 'DRAFT' COMMENT '状态',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    
    FOREIGN KEY (publisher_id) REFERENCES t_user(id) ON DELETE CASCADE,
    INDEX idx_publisher_id (publisher_id),
    INDEX idx_type (type),
    INDEX idx_status (status),
    INDEX idx_publish_time (publish_time),
    INDEX idx_is_top (is_top)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统公告表';

-- =====================================================
-- 插入初始化数据
-- =====================================================

-- 插入院系数据
INSERT INTO t_department (name, code, description, contact_person, contact_phone) VALUES 
('计算机科学与技术学院', 'CS', '负责计算机相关专业教学和科研', '张教授', '13800001001'),
('电子信息工程学院', 'EE', '负责电子信息相关专业教学和科研', '李教授', '13800001002'),
('机械工程学院', 'ME', '负责机械工程相关专业教学和科研', '王教授', '13800001003'),
('经济管理学院', 'EM', '负责经济管理相关专业教学和科研', '赵教授', '13800001004'),
('外国语学院', 'FL', '负责外语相关专业教学和科研', '刘教授', '13800001005');

-- 插入空间分类数据
INSERT INTO t_space_category (name, description, icon, color, sort_order) VALUES 
('教学空间', '用于日常教学活动的空间', 'school', '#409EFF', 1),
('实验空间', '用于实验教学和科研的空间', 'experiment', '#67C23A', 2),
('会议空间', '用于会议和研讨的空间', 'meeting', '#E6A23C', 3),
('运动空间', '用于体育运动的空间', 'sport', '#F56C6C', 4),
('休闲空间', '用于休闲娱乐的空间', 'relax', '#909399', 5);

-- 插入设备数据
INSERT INTO t_equipment (name, model, brand, category, description) VALUES 
('多媒体投影仪', 'EP-982W', 'Epson', 'MULTIMEDIA', '高清投影设备，支持无线投屏'),
('电子白板', 'IWB-8088', 'Smart', 'MULTIMEDIA', '82寸交互式电子白板'),
('音响系统', 'SX-990', 'JBL', 'MULTIMEDIA', '专业音响设备，支持蓝牙连接'),
('台式电脑', 'OptiPlex-7090', 'Dell', 'COMPUTER', '高性能办公电脑'),
('会议桌', 'MT-2040', '震旦', 'FURNITURE', '20人会议桌，实木材质'),
('监控摄像头', 'DS-2CD3T86FWDV2', '海康威视', 'SAFETY', '高清网络摄像头'),
('空调设备', 'KFR-72LW', '格力', 'OTHER', '中央空调，自动调温');

-- 插入系统配置数据
INSERT INTO t_system_config (config_key, config_value, config_desc, config_type, is_system) VALUES 
('system.name', '校园空间动态预约系统', '系统名称', 'STRING', 1),
('reservation.max_advance_days', '7', '最大提前预约天数', 'NUMBER', 1),
('reservation.min_duration', '30', '最短预约时长(分钟)', 'NUMBER', 1),
('reservation.max_duration', '480', '最长预约时长(分钟)', 'NUMBER', 1),
('credit.initial_score', '100', '新用户初始信誉分', 'NUMBER', 1),
('credit.min_score', '60', '最低预约信誉分要求', 'NUMBER', 1),
('violation.penalty_score', '10', '违约扣除信誉分', 'NUMBER', 1),
('checkin.reward_score', '5', '签到奖励信誉分', 'NUMBER', 1),
('notification.email_enabled', 'true', '是否启用邮件通知', 'BOOLEAN', 1),
('notification.sms_enabled', 'false', '是否启用短信通知', 'BOOLEAN', 1);

-- =====================================================
-- 更新用户表，添加院系关联
-- =====================================================
ALTER TABLE t_user ADD COLUMN department_id BIGINT COMMENT '院系ID';
ALTER TABLE t_user ADD COLUMN avatar_url VARCHAR(500) COMMENT '头像URL';
ALTER TABLE t_user ADD COLUMN last_login_time TIMESTAMP NULL COMMENT '最后登录时间';
ALTER TABLE t_user ADD COLUMN login_count INT DEFAULT 0 COMMENT '登录次数';

-- 添加外键约束
ALTER TABLE t_user ADD FOREIGN KEY (department_id) REFERENCES t_department(id) ON DELETE SET NULL;

-- =====================================================
-- 更新空间表，添加分类关联
-- =====================================================
ALTER TABLE t_space ADD COLUMN category_id BIGINT COMMENT '分类ID';
ALTER TABLE t_space ADD COLUMN department_id BIGINT COMMENT '所属院系ID';
ALTER TABLE t_space ADD COLUMN manager_id BIGINT COMMENT '管理员ID';
ALTER TABLE t_space ADD COLUMN booking_rules JSON COMMENT '预约规则(JSON格式)';
ALTER TABLE t_space ADD COLUMN avg_rating DECIMAL(3,2) DEFAULT 0.00 COMMENT '平均评分';
ALTER TABLE t_space ADD COLUMN total_reviews INT DEFAULT 0 COMMENT '评价总数';

-- 添加外键约束
ALTER TABLE t_space ADD FOREIGN KEY (category_id) REFERENCES t_space_category(id) ON DELETE SET NULL;
ALTER TABLE t_space ADD FOREIGN KEY (department_id) REFERENCES t_department(id) ON DELETE SET NULL;
ALTER TABLE t_space ADD FOREIGN KEY (manager_id) REFERENCES t_user(id) ON DELETE SET NULL;

-- =====================================================
-- 更新预约表，添加更多字段
-- =====================================================
ALTER TABLE t_reservation ADD COLUMN qr_code VARCHAR(500) COMMENT 'QR码内容';
ALTER TABLE t_reservation ADD COLUMN approval_time TIMESTAMP NULL COMMENT '审核通过时间';
ALTER TABLE t_reservation ADD COLUMN actual_participants INT COMMENT '实际参与人数';
ALTER TABLE t_reservation ADD COLUMN late_minutes INT DEFAULT 0 COMMENT '迟到分钟数';
ALTER TABLE t_reservation ADD COLUMN overtime_minutes INT DEFAULT 0 COMMENT '超时分钟数';

-- =====================================================
-- 创建视图和索引优化
-- =====================================================

-- 预约详情视图
CREATE VIEW v_reservation_detail AS
SELECT 
    r.id as reservation_id,
    r.start_time,
    r.end_time,
    r.status,
    r.purpose,
    r.participants_count,
    r.qr_code,
    r.created_time,
    u.id as user_id,
    u.username,
    u.real_name,
    u.credit_score,
    u.phone,
    d1.name as user_department,
    s.id as space_id,
    s.name as space_name,
    s.location,
    s.type as space_type,
    s.capacity,
    s.avg_rating,
    d2.name as space_department,
    sc.name as space_category
FROM t_reservation r
JOIN t_user u ON r.user_id = u.id
LEFT JOIN t_department d1 ON u.department_id = d1.id
JOIN t_space s ON r.space_id = s.id
LEFT JOIN t_department d2 ON s.department_id = d2.id
LEFT JOIN t_space_category sc ON s.category_id = sc.id;

-- 空间使用率统计视图
CREATE VIEW v_space_utilization AS
SELECT 
    s.id,
    s.name,
    s.location,
    s.type,
    s.capacity,
    COUNT(r.id) as total_reservations,
    COUNT(CASE WHEN r.status = 'COMPLETED' THEN 1 END) as completed_reservations,
    COUNT(CASE WHEN r.status = 'CANCELLED' THEN 1 END) as cancelled_reservations,
    ROUND(AVG(s.avg_rating), 2) as avg_rating,
    s.total_reviews
FROM t_space s
LEFT JOIN t_reservation r ON s.id = r.space_id
GROUP BY s.id;

-- =====================================================
-- 存储过程
-- =====================================================

-- 获取用户预约统计
DELIMITER //
CREATE PROCEDURE GetUserReservationStats(IN p_user_id BIGINT)
BEGIN
    SELECT 
        COUNT(*) as total_reservations,
        COUNT(CASE WHEN status = 'COMPLETED' THEN 1 END) as completed_count,
        COUNT(CASE WHEN status = 'CANCELLED' THEN 1 END) as cancelled_count,
        COUNT(CASE WHEN status = 'OVERDUE' THEN 1 END) as overdue_count,
        ROUND(
            COUNT(CASE WHEN status = 'COMPLETED' THEN 1 END) * 100.0 / 
            NULLIF(COUNT(CASE WHEN status IN ('COMPLETED', 'OVERDUE') THEN 1 END), 0), 
            2
        ) as success_rate
    FROM t_reservation 
    WHERE user_id = p_user_id;
END //
DELIMITER ;

-- 获取空间可用时段
DELIMITER //
CREATE PROCEDURE GetAvailableTimeSlots(
    IN p_space_id BIGINT,
    IN p_date DATE,
    IN p_duration INT
)
BEGIN
    -- 这里可以实现复杂的时段计算逻辑
    SELECT 
        TIME('08:00:00') as start_time,
        TIME('22:00:00') as end_time,
        p_duration as duration;
END //
DELIMITER ;

-- =====================================================
-- 完成数据库扩展
-- =====================================================
SELECT '🎓 数据库扩展完成！现在有21个表，适合毕业设计要求！' as message;
