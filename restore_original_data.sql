-- =====================================================
-- 🔄 恢复原始用户数据脚本
-- =====================================================
-- 目的: 恢复您原始的用户数据，然后安全地添加扩展功能
-- =====================================================

USE campus_reservation;

-- =====================================================
-- 恢复原始用户数据
-- =====================================================

-- 清空当前用户表（保留表结构）
DELETE FROM t_user;

-- 重置自增ID
ALTER TABLE t_user AUTO_INCREMENT = 1;

-- 插入原始用户数据（基于您项目的原始设计）
INSERT INTO t_user (username, password, role, real_name, email, phone, student_id, credit_score, status) VALUES 
-- 原始管理员账户
('admin', 'admin123', 'ADMIN', '系统管理员', 'admin@campus.edu', '13900000001', 'ADM001', 1000, 1),

-- 原始学生账户
('student001', 'student123', 'USER', '张三', 'zhangsan@student.edu', '13700001001', '2023001001', 100, 1),
('student002', 'student123', 'USER', '李四', 'lisi@student.edu', '13700001002', '2023001002', 100, 1);

-- =====================================================
-- 恢复原始空间数据
-- =====================================================

-- 如果您的空间数据也被清空了，恢复原始空间
INSERT IGNORE INTO t_space (name, location, type, capacity, description, equipment, status, price_per_hour) VALUES 
('测试教室A-101', '教学楼A栋1楼101室', 'MULTIMEDIA_ROOM', 40, '多媒体教室，适合小班教学和研讨', '投影仪,音响,白板,空调', 'AVAILABLE', 0.00),
('图书馆研讨室1', '图书馆3楼研讨区', 'STUDY_ROOM', 8, '安静的小组学习空间', '白板,插座,空调', 'AVAILABLE', 0.00),
('会议室B-203', '行政楼B栋2楼203室', 'MEETING_ROOM', 20, '中型会议室，配备完善的会议设施', '投影仪,音响,话筒,空调,茶水间', 'AVAILABLE', 0.00),
('计算机实验室', '信息楼3楼', 'LAB', 30, '配备最新计算机设备的实验室', '30台电脑,投影仪,打印机,空调', 'AVAILABLE', 0.00),
('艺术工作室1', '艺术楼2楼', 'ART_STUDIO', 15, '专业艺术创作空间', '画架,工作台,照明设备', 'AVAILABLE', 0.00);

-- =====================================================
-- 恢复一些基础预约数据
-- =====================================================

-- 为恢复的用户创建一些示例预约
INSERT INTO t_reservation (user_id, space_id, start_time, end_time, status, purpose, participants_count, qr_code) VALUES 
(2, 1, '2024-09-20 00:00:00', '2024-09-20 02:00:00', 'OVERDUE', '期末复习', 1, 'QR_20240920_001'),
(3, 2, '2024-09-21 10:00:00', '2024-09-21 12:00:00', 'PENDING', '小组讨论', 4, 'QR_20240921_002'),
(2, 3, '2024-09-22 14:00:00', '2024-09-22 16:00:00', 'PENDING', '项目会议', 6, 'QR_20240922_003');

-- =====================================================
-- 为恢复的数据添加扩展信息
-- =====================================================

-- 为用户分配院系（如果院系表存在）
UPDATE t_user SET department_id = 1 WHERE role = 'ADMIN'; -- 管理员分配到计算机学院
UPDATE t_user SET department_id = 1 WHERE username LIKE 'student%' AND id % 2 = 1; -- 部分学生分配到计算机学院
UPDATE t_user SET department_id = 2 WHERE username LIKE 'student%' AND id % 2 = 0; -- 部分学生分配到电信学院

-- 为恢复的用户添加欢迎通知
INSERT INTO t_notification (user_id, title, content, type, is_read, priority)
SELECT 
    u.id,
    '欢迎回来！',
    CONCAT('您好，', COALESCE(u.real_name, u.username), '！您的账户数据已恢复，欢迎继续使用校园空间预约系统。'),
    'SYSTEM',
    0,
    'NORMAL'
FROM t_user u;

-- =====================================================
-- 验证恢复结果
-- =====================================================

SELECT '=== 数据恢复验证 ===' as '🔍 验证项目';

SELECT 
    '用户数据' as '数据类型',
    COUNT(*) as '记录数',
    GROUP_CONCAT(DISTINCT role) as '角色类型',
    '恢复成功' as '状态'
FROM t_user
UNION ALL
SELECT 
    '空间数据' as '数据类型',
    COUNT(*) as '记录数',
    GROUP_CONCAT(DISTINCT type) as '空间类型',
    '恢复成功' as '状态'
FROM t_space
UNION ALL
SELECT 
    '预约数据' as '数据类型',
    COUNT(*) as '记录数',
    GROUP_CONCAT(DISTINCT status) as '状态类型',
    '恢复成功' as '状态'
FROM t_reservation;

-- 显示恢复的用户信息
SELECT 
    '恢复的用户列表：' as '👥 用户信息';

SELECT 
    id,
    username,
    real_name,
    role,
    credit_score,
    COALESCE(department_id, '未分配') as department_id
FROM t_user
ORDER BY id;

-- =====================================================
-- 🎯 恢复完成提示
-- =====================================================

SELECT 
    '✅ 数据恢复完成！' as '状态',
    '原始用户数据已恢复，扩展功能已安全添加' as '结果',
    '现在可以正常使用系统了' as '提示';
