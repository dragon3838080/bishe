-- 修复空间类型枚举值
USE campus_reservation;

-- 修改空间表的type字段，添加缺少的枚举值
ALTER TABLE t_space MODIFY COLUMN type ENUM(
    'CLASSROOM', 
    'MEETING_ROOM', 
    'LIBRARY_STUDY_ROOM', 
    'LAB', 
    'AUDITORIUM', 
    'GYM', 
    'MULTIMEDIA_ROOM', 
    'STUDY_ROOM', 
    'ART_STUDIO', 
    'STADIUM', 
    'OTHER'
) NOT NULL COMMENT '空间类型';

-- 查看修改后的表结构
DESCRIBE t_space;
