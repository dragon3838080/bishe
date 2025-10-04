-- 检查数据库状态的脚本
USE campus_reservation;

-- 检查空间表是否存在数据
SELECT COUNT(*) as space_count FROM t_space;

-- 查看所有空间
SELECT id, name, location, type, status FROM t_space;

-- 检查用户表
SELECT COUNT(*) as user_count FROM t_user;

-- 查看所有用户
SELECT id, username, real_name, role FROM t_user;