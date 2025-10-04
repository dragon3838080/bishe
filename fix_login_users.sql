-- 修复用户登录问题
-- MD5('123456') = 'e10adc3949ba59abbe56e057f20f883e'

USE campus_reservation;

-- 更新现有用户的密码为MD5加密的123456
UPDATE t_user 
SET password = 'e10adc3949ba59abbe56e057f20f883e' 
WHERE username IN ('admin', 'student001', 'student002');

-- 如果没有admin用户，则插入一个
INSERT INTO t_user (username, password, role, credit_score, real_name, email, status) 
SELECT 'admin', 'e10adc3949ba59abbe56e057f20f883e', 'ADMIN', 100, '系统管理员', 'admin@campus.edu', 1
WHERE NOT EXISTS (SELECT 1 FROM t_user WHERE username = 'admin');

-- 如果没有测试学生用户，则插入
INSERT INTO t_user (username, password, role, credit_score, real_name, email, student_id, status) 
SELECT 'student001', 'e10adc3949ba59abbe56e057f20f883e', 'USER', 100, '张三', 'zhangsan@student.edu', '2024001', 1
WHERE NOT EXISTS (SELECT 1 FROM t_user WHERE username = 'student001');

-- 验证用户数据
SELECT id, username, role, real_name, status, credit_score 
FROM t_user 
WHERE username IN ('admin', 'student001', 'student002');

-- 显示结果
SELECT '✅ 用户密码已更新为123456（MD5加密）' AS message;
SELECT '可以使用以下账号登录：' AS info;
SELECT username AS '用户名', '123456' AS '密码', role AS '角色' 
FROM t_user 
WHERE username IN ('admin', 'student001', 'student002');
