-- =====================================================
-- 🚨 紧急修复脚本 - 恢复完整系统
-- =====================================================
-- 问题: 数据库表丢失，需要重新创建完整系统
-- 解决: 重新创建所有表和基础数据
-- =====================================================

-- 创建数据库（如果不存在）
CREATE DATABASE IF NOT EXISTS campus_reservation 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE campus_reservation;

-- =====================================================
-- 🔧 重新创建核心表结构
-- =====================================================

-- 1. 用户表
DROP TABLE IF EXISTS t_user;
CREATE TABLE t_user (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID主键',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名，唯一',
    password VARCHAR(255) NOT NULL COMMENT '密码',
    role ENUM('ADMIN', 'USER', 'TEACHER') NOT NULL DEFAULT 'USER' COMMENT '用户角色',
    credit_score INT NOT NULL DEFAULT 100 COMMENT '信誉分，默认100分',
    real_name VARCHAR(50) COMMENT '真实姓名',
    email VARCHAR(100) COMMENT '邮箱',
    phone VARCHAR(20) COMMENT '联系电话',
    student_id VARCHAR(30) COMMENT '学号/工号',
    avatar_url VARCHAR(500) COMMENT '头像URL',
    department_id BIGINT COMMENT '院系ID',
    last_login_time TIMESTAMP NULL COMMENT '最后登录时间',
    login_count INT DEFAULT 0 COMMENT '登录次数',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    status TINYINT DEFAULT 1 COMMENT '状态：1-正常，0-禁用'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 2. 空间表
DROP TABLE IF EXISTS t_space;
CREATE TABLE t_space (
    id BIGINT AUTO_INCREMENT PRIMARY KEY COMMENT '空间ID主键',
    name VARCHAR(100) NOT NULL COMMENT '空间名称',
    location VARCHAR(200) NOT NULL COMMENT '空间位置',
    type ENUM('CLASSROOM', 'MEETING_ROOM', 'LIBRARY_STUDY_ROOM', 'LAB', 'AUDITORIUM', 'GYM', 'MULTIMEDIA_ROOM', 'STUDY_ROOM', 'ART_STUDIO') NOT NULL COMMENT '空间类型',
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
    category_id BIGINT COMMENT '分类ID',
    department_id BIGINT COMMENT '所属院系ID',
    manager_id BIGINT COMMENT '管理员ID',
    avg_rating DECIMAL(3,2) DEFAULT 0.00 COMMENT '平均评分',
    total_reviews INT DEFAULT 0 COMMENT '评价总数',
    created_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间表';

-- 3. 预约表
DROP TABLE IF EXISTS t_reservation;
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
    qr_code VARCHAR(500) COMMENT 'QR码内容',
    approval_time TIMESTAMP NULL COMMENT '审核通过时间',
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
-- 🏢 创建扩展表
-- =====================================================

-- 院系表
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

-- 通知消息表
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
    INDEX idx_is_read (is_read)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通知消息表';

-- 空间评价表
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
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='空间评价表';

-- =====================================================
-- 📊 插入基础数据
-- =====================================================

-- 插入管理员和测试用户
INSERT INTO t_user (username, password, role, real_name, email, phone, student_id, credit_score, status) VALUES 
('admin', 'admin123', 'ADMIN', '系统管理员', 'admin@campus.edu', '13900000001', 'ADM001', 1000, 1),
('student001', 'student123', 'USER', '张三', 'zhangsan@student.edu', '13700001001', '2023001001', 100, 1),
('student002', 'student123', 'USER', '李四', 'lisi@student.edu', '13700001002', '2023001002', 100, 1),
('teacher001', 'teacher123', 'TEACHER', '王教授', 'wang@teacher.edu', '13800001001', 'T2023001', 150, 1);

-- 插入院系数据
INSERT INTO t_department (name, code, description, contact_person, contact_phone, contact_email, building_location, status) VALUES 
('计算机科学与技术学院', 'CS', '负责计算机相关专业教学和科研', '张教授', '13800001001', 'cs@university.edu', '信息楼A座', 1),
('电子信息工程学院', 'EE', '负责电子信息相关专业教学和科研', '李教授', '13800001002', 'ee@university.edu', '工程楼B座', 1),
('机械工程学院', 'ME', '负责机械工程相关专业教学和科研', '王教授', '13800001003', 'me@university.edu', '机械楼C座', 1);

-- 插入测试空间
INSERT INTO t_space (name, location, type, capacity, description, equipment, status, price_per_hour) VALUES 
('测试教室A-101', '教学楼A栋1楼101室', 'MULTIMEDIA_ROOM', 40, '多媒体教室，适合小班教学和研讨', '投影仪,音响,白板,空调', 'AVAILABLE', 0.00),
('图书馆研讨室1', '图书馆3楼研讨区', 'STUDY_ROOM', 8, '安静的小组学习空间', '白板,插座,空调', 'AVAILABLE', 0.00),
('会议室B-203', '行政楼B栋2楼203室', 'MEETING_ROOM', 20, '中型会议室，配备完善的会议设施', '投影仪,音响,话筒,空调,茶水间', 'AVAILABLE', 0.00),
('计算机实验室', '信息楼3楼', 'LAB', 30, '配备最新计算机设备的实验室', '30台电脑,投影仪,打印机,空调', 'AVAILABLE', 0.00),
('艺术工作室1', '艺术楼2楼', 'ART_STUDIO', 15, '专业艺术创作空间', '画架,工作台,照明设备', 'AVAILABLE', 0.00);

-- 插入示例预约
INSERT INTO t_reservation (user_id, space_id, start_time, end_time, status, purpose, participants_count, qr_code) VALUES 
(2, 1, '2024-09-20 00:00:00', '2024-09-20 02:00:00', 'OVERDUE', '期末复习', 1, 'QR_20240920_001'),
(3, 2, '2024-09-21 10:00:00', '2024-09-21 12:00:00', 'PENDING', '小组讨论', 4, 'QR_20240921_002'),
(2, 3, '2024-09-22 14:00:00', '2024-09-22 16:00:00', 'PENDING', '项目会议', 6, 'QR_20240922_003'),
(3, 4, '2024-09-19 09:00:00', '2024-09-19 11:00:00', 'COMPLETED', '编程实验', 15, 'QR_20240919_004'),
(4, 5, '2024-09-18 14:00:00', '2024-09-18 16:00:00', 'COMPLETED', '艺术创作', 8, 'QR_20240918_005');

-- 插入欢迎通知
INSERT INTO t_notification (user_id, title, content, type, is_read, priority) VALUES 
(2, '欢迎使用校园空间预约系统', '欢迎您，张三！感谢您使用校园空间预约系统。您可以在这里预约各类学习和活动空间。', 'SYSTEM', 0, 'NORMAL'),
(3, '欢迎使用校园空间预约系统', '欢迎您，李四！感谢您使用校园空间预约系统。您可以在这里预约各类学习和活动空间。', 'SYSTEM', 0, 'NORMAL'),
(4, '欢迎使用校园空间预约系统', '欢迎您，王教授！感谢您使用校园空间预约系统。', 'SYSTEM', 1, 'NORMAL'),
(2, '头像功能上线', '个人中心新增头像上传功能！您可以上传自己的照片或选择系统提供的默认头像。', 'SYSTEM', 0, 'NORMAL'),
(3, '预约提醒', '您有一个即将开始的预约，请提前准备。', 'REMINDER', 2, 0, 'HIGH');

-- 插入空间评价
INSERT INTO t_space_review (space_id, user_id, rating, content, is_anonymous, status) VALUES 
(1, 2, 5, '教室环境很好，投影清晰，音响效果也不错。', 0, 'PUBLISHED'),
(1, 3, 4, '整体不错，就是空调有点吵，希望能改善一下。', 0, 'PUBLISHED'),
(2, 2, 5, '研讨室很安静，讨论氛围很好，白板也很好用。', 0, 'PUBLISHED'),
(3, 3, 4, '会议室设施完善，适合正式会议。', 1, 'PUBLISHED'),
(4, 4, 5, '实验室设备先进，编程环境很棒！', 0, 'PUBLISHED');

-- 更新空间评分
UPDATE t_space SET 
    avg_rating = (SELECT ROUND(AVG(rating), 1) FROM t_space_review WHERE space_id = t_space.id),
    total_reviews = (SELECT COUNT(*) FROM t_space_review WHERE space_id = t_space.id)
WHERE id IN (SELECT DISTINCT space_id FROM t_space_review);

-- =====================================================
-- 🔧 创建端口检查和清理脚本
-- =====================================================

-- 在Windows系统中，创建一个批处理文件来处理端口问题
-- 这个SQL脚本无法直接处理端口，需要在操作系统层面处理

-- =====================================================
-- ✅ 验证修复结果
-- =====================================================

SELECT '=== 紧急修复验证 ===' as '🚨 修复状态';

SELECT 
    '用户表' as '表名',
    COUNT(*) as '记录数',
    CASE 
        WHEN COUNT(*) >= 3 THEN '✅ 修复成功'
        ELSE '❌ 仍有问题'
    END as '状态'
FROM t_user
UNION ALL
SELECT 
    '空间表',
    COUNT(*),
    CASE 
        WHEN COUNT(*) >= 5 THEN '✅ 修复成功'
        ELSE '❌ 仍有问题'
    END
FROM t_space
UNION ALL
SELECT 
    '预约表',
    COUNT(*),
    CASE 
        WHEN COUNT(*) >= 3 THEN '✅ 修复成功'
        ELSE '❌ 仍有问题'
    END
FROM t_reservation
UNION ALL
SELECT 
    '通知表',
    COUNT(*),
    CASE 
        WHEN COUNT(*) >= 3 THEN '✅ 修复成功'
        ELSE '❌ 仍有问题'
    END
FROM t_notification
UNION ALL
SELECT 
    '评价表',
    COUNT(*),
    CASE 
        WHEN COUNT(*) >= 3 THEN '✅ 修复成功'
        ELSE '❌ 仍有问题'
    END
FROM t_space_review;

-- 显示可用的登录账户
SELECT '可用的登录账户：' as '🔑 登录信息';
SELECT 
    username as '用户名',
    password as '密码',
    role as '角色',
    real_name as '姓名'
FROM t_user 
ORDER BY 
    CASE role 
        WHEN 'ADMIN' THEN 1 
        WHEN 'TEACHER' THEN 2 
        ELSE 3 
    END, 
    id;

-- =====================================================
-- 🎯 修复完成
-- =====================================================
SELECT 
    '✅ 紧急修复完成！' as '状态',
    '数据库已重建，基础数据已恢复' as '结果',
    '现在可以启动后端服务了' as '下一步';
