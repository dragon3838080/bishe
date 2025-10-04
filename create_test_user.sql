-- 创建测试用户和数据
-- 用于测试签到功能

-- 1. 创建测试用户
INSERT IGNORE INTO t_user (
    username, 
    password, 
    real_name, 
    email, 
    phone, 
    student_id, 
    role, 
    credit_score, 
    status,
    created_time,
    updated_time
) VALUES (
    'testuser001', 
    '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iKXIGfZEKTIqjlC.fOkjrwYnRBCC', -- 123456
    '测试用户', 
    'test@example.com', 
    '13800138000', 
    '2024001', 
    'STUDENT', 
    100, 
    1,
    NOW(),
    NOW()
);

-- 2. 确保有测试空间
INSERT IGNORE INTO t_space (
    name, 
    type, 
    location, 
    capacity, 
    description, 
    status,
    hourly_rate,
    max_booking_duration,
    advance_booking_days,
    created_time,
    updated_time
) VALUES (
    '测试会议室A', 
    'MEETING_ROOM', 
    '图书馆2楼201', 
    10, 
    '用于测试的会议室', 
    'AVAILABLE',
    0.00,
    480,
    7,
    NOW(),
    NOW()
);

-- 3. 创建一个测试预约（当前时间，可以立即签到）
INSERT INTO t_reservation (
    user_id,
    space_id,
    start_time,
    end_time,
    purpose,
    participants_count,
    status,
    total_fee,
    created_time,
    updated_time
) VALUES (
    (SELECT id FROM t_user WHERE username = 'testuser001'),
    (SELECT id FROM t_space WHERE name = '测试会议室A'),
    DATE_SUB(NOW(), INTERVAL 5 MINUTE), -- 5分钟前开始，可以签到
    DATE_ADD(NOW(), INTERVAL 115 MINUTE), -- 2小时后结束
    '测试签到功能',
    1,
    'PENDING',
    0.00,
    NOW(),
    NOW()
);

-- 4. 查看创建的数据
SELECT 
    u.id as user_id,
    u.username,
    s.id as space_id,
    s.name as space_name,
    r.id as reservation_id,
    r.start_time,
    r.end_time,
    r.status
FROM t_user u, t_space s, t_reservation r
WHERE u.username = 'testuser001'
  AND s.name = '测试会议室A'
  AND r.user_id = u.id
  AND r.space_id = s.id
ORDER BY r.created_time DESC
LIMIT 1;
