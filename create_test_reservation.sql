-- 创建完整的测试预约数据
USE campus_reservation;

-- 1. 先查看现有用户
SELECT '=== 现有用户 ===' as info;
SELECT id, username, password, role, real_name FROM t_user WHERE username = 'student001';

-- 2. 如果用户不存在，创建用户
INSERT IGNORE INTO t_user (username, password, role, credit_score, real_name, email, phone, student_id, status) VALUES 
('student001', '123456', 'USER', 100, '张三', 'zhang.san@student.edu', '13800138001', '2024001', 1);

-- 3. 获取用户ID
SET @user_id = (SELECT id FROM t_user WHERE username = 'student001');
SELECT CONCAT('用户ID: ', @user_id) as user_info;

-- 4. 查看现有空间
SELECT '=== 现有空间 ===' as info;
SELECT id, name, type, status FROM t_space WHERE status = 'AVAILABLE' LIMIT 5;

-- 5. 如果没有空间，创建一个测试空间
INSERT IGNORE INTO t_space (id, name, location, type, capacity, description, equipment, status) VALUES 
(1, '测试会议室', '测试楼1楼', 'MEETING_ROOM', 10, '用于测试的会议室', '投影仪,白板', 'AVAILABLE');

-- 6. 删除该用户的现有预约
DELETE FROM t_reservation WHERE user_id = @user_id;

-- 7. 创建测试预约
INSERT INTO t_reservation (user_id, space_id, start_time, end_time, status, purpose, participants_count, total_fee, created_time, updated_time) VALUES 
(@user_id, 1, DATE_ADD(NOW(), INTERVAL 1 HOUR), DATE_ADD(NOW(), INTERVAL 3 HOUR), 'PENDING', '期末复习准备', 1, 0.00, NOW(), NOW());

-- 8. 验证插入结果
SELECT '=== 新创建的预约 ===' as info;
SELECT 
    r.id,
    r.user_id,
    u.username,
    r.space_id,
    s.name as space_name,
    r.start_time,
    r.end_time,
    r.status,
    r.purpose,
    r.created_time
FROM t_reservation r
JOIN t_user u ON r.user_id = u.id
JOIN t_space s ON r.space_id = s.id
WHERE u.username = 'student001';

-- 9. 统计信息
SELECT 
    '总预约数' as metric,
    COUNT(*) as count
FROM t_reservation
UNION ALL
SELECT 
    'student001的预约数' as metric,
    COUNT(*) as count
FROM t_reservation r
JOIN t_user u ON r.user_id = u.id
WHERE u.username = 'student001';
