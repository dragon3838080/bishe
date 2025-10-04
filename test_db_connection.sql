-- 测试数据库连接和表结构
SHOW DATABASES LIKE 'campus_reservation';

USE campus_reservation;

-- 检查表是否存在
SHOW TABLES;

-- 检查空间表结构
DESCRIBE t_space;

-- 检查空间数据
SELECT COUNT(*) as '空间数量' FROM t_space;
SELECT * FROM t_space LIMIT 5;