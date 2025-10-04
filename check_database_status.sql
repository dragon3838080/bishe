-- =====================================================
-- 🔍 数据库状态检查脚本
-- =====================================================

USE campus_reservation;

-- 检查所有表是否存在
SELECT '=== 数据库表检查 ===' as '📊 检查项目';

SELECT 
    TABLE_NAME as '表名',
    TABLE_ROWS as '估计记录数',
    ROUND(DATA_LENGTH/1024/1024, 2) as '大小(MB)',
    TABLE_COMMENT as '说明'
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_SCHEMA = 'campus_reservation'
ORDER BY TABLE_NAME;

-- 检查核心表的数据量
SELECT '=== 核心表数据检查 ===' as '📊 数据状态';

SELECT 
    '用户表' as '表名',
    COUNT(*) as '实际记录数',
    CASE 
        WHEN COUNT(*) = 0 THEN '❌ 空表'
        WHEN COUNT(*) < 3 THEN '⚠️  数据较少'
        ELSE '✅ 数据正常'
    END as '状态'
FROM t_user
UNION ALL
SELECT 
    '空间表',
    COUNT(*),
    CASE 
        WHEN COUNT(*) = 0 THEN '❌ 空表'
        WHEN COUNT(*) < 3 THEN '⚠️  数据较少'
        ELSE '✅ 数据正常'
    END
FROM t_space
UNION ALL
SELECT 
    '预约表',
    COUNT(*),
    CASE 
        WHEN COUNT(*) = 0 THEN '❌ 空表'
        WHEN COUNT(*) < 3 THEN '⚠️  数据较少'
        ELSE '✅ 数据正常'
    END
FROM t_reservation;

-- 如果表存在，显示用户信息
SELECT '=== 现有用户信息 ===' as '👥 用户列表';

SELECT 
    id,
    username,
    real_name,
    role,
    credit_score,
    status,
    created_time
FROM t_user 
ORDER BY id
LIMIT 10;

-- 显示空间信息
SELECT '=== 现有空间信息 ===' as '🏠 空间列表';

SELECT 
    id,
    name,
    location,
    type,
    capacity,
    status
FROM t_space 
ORDER BY id
LIMIT 10;

-- =====================================================
-- 🎯 问题诊断
-- =====================================================

SELECT 
    CASE 
        WHEN (SELECT COUNT(*) FROM t_user) = 0 THEN '❌ 用户表为空，需要执行 emergency_fix.sql'
        WHEN (SELECT COUNT(*) FROM t_space) = 0 THEN '❌ 空间表为空，需要执行 emergency_fix.sql'
        WHEN (SELECT COUNT(*) FROM t_user) < 3 THEN '⚠️  数据不完整，建议执行 emergency_fix.sql'
        ELSE '✅ 数据库状态正常'
    END as '诊断结果',
    
    CASE 
        WHEN (SELECT COUNT(*) FROM t_user) = 0 THEN '立即执行修复脚本'
        ELSE '可以尝试启动后端服务'
    END as '建议操作';
