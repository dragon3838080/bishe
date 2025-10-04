-- 修复数据库中的用户角色枚举值
-- 将数据库中不匹配的角色值修正为Java代码中定义的枚举值

USE campus_reservation;

-- 显示当前用户表中的角色分布
SELECT role, COUNT(*) as count 
FROM t_user 
GROUP BY role;

-- 将 TEACHER 角色更改为 ADMIN（因为Java枚举中有ADMIN但处理方式类似）
UPDATE t_user 
SET role = 'ADMIN' 
WHERE role = 'TEACHER';

-- 将 STUDENT 角色更改为 USER（因为Java枚举中有USER）
UPDATE t_user 
SET role = 'USER' 
WHERE role = 'STUDENT';

-- 确保所有角色值都是有效的
UPDATE t_user 
SET role = 'USER' 
WHERE role NOT IN ('ADMIN', 'USER');

-- 显示修复后的用户表中的角色分布
SELECT role, COUNT(*) as count 
FROM t_user 
GROUP BY role;
