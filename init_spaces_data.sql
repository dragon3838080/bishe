-- 初始化空间数据
USE campus_reservation;

-- 清空现有空间数据
DELETE FROM t_space;

-- 插入测试空间数据
INSERT INTO t_space (name, location, type, capacity, description, equipment, status, price_per_hour) VALUES 
('测试教室A-101', '教学楼A栋1楼101室', 'MULTIMEDIA_ROOM', 40, '多媒体教室，适合小班教学和研讨', '投影仪,音响,白板,空调', 'AVAILABLE', 0.00),
('图书馆研讨室1', '图书馆3楼研讨区', 'STUDY_ROOM', 8, '安静的小组学习空间', '白板,插座,空调', 'AVAILABLE', 0.00),
('会议室B-203', '行政楼B栋2楼203室', 'MEETING_ROOM', 20, '中型会议室，配备完善的会议设施', '投影仪,音响,话筒,空调,茶水间', 'AVAILABLE', 0.00),
('计算机实验室', '信息楼3楼', 'LAB', 30, '配备最新计算机设备的实验室', '30台电脑,投影仪,打印机,空调', 'AVAILABLE', 0.00),
('艺术工作室1', '艺术楼2楼', 'ART_STUDIO', 15, '专业艺术创作空间', '画架,工作台,照明设备', 'AVAILABLE', 0.00);

-- 查询验证
SELECT COUNT(*) as '空间总数' FROM t_space;
SELECT id, name, location, type, status FROM t_space;