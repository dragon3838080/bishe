-- 快速执行数据库更新脚本
USE campus_reservation;

-- 清理现有用户数据
DELETE FROM t_user WHERE username IN ('admin', 'student001', 'student002', 'teacher001');

-- 插入测试用户（密码统一为 123456）
INSERT INTO t_user (username, password, role, credit_score, real_name, email, phone, student_id, status) VALUES 
('admin', '123456', 'ADMIN', 100, '系统管理员', 'admin@campus.edu', '13800138000', 'ADMIN001', 1),
('student001', '123456', 'USER', 100, '张三', 'zhang.san@student.edu', '13800138001', '2024001', 1),
('student002', '123456', 'USER', 100, '李四', 'li.si@student.edu', '13800138002', '2024002', 1),
('teacher001', '123456', 'TEACHER', 100, '王老师', 'wang.teacher@campus.edu', '13800138003', 'T2024001', 1);

-- 验证插入结果
SELECT username, password, role, real_name FROM t_user WHERE username IN ('admin', 'student001', 'student002', 'teacher001');
