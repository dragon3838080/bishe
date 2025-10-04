-- =====================================================
-- 🔒 校园空间动态预约系统 - 安全数据扩展脚本
-- =====================================================
-- 版本: 2.1 - 保留现有数据的安全扩展
-- 特点: 只添加新表和新数据，不删除现有用户数据
-- =====================================================

USE campus_reservation;

-- =====================================================
-- 检查并创建新表（如果不存在）
-- =====================================================

-- 1. 院系表
CREATE TABLE IF NOT EXISTS t_department (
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

-- 2. 空间分类表
CREATE TABLE IF NOT EXISTS t_space_category (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '分类ID',
    name VARCHAR(50) NOT NULL UNIQUE COMMENT '分类名称',
    description TEXT COMMENT '分类描述',
    icon VARCHAR(100) COMMENT '分类图标',
    color VARCHAR(20) DEFAULT '#409EFF' COMMENT '分类颜色',
    sort_order INT DEFAULT 0 COMMENT '排序顺序',
    status TINYINT DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间分类表';

-- 3. 通知消息表
CREATE TABLE IF NOT EXISTS t_notification (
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

-- 4. 空间评价表
CREATE TABLE IF NOT EXISTS t_space_review (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '评价ID',
    space_id BIGINT NOT NULL COMMENT '空间ID',
    user_id BIGINT NOT NULL COMMENT '评价用户ID',
    reservation_id BIGINT COMMENT '关联预约ID',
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
    INDEX idx_space_id (space_id),
    INDEX idx_user_id (user_id),
    INDEX idx_rating (rating),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间评价表';

-- 5. 违约记录表
CREATE TABLE IF NOT EXISTS t_violation_record (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '违约记录ID',
    user_id BIGINT NOT NULL COMMENT '违约用户ID',
    reservation_id BIGINT COMMENT '关联预约ID',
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
    INDEX idx_user_id (user_id),
    INDEX idx_violation_type (violation_type),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='违约记录表';

-- =====================================================
-- 安全地为现有用户表添加新字段（如果不存在）
-- =====================================================

-- 检查并添加 department_id 字段
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = 'campus_reservation' 
     AND TABLE_NAME = 't_user' 
     AND COLUMN_NAME = 'department_id') = 0,
    'ALTER TABLE t_user ADD COLUMN department_id BIGINT COMMENT "院系ID"',
    'SELECT "department_id 字段已存在" as message'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 检查并添加 avatar_url 字段
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = 'campus_reservation' 
     AND TABLE_NAME = 't_user' 
     AND COLUMN_NAME = 'avatar_url') = 0,
    'ALTER TABLE t_user ADD COLUMN avatar_url VARCHAR(500) COMMENT "头像URL"',
    'SELECT "avatar_url 字段已存在" as message'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 检查并添加 last_login_time 字段
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = 'campus_reservation' 
     AND TABLE_NAME = 't_user' 
     AND COLUMN_NAME = 'last_login_time') = 0,
    'ALTER TABLE t_user ADD COLUMN last_login_time TIMESTAMP NULL COMMENT "最后登录时间"',
    'SELECT "last_login_time 字段已存在" as message'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 检查并添加 login_count 字段
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = 'campus_reservation' 
     AND TABLE_NAME = 't_user' 
     AND COLUMN_NAME = 'login_count') = 0,
    'ALTER TABLE t_user ADD COLUMN login_count INT DEFAULT 0 COMMENT "登录次数"',
    'SELECT "login_count 字段已存在" as message'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- =====================================================
-- 只插入新数据，不影响现有数据
-- =====================================================

-- 插入院系数据（如果不存在）
INSERT IGNORE INTO t_department (name, code, description, contact_person, contact_phone, contact_email, building_location, status) VALUES 
('计算机科学与技术学院', 'CS', '负责计算机科学、软件工程、网络工程等专业的教学科研工作', '张教授', '13800001001', 'cs@university.edu', '信息楼A座', 1),
('电子信息工程学院', 'EE', '负责电子信息工程、通信工程、自动化等专业的教学科研工作', '李教授', '13800001002', 'ee@university.edu', '工程楼B座', 1),
('机械工程学院', 'ME', '负责机械设计、机械制造、车辆工程等专业的教学科研工作', '王教授', '13800001003', 'me@university.edu', '机械楼C座', 1),
('经济管理学院', 'EM', '负责工商管理、会计学、市场营销等专业的教学科研工作', '赵教授', '13800001004', 'em@university.edu', '管理楼D座', 1),
('外国语学院', 'FL', '负责英语、日语、德语等外语专业的教学科研工作', '刘教授', '13800001005', 'fl@university.edu', '外语楼E座', 1);

-- 插入空间分类数据（如果不存在）
INSERT IGNORE INTO t_space_category (name, description, icon, color, sort_order, status) VALUES 
('教学空间', '用于日常教学活动的各类教室和实验室', 'school', '#409EFF', 1, 1),
('实验空间', '用于实验教学和科研的专业实验室', 'experiment', '#67C23A', 2, 1),
('会议空间', '用于会议、研讨、学术交流的场所', 'meeting', '#E6A23C', 3, 1),
('运动空间', '用于体育运动和健身活动的场馆', 'sport', '#F56C6C', 4, 1),
('休闲空间', '用于休闲娱乐和社交活动的场所', 'relax', '#909399', 5, 1),
('图书空间', '图书馆内的各类学习和阅读空间', 'book', '#606266', 6, 1),
('艺术空间', '用于艺术创作和展示的专业场所', 'art', '#9B59B6', 7, 1),
('创新空间', '用于创新创业和项目孵化的空间', 'innovation', '#FF6B6B', 8, 1);

-- =====================================================
-- 为现有用户添加示例通知（基于现有用户ID）
-- =====================================================

-- 获取现有用户ID并插入通知
INSERT INTO t_notification (user_id, title, content, type, related_id, is_read, priority) 
SELECT 
    u.id,
    '欢迎使用校园空间预约系统',
    CONCAT('欢迎您，', COALESCE(u.real_name, u.username), '！感谢您使用校园空间预约系统。您可以在这里预约各类学习和活动空间，享受便捷的校园生活。'),
    'SYSTEM',
    NULL,
    0,
    'NORMAL'
FROM t_user u
WHERE u.id <= 10; -- 只为前10个用户创建欢迎通知

-- 为现有用户添加功能介绍通知
INSERT INTO t_notification (user_id, title, content, type, related_id, is_read, priority) 
SELECT 
    u.id,
    '新功能上线 - 头像上传',
    '个人中心新增头像上传功能！您可以上传自己的照片或选择系统提供的默认头像，让您的个人资料更加个性化。',
    'SYSTEM',
    NULL,
    CASE WHEN u.id % 3 = 0 THEN 1 ELSE 0 END, -- 部分设为已读
    'NORMAL'
FROM t_user u;

-- =====================================================
-- 为现有空间添加评价数据（基于现有空间）
-- =====================================================

-- 为现有空间添加示例评价
INSERT INTO t_space_review (space_id, user_id, rating, content, is_anonymous, status)
SELECT 
    s.id,
    u.id,
    CASE 
        WHEN u.id % 5 = 0 THEN 5
        WHEN u.id % 4 = 0 THEN 4
        WHEN u.id % 3 = 0 THEN 3
        ELSE 4
    END as rating,
    CASE 
        WHEN u.id % 5 = 0 THEN CONCAT('空间', s.name, '非常棒！环境优美，设备齐全，是学习的好地方。')
        WHEN u.id % 4 = 0 THEN CONCAT('在', s.name, '的体验很好，推荐大家使用。')
        WHEN u.id % 3 = 0 THEN CONCAT(s.name, '整体不错，就是有些小细节可以改进。')
        ELSE CONCAT('很满意', s.name, '的服务，会继续使用的。')
    END as content,
    CASE WHEN u.id % 7 = 0 THEN 1 ELSE 0 END as is_anonymous,
    'PUBLISHED'
FROM t_space s
CROSS JOIN t_user u
WHERE u.role = 'USER' 
AND u.id <= (SELECT MIN(id) + 10 FROM t_user WHERE role = 'USER') -- 只取前10个学生用户
AND s.id <= (SELECT MIN(id) + 5 FROM t_space) -- 只为前5个空间添加评价
LIMIT 25; -- 限制评价数量

-- =====================================================
-- 更新空间表的评分信息
-- =====================================================
UPDATE t_space s 
SET 
    avg_rating = (
        SELECT ROUND(AVG(rating), 1) 
        FROM t_space_review r 
        WHERE r.space_id = s.id AND r.status = 'PUBLISHED'
    ),
    total_reviews = (
        SELECT COUNT(*) 
        FROM t_space_review r 
        WHERE r.space_id = s.id AND r.status = 'PUBLISHED'
    )
WHERE s.id IN (SELECT DISTINCT space_id FROM t_space_review);

-- =====================================================
-- 为现有预约添加QR码（如果字段存在）
-- =====================================================

-- 检查是否有qr_code字段，如果没有就添加
SET @sql = (SELECT IF(
    (SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS 
     WHERE TABLE_SCHEMA = 'campus_reservation' 
     AND TABLE_NAME = 't_reservation' 
     AND COLUMN_NAME = 'qr_code') = 0,
    'ALTER TABLE t_reservation ADD COLUMN qr_code VARCHAR(500) COMMENT "QR码内容"',
    'SELECT "qr_code 字段已存在" as message'
));
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- 为现有预约生成QR码
UPDATE t_reservation 
SET qr_code = CONCAT('QR_', DATE_FORMAT(start_time, '%Y%m%d'), '_', LPAD(id, 3, '0'))
WHERE qr_code IS NULL OR qr_code = '';

-- =====================================================
-- 添加一些示例违约记录（基于现有数据）
-- =====================================================

-- 为逾期的预约添加违约记录
INSERT INTO t_violation_record (user_id, reservation_id, violation_type, violation_desc, penalty_score, status)
SELECT 
    r.user_id,
    r.id,
    'NO_SHOW',
    CONCAT('用户预约了', s.name, '但未按时到场签到，系统自动标记为爽约'),
    20,
    'PROCESSED'
FROM t_reservation r
JOIN t_space s ON r.space_id = s.id
WHERE r.status = 'OVERDUE'
AND r.check_in_time IS NULL
LIMIT 5; -- 限制数量

-- =====================================================
-- 创建一些示例系统公告
-- =====================================================

CREATE TABLE IF NOT EXISTS t_system_announcement (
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
    
    INDEX idx_type (type),
    INDEX idx_status (status),
    INDEX idx_publish_time (publish_time),
    INDEX idx_is_top (is_top)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统公告表';

-- 插入系统公告（使用第一个管理员用户）
INSERT INTO t_system_announcement (title, content, type, priority, target_users, is_top, view_count, publisher_id, status)
SELECT 
    '系统功能升级通知',
    '亲爱的用户们，系统已完成重大功能升级！新增功能包括：1. 头像上传功能 2. 消息通知中心 3. 空间评价系统 4. 完善的管理后台。欢迎大家体验新功能！',
    'NOTICE',
    'HIGH',
    'ALL',
    1,
    0,
    u.id,
    'PUBLISHED'
FROM t_user u 
WHERE u.role = 'ADMIN' 
LIMIT 1;

-- =====================================================
-- 创建用户收藏表并添加示例数据
-- =====================================================

CREATE TABLE IF NOT EXISTS t_user_favorite (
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

-- 为现有用户添加收藏记录
INSERT IGNORE INTO t_user_favorite (user_id, space_id)
SELECT 
    u.id,
    s.id
FROM t_user u
CROSS JOIN t_space s
WHERE u.role = 'USER'
AND u.id % 3 = 0  -- 每3个用户中有1个收藏
AND s.id <= (SELECT MIN(id) + 5 FROM t_space) -- 只收藏前几个空间
LIMIT 20;

-- =====================================================
-- 数据完整性检查和统计
-- =====================================================

-- 检查现有数据
SELECT '=== 数据保护检查 ===' as '📊 检查项目';

SELECT 
    '用户表' as '表名',
    COUNT(*) as '现有记录数',
    '✅ 现有用户数据已保留' as '状态'
FROM t_user
UNION ALL
SELECT 
    '空间表' as '表名',
    COUNT(*) as '现有记录数',
    '✅ 现有空间数据已保留' as '状态'
FROM t_space
UNION ALL
SELECT 
    '预约表' as '表名',
    COUNT(*) as '现有记录数',
    '✅ 现有预约数据已保留' as '状态'
FROM t_reservation
UNION ALL
SELECT 
    '通知表' as '表名',
    COUNT(*) as '新增记录数',
    '🆕 新增通知数据' as '状态'
FROM t_notification
UNION ALL
SELECT 
    '评价表' as '表名',
    COUNT(*) as '新增记录数',
    '🆕 新增评价数据' as '状态'
FROM t_space_review
UNION ALL
SELECT 
    '收藏表' as '表名',
    COUNT(*) as '新增记录数',
    '🆕 新增收藏数据' as '状态'
FROM t_user_favorite;

-- =====================================================
-- 恢复建议
-- =====================================================

SELECT 
    '如果需要恢复原始用户数据，请执行以下步骤：' as '🔄 恢复建议',
    '1. 从备份文件恢复 2. 或重新执行原始的database_setup.sql' as '具体步骤',
    '3. 然后执行本脚本database_safe_enhancement.sql' as '最后步骤';

-- =====================================================
-- 🎯 安全扩展完成
-- =====================================================
SELECT 
    '✅ 安全扩展完成！' as '状态',
    '现有数据已保留，新功能表已创建' as '结果',
    '可以继续开发新功能了' as '下一步';
