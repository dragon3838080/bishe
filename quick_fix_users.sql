-- =====================================================
-- ⚡ 快速修复用户数据脚本
-- =====================================================
-- 目的: 立即恢复基础用户数据，让系统可以正常使用
-- =====================================================

USE campus_reservation;

-- =====================================================
-- 立即插入基础用户数据（如果用户表为空）
-- =====================================================

-- 检查用户表是否为空，如果为空则插入基础数据
INSERT INTO t_user (username, password, role, real_name, email, phone, student_id, credit_score, status)
SELECT * FROM (
    SELECT 'admin' as username, 'admin123' as password, 'ADMIN' as role, '系统管理员' as real_name, 'admin@campus.edu' as email, '13900000001' as phone, 'ADM001' as student_id, 1000 as credit_score, 1 as status
    UNION ALL
    SELECT 'student001', 'student123', 'USER', '张三', 'zhangsan@student.edu', '13700001001', '2023001001', 100, 1
    UNION ALL
    SELECT 'student002', 'student123', 'USER', '李四', 'lisi@student.edu', '13700001002', '2023001002', 100, 1
    UNION ALL
    SELECT 'teacher001', 'teacher123', 'TEACHER', '王教授', 'wang@teacher.edu', '13800001001', 'T2023001', 150, 1
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM t_user LIMIT 1);

-- =====================================================
-- 确保基础空间数据存在
-- =====================================================

-- 检查空间表，如果为空则插入基础数据
INSERT INTO t_space (name, location, type, capacity, description, equipment, status, price_per_hour)
SELECT * FROM (
    SELECT '测试教室A-101' as name, '教学楼A栋1楼101室' as location, 'MULTIMEDIA_ROOM' as type, 40 as capacity, '多媒体教室，适合小班教学和研讨' as description, '投影仪,音响,白板,空调' as equipment, 'AVAILABLE' as status, 0.00 as price_per_hour
    UNION ALL
    SELECT '图书馆研讨室1', '图书馆3楼研讨区', 'STUDY_ROOM', 8, '安静的小组学习空间', '白板,插座,空调', 'AVAILABLE', 0.00
    UNION ALL
    SELECT '会议室B-203', '行政楼B栋2楼203室', 'MEETING_ROOM', 20, '中型会议室，配备完善的会议设施', '投影仪,音响,话筒,空调,茶水间', 'AVAILABLE', 0.00
    UNION ALL
    SELECT '计算机实验室', '信息楼3楼', 'LAB', 30, '配备最新计算机设备的实验室', '30台电脑,投影仪,打印机,空调', 'AVAILABLE', 0.00
    UNION ALL
    SELECT '艺术工作室1', '艺术楼2楼', 'ART_STUDIO', 15, '专业艺术创作空间', '画架,工作台,照明设备', 'AVAILABLE', 0.00
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM t_space LIMIT 1);

-- =====================================================
-- 添加一些示例预约数据
-- =====================================================

-- 为恢复的用户创建示例预约
INSERT INTO t_reservation (user_id, space_id, start_time, end_time, status, purpose, participants_count, qr_code)
SELECT * FROM (
    SELECT 2 as user_id, 1 as space_id, '2024-09-20 00:00:00' as start_time, '2024-09-20 02:00:00' as end_time, 'OVERDUE' as status, '期末复习' as purpose, 1 as participants_count, 'QR_20240920_001' as qr_code
    UNION ALL
    SELECT 3, 2, '2024-09-21 10:00:00', '2024-09-21 12:00:00', 'PENDING', '小组讨论', 4, 'QR_20240921_002'
    UNION ALL
    SELECT 2, 3, '2024-09-22 14:00:00', '2024-09-22 16:00:00', 'PENDING', '项目会议', 6, 'QR_20240922_003'
    UNION ALL
    SELECT 3, 4, '2024-09-19 09:00:00', '2024-09-19 11:00:00', 'COMPLETED', '编程实验', 15, 'QR_20240919_004'
    UNION ALL
    SELECT 4, 5, '2024-09-18 14:00:00', '2024-09-18 16:00:00', 'COMPLETED', '艺术创作', 8, 'QR_20240918_005'
) AS tmp
WHERE NOT EXISTS (SELECT 1 FROM t_reservation WHERE user_id IN (2,3,4));

-- =====================================================
-- 立即验证修复结果
-- =====================================================

SELECT '=== 快速修复验证 ===' as '⚡ 修复状态';

SELECT 
    '用户表' as '数据表',
    COUNT(*) as '记录数',
    CASE 
        WHEN COUNT(*) > 0 THEN '✅ 有数据'
        ELSE '❌ 仍为空'
    END as '状态'
FROM t_user
UNION ALL
SELECT 
    '空间表',
    COUNT(*),
    CASE 
        WHEN COUNT(*) > 0 THEN '✅ 有数据'
        ELSE '❌ 仍为空'
    END
FROM t_space
UNION ALL
SELECT 
    '预约表',
    COUNT(*),
    CASE 
        WHEN COUNT(*) > 0 THEN '✅ 有数据'
        ELSE '❌ 仍为空'
    END
FROM t_reservation;

-- 显示恢复的用户信息
SELECT '恢复的用户列表：' as '👥 用户信息';
SELECT id, username, real_name, role, credit_score FROM t_user ORDER BY id;

-- =====================================================
-- 🎯 修复完成
-- =====================================================
SELECT 
    '✅ 快速修复完成！' as '状态',
    '基础数据已恢复，系统可以正常登录使用' as '结果',
    '建议登录测试：admin/admin123 或 student001/student123' as '测试账号';
