-- =====================================================
-- 简化密码测试脚本
-- 验证明文密码是否正常工作
-- =====================================================

USE campus_reservation;

-- 查看当前用户数据
SELECT username, password, role, credit_score, real_name 
FROM t_user 
WHERE username IN ('admin', 'student001', 'student002', 'teacher001');

-- 测试密码验证（应该都是 123456）
SELECT 
    username,
    CASE WHEN password = '123456' THEN '密码正确' ELSE '密码错误' END as password_check
FROM t_user 
WHERE username IN ('admin', 'student001', 'student002', 'teacher001');
