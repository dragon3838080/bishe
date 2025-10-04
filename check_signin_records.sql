-- 检查签到记录的SQL查询
-- 这个脚本用于验证签到记录是否正确存储在数据库中

-- 1. 查看所有预约记录，包括签到信息
SELECT 
    r.id as reservation_id,
    u.username,
    u.real_name,
    s.name as space_name,
    s.location as space_location,
    r.start_time,
    r.end_time,
    r.check_in_time,
    r.status,
    CASE 
        WHEN r.check_in_time IS NOT NULL THEN '已签到'
        ELSE '未签到'
    END as signin_status,
    CASE 
        WHEN r.check_in_time IS NOT NULL AND 
             r.check_in_time >= DATE_SUB(r.start_time, INTERVAL 15 MINUTE) AND 
             r.check_in_time <= DATE_ADD(r.start_time, INTERVAL 15 MINUTE) 
        THEN '准时'
        WHEN r.check_in_time IS NOT NULL 
        THEN '迟到'
        ELSE '未签到'
    END as ontime_status,
    r.created_time
FROM t_reservation r
JOIN t_user u ON r.user_id = u.id
JOIN t_space s ON r.space_id = s.id
ORDER BY r.created_time DESC
LIMIT 10;

-- 2. 统计签到情况
SELECT 
    COUNT(*) as total_reservations,
    COUNT(r.check_in_time) as signed_in_count,
    COUNT(*) - COUNT(r.check_in_time) as not_signed_in_count,
    ROUND(COUNT(r.check_in_time) * 100.0 / COUNT(*), 2) as signin_rate
FROM t_reservation r;

-- 3. 查看最近的签到记录（用于验证API返回的数据）
SELECT 
    r.id,
    s.name as spaceName,
    s.location as spaceLocation,
    r.start_time as reservationStart,
    r.end_time as reservationEnd,
    r.check_in_time as signInTime,
    CASE 
        WHEN r.check_in_time IS NOT NULL AND 
             r.check_in_time >= DATE_SUB(r.start_time, INTERVAL 15 MINUTE) AND 
             r.check_in_time <= DATE_ADD(r.start_time, INTERVAL 15 MINUTE) 
        THEN true
        ELSE false
    END as onTime,
    CASE 
        WHEN r.check_in_time IS NOT NULL AND 
             r.check_in_time >= DATE_SUB(r.start_time, INTERVAL 15 MINUTE) AND 
             r.check_in_time <= DATE_ADD(r.start_time, INTERVAL 15 MINUTE) 
        THEN 5
        ELSE 2
    END as creditChange
FROM t_reservation r
JOIN t_space s ON r.space_id = s.id
WHERE r.check_in_time IS NOT NULL
ORDER BY r.check_in_time DESC
LIMIT 5;
