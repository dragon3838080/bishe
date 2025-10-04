-- =====================================================
-- 🎯 校园空间动态预约系统 - 终极数据库脚本
-- =====================================================
-- 版本: 1.0 Final
-- 创建时间: 2025-09-19
-- 功能: 完整的数据库重置 + 丰富测试数据
-- =====================================================

-- =====================================================
-- 第一步：清理现有数据
-- =====================================================
SET FOREIGN_KEY_CHECKS = 0;

-- 按依赖关系删除数据
DROP TABLE IF EXISTS t_reservation;
DROP TABLE IF EXISTS t_space;  
DROP TABLE IF EXISTS t_user;

-- =====================================================
-- 第二步：创建完整表结构
-- =====================================================

-- 用户表
CREATE TABLE `t_user` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` varchar(50) NOT NULL COMMENT '用户名',
  `password` varchar(100) NOT NULL COMMENT '密码',
  `role` enum('USER','ADMIN','TEACHER') NOT NULL DEFAULT 'USER' COMMENT '角色',
  `credit_score` int NOT NULL DEFAULT '100' COMMENT '信用分数',
  `real_name` varchar(50) DEFAULT NULL COMMENT '真实姓名',
  `email` varchar(100) DEFAULT NULL COMMENT '邮箱',
  `phone` varchar(20) DEFAULT NULL COMMENT '手机号',
  `student_id` varchar(20) DEFAULT NULL COMMENT '学号/工号',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态 1=正常 0=禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  KEY `idx_email` (`email`),
  KEY `idx_student_id` (`student_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 空间表
CREATE TABLE `t_space` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '空间ID',
  `name` varchar(100) NOT NULL COMMENT '空间名称',
  `location` varchar(200) NOT NULL COMMENT '位置',
  `type` enum('MEETING_ROOM','STUDY_ROOM','MULTIMEDIA_ROOM','STADIUM','LAB','GYM','LIBRARY_STUDY_ROOM') NOT NULL COMMENT '空间类型',
  `capacity` int NOT NULL COMMENT '容量',
  `description` text COMMENT '描述',
  `equipment` text COMMENT '设备清单',
  `status` enum('AVAILABLE','MAINTENANCE','UNAVAILABLE') NOT NULL DEFAULT 'AVAILABLE' COMMENT '状态',
  `hourly_rate` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT '每小时费用',
  `rules` text COMMENT '使用规则',
  `min_booking_duration` int NOT NULL DEFAULT '30' COMMENT '最小预约时长(分钟)',
  `max_booking_duration` int NOT NULL DEFAULT '240' COMMENT '最大预约时长(分钟)',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_name` (`name`),
  KEY `idx_type` (`type`),
  KEY `idx_status` (`status`),
  KEY `idx_location` (`location`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='空间表';

-- 预约表
CREATE TABLE `t_reservation` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '预约ID',
  `user_id` bigint NOT NULL COMMENT '用户ID',
  `space_id` bigint NOT NULL COMMENT '空间ID',
  `start_time` datetime NOT NULL COMMENT '开始时间',
  `end_time` datetime NOT NULL COMMENT '结束时间',
  `purpose` varchar(200) DEFAULT NULL COMMENT '使用目的',
  `participants_count` int NOT NULL DEFAULT '1' COMMENT '参与人数',
  `status` enum('PENDING','ACTIVE','COMPLETED','CANCELLED','OVERDUE') NOT NULL DEFAULT 'PENDING' COMMENT '状态',
  `total_fee` decimal(10,2) NOT NULL DEFAULT '0.00' COMMENT '总费用',
  `check_in_time` datetime DEFAULT NULL COMMENT '签到时间',
  `check_out_time` datetime DEFAULT NULL COMMENT '签退时间',
  `remark` varchar(500) DEFAULT NULL COMMENT '备注',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_space_id` (`space_id`),
  KEY `idx_start_time` (`start_time`),
  KEY `idx_status` (`status`),
  KEY `idx_created_time` (`created_time`),
  CONSTRAINT `fk_reservation_user` FOREIGN KEY (`user_id`) REFERENCES `t_user` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reservation_space` FOREIGN KEY (`space_id`) REFERENCES `t_space` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='预约表';

SET FOREIGN_KEY_CHECKS = 1;

-- =====================================================
-- 第三步：插入用户数据
-- =====================================================

INSERT INTO `t_user` (`username`, `password`, `role`, `credit_score`, `real_name`, `email`, `phone`, `student_id`, `status`) VALUES
-- 管理员账号
('admin', '123456', 'ADMIN', 100, '系统管理员', 'admin@campus.edu', '13800138000', 'ADMIN001', 1),
('superadmin', '123456', 'ADMIN', 100, '超级管理员', 'superadmin@campus.edu', '13800138999', 'SUPER001', 1),

-- 教师账号  
('teacher001', '123456', 'TEACHER', 100, '张教授', 'zhang.prof@campus.edu', '13800138001', 'T2024001', 1),
('teacher002', '123456', 'TEACHER', 100, '李老师', 'li.teacher@campus.edu', '13800138002', 'T2024002', 1),
('teacher003', '123456', 'TEACHER', 100, '王副教授', 'wang.assoc@campus.edu', '13800138003', 'T2024003', 1),

-- 学生账号
('student001', '123456', 'USER', 100, '张三', 'zhang.san@student.edu', '13800138101', '2024001', 1),
('student002', '123456', 'USER', 100, '李四', 'li.si@student.edu', '13800138102', '2024002', 1),
('student003', '123456', 'USER', 100, '王五', 'wang.wu@student.edu', '13800138103', '2024003', 1),
('student004', '123456', 'USER', 95, '赵六', 'zhao.liu@student.edu', '13800138104', '2024004', 1),
('student005', '123456', 'USER', 98, '钱七', 'qian.qi@student.edu', '13800138105', '2024005', 1),
('student006', '123456', 'USER', 100, '孙八', 'sun.ba@student.edu', '13800138106', '2024006', 1),
('student007', '123456', 'USER', 92, '周九', 'zhou.jiu@student.edu', '13800138107', '2024007', 1),
('student008', '123456', 'USER', 100, '吴十', 'wu.shi@student.edu', '13800138108', '2024008', 1);

-- =====================================================
-- 第四步：插入空间数据
-- =====================================================

INSERT INTO `t_space` (`name`, `location`, `type`, `capacity`, `description`, `equipment`, `status`, `hourly_rate`, `rules`, `min_booking_duration`, `max_booking_duration`, `open_time`, `close_time`) VALUES

-- 📚 学习室系列 (8个)
('图书馆自习室A01', '图书馆1楼A区01号', 'STUDY_ROOM', 1, '安静的个人学习座位，24小时开放', '台灯,插座,储物柜,USB充电口', 'AVAILABLE', 0.00, '保持绝对安静，禁止交谈，禁止饮食', 60, 480, '08:00:00', '22:00:00'),
('图书馆自习室A02', '图书馆1楼A区02号', 'STUDY_ROOM', 1, '安静的个人学习座位，配备高速网络', '台灯,插座,储物柜,网络,USB充电口', 'AVAILABLE', 0.00, '保持绝对安静，禁止交谈，禁止饮食', 60, 480),
('图书馆自习室B01', '图书馆2楼B区01号', 'LIBRARY_STUDY_ROOM', 1, '图书馆专用学习座位，环境优雅', '台灯,插座,储物柜,网络,书架', 'AVAILABLE', 0.00, '保持绝对安静，禁止交谈，可携带图书', 60, 480),
('图书馆自习室B02', '图书馆2楼B区02号', 'LIBRARY_STUDY_ROOM', 1, '图书馆专用学习座位，靠窗采光好', '台灯,插座,储物柜,网络,书架', 'AVAILABLE', 0.00, '保持绝对安静，禁止交谈，可携带图书', 60, 480),
('小组学习室301', '图书馆3楼301室', 'STUDY_ROOM', 6, '小组讨论学习室，允许小声讨论', '白板,桌椅,插座,网络,投影仪', 'AVAILABLE', 0.00, '小声讨论，爱护设备，使用后清理', 60, 240),
('小组学习室302', '图书馆3楼302室', 'STUDY_ROOM', 8, '中型小组学习室，设备齐全', '白板,桌椅,插座,网络,投影仪,音响', 'AVAILABLE', 0.00, '小声讨论，爱护设备，使用后清理', 60, 240),
('研究生学习室401', '图书馆4楼401室', 'STUDY_ROOM', 4, '研究生专用学习室，安静舒适', '白板,桌椅,插座,网络,书架,咖啡机', 'AVAILABLE', 0.00, '研究生专用，保持安静，可小声讨论', 60, 360),
('博士生研讨室501', '图书馆5楼501室', 'STUDY_ROOM', 10, '博士生学术研讨室，高端配置', '智能白板,会议桌,插座,网络,投影仪,音响,咖啡机', 'AVAILABLE', 0.00, '博士生专用，学术讨论，爱护设备', 90, 360),

-- 🏢 会议室系列 (6个)
('会议室A101', '教学楼A栋1楼101室', 'MEETING_ROOM', 10, '小型会议室，适合团队讨论和项目会议', '投影仪,白板,空调,桌椅,网络,音响', 'AVAILABLE', 0.00, '请保持安静，爱护设备，使用后请清理', 30, 240),
('会议室A201', '教学楼A栋2楼201室', 'MEETING_ROOM', 15, '中型会议室，适合部门会议', '投影仪,智能白板,空调,桌椅,网络,音响,话筒', 'AVAILABLE', 0.00, '请保持安静，爱护设备，使用后请清理', 60, 360),
('会议室B205', '教学楼B栋2楼205室', 'MEETING_ROOM', 20, '大型会议室，适合重要会议和培训', '投影仪,智能白板,空调,桌椅,网络,音响,话筒,摄像头', 'AVAILABLE', 0.00, '重要会议专用，爱护设备，使用后清理', 60, 480),
('圆桌会议室C301', '教学楼C栋3楼301室', 'MEETING_ROOM', 12, '圆桌会议室，促进平等讨论', '圆桌,投影仪,白板,空调,网络,音响', 'AVAILABLE', 0.00, '平等讨论，互相尊重，爱护设备', 60, 300),
('视频会议室D401', '教学楼D栋4楼401室', 'MEETING_ROOM', 8, '专业视频会议室，支持远程会议', '高清摄像头,麦克风阵列,大屏显示器,空调,网络', 'AVAILABLE', 0.00, '视频会议专用，测试设备后使用', 60, 240),
('董事会议室E501', '行政楼E栋5楼501室', 'MEETING_ROOM', 25, '高级会议室，适合重要决策会议', '实木会议桌,真皮座椅,投影仪,智能白板,空调,音响,茶水间', 'AVAILABLE', 0.00, '高级会议专用，严格按规定使用', 90, 480),

-- 🖥️ 多媒体教室系列 (4个)
('多媒体教室C201', '教学楼C栋2楼201室', 'MULTIMEDIA_ROOM', 60, '大型多媒体教学教室，设备齐全', '投影仪,音响,电脑,网络,空调,麦克风,摄像头', 'AVAILABLE', 0.00, '爱护设备，禁止饮食，使用后关闭设备', 90, 360),
('多媒体教室D105', '教学楼D栋1楼105室', 'MULTIMEDIA_ROOM', 40, '中型多媒体教室，适合小班教学', '投影仪,音响,电脑,网络,空调,麦克风', 'AVAILABLE', 0.00, '爱护设备，禁止饮食，使用后关闭设备', 90, 360),
('智慧教室F301', '信息楼F栋3楼301室', 'MULTIMEDIA_ROOM', 80, '智慧教室，配备最新教学设备', '智能投影,交互白板,平板电脑,网络,空调,录播系统', 'AVAILABLE', 0.00, '高端设备，专业使用，严格管理', 90, 360),
('录播教室G201', '媒体楼G栋2楼201室', 'MULTIMEDIA_ROOM', 30, '专业录播教室，支持课程录制', '专业摄像设备,录音设备,灯光系统,投影仪,网络', 'AVAILABLE', 0.00, '录播专用，需要培训后使用', 120, 480),

-- 🏃 体育场馆系列 (6个)
('篮球场1号', '体育馆1楼西区', 'STADIUM', 20, '标准篮球场，室内场地，全天候使用', '篮球架,计分板,更衣室,淋浴间,储物柜', 'AVAILABLE', 0.00, '穿运动鞋，注意安全，禁止吸烟，爱护设备', 60, 180),
('篮球场2号', '体育馆1楼东区', 'STADIUM', 20, '标准篮球场，室内场地，灯光充足', '篮球架,计分板,更衣室,淋浴间,储物柜,音响', 'AVAILABLE', 0.00, '穿运动鞋，注意安全，禁止吸烟，爱护设备', 60, 180),
('羽毛球场1号', '体育馆2楼A区', 'STADIUM', 4, '标准羽毛球场，专业地胶', '羽毛球网,计分板,更衣室,储物柜', 'AVAILABLE', 0.00, '穿运动鞋，注意安全，自备球拍和球', 60, 120),
('羽毛球场2号', '体育馆2楼B区', 'STADIUM', 4, '标准羽毛球场，采光良好', '羽毛球网,计分板,更衣室,储物柜,音响', 'AVAILABLE', 0.00, '穿运动鞋，注意安全，自备球拍和球', 60, 120),
('乒乓球室', '体育馆3楼', 'STADIUM', 12, '乒乓球训练室，6张球台', '乒乓球台,球网,更衣室,储物柜,空调', 'AVAILABLE', 0.00, '穿运动鞋，自备球拍，爱护球台', 60, 120),
('健身房', '体育馆地下1楼', 'GYM', 30, '现代化健身房，器械齐全', '跑步机,力量器械,自由重量,更衣室,淋浴间,储物柜,空调', 'AVAILABLE', 0.00, '穿运动装，注意安全，器械使用后归位', 60, 180),

-- 🔬 实验室系列 (4个)
('计算机实验室A', '实验楼1楼A区', 'LAB', 30, '计算机编程实验室，配备高性能电脑', '高性能电脑,双显示器,网络,投影仪,空调,打印机', 'AVAILABLE', 0.00, '爱护设备，禁止安装软件，禁止饮食，数据需备份', 90, 240),
('计算机实验室B', '实验楼1楼B区', 'LAB', 25, '软件开发实验室，专业开发环境', '工作站,多显示器,网络,服务器,投影仪,空调', 'AVAILABLE', 0.00, '专业开发，爱护设备，项目需备份', 90, 240),
('物理实验室', '实验楼2楼A区', 'LAB', 20, '基础物理实验室，设备齐全安全', '实验台,物理仪器,通风设备,安全设备,储物柜', 'AVAILABLE', 0.00, '严格按照实验规程操作，注意安全，穿实验服', 120, 240),
('化学实验室', '实验楼2楼B区', 'LAB', 18, '化学实验室，安全防护完善', '实验台,通风橱,化学仪器,安全设备,洗眼器,储物柜', 'AVAILABLE', 0.00, '严格安全规程，穿防护服，禁止单独操作', 120, 240);

-- =====================================================
-- 第五步：插入预约数据 (丰富的测试数据)
-- =====================================================

INSERT INTO `t_reservation` (`user_id`, `space_id`, `start_time`, `end_time`, `purpose`, `participants_count`, `status`, `total_fee`, `remark`) VALUES

-- 今天的预约 (PENDING状态)
(6, 1, DATE_ADD(NOW(), INTERVAL 1 HOUR), DATE_ADD(NOW(), INTERVAL 3 HOUR), '期末复习', 1, 'PENDING', 0.00, '准备数学期末考试'),
(7, 9, DATE_ADD(NOW(), INTERVAL 2 HOUR), DATE_ADD(NOW(), INTERVAL 4 HOUR), '项目讨论', 8, 'PENDING', 0.00, '软件工程项目小组讨论'),
(8, 19, DATE_ADD(NOW(), INTERVAL 3 HOUR), DATE_ADD(NOW(), INTERVAL 4 HOUR), '篮球训练', 15, 'PENDING', 0.00, '班级篮球队训练'),
(9, 3, DATE_ADD(NOW(), INTERVAL 4 HOUR), DATE_ADD(NOW(), INTERVAL 6 HOUR), '学术研究', 1, 'PENDING', 0.00, '毕业论文写作'),

-- 明天的预约
(10, 11, DATE_ADD(NOW(), INTERVAL 1 DAY), DATE_ADD(NOW(), INTERVAL 1 DAY) + INTERVAL 2 HOUR, '部门会议', 12, 'PENDING', 0.00, '月度工作总结会议'),
(3, 15, DATE_ADD(NOW(), INTERVAL 1 DAY) + INTERVAL 2 HOUR, DATE_ADD(NOW(), INTERVAL 1 DAY) + INTERVAL 4 HOUR, '课程录制', 1, 'PENDING', 0.00, '在线课程视频录制'),
(6, 25, DATE_ADD(NOW(), INTERVAL 1 DAY) + INTERVAL 3 HOUR, DATE_ADD(NOW(), INTERVAL 1 DAY) + INTERVAL 5 HOUR, '编程实验', 1, 'PENDING', 0.00, 'Java编程作业'),
(7, 21, DATE_ADD(NOW(), INTERVAL 1 DAY) + INTERVAL 4 HOUR, DATE_ADD(NOW(), INTERVAL 1 DAY) + INTERVAL 5 HOUR, '羽毛球', 4, 'PENDING', 0.00, '室友一起打羽毛球'),

-- 后天的预约
(8, 5, DATE_ADD(NOW(), INTERVAL 2 DAY), DATE_ADD(NOW(), INTERVAL 2 DAY) + INTERVAL 3 HOUR, '小组学习', 6, 'PENDING', 0.00, '高等数学习题讨论'),
(9, 17, DATE_ADD(NOW(), INTERVAL 2 DAY) + INTERVAL 1 HOUR, DATE_ADD(NOW(), INTERVAL 2 DAY) + INTERVAL 3 HOUR, '课程展示', 35, 'PENDING', 0.00, '期末课程设计展示'),
(10, 24, DATE_ADD(NOW(), INTERVAL 2 DAY) + INTERVAL 2 HOUR, DATE_ADD(NOW(), INTERVAL 2 DAY) + INTERVAL 4 HOUR, '健身锻炼', 1, 'PENDING', 0.00, '个人健身训练'),

-- 历史预约 (已完成)
(6, 2, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY) + INTERVAL 2 HOUR, '复习功课', 1, 'COMPLETED', 0.00, '英语复习'),
(7, 10, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY) + INTERVAL 1 HOUR, '小组讨论', 5, 'COMPLETED', 0.00, '项目进度讨论'),
(8, 20, DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY) + INTERVAL 1 HOUR, '篮球比赛', 20, 'COMPLETED', 0.00, '院系篮球友谊赛'),

-- 已取消的预约
(9, 12, DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY) + INTERVAL 2 HOUR, '临时会议', 10, 'CANCELLED', 0.00, '因故取消'),
(10, 6, DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY) + INTERVAL 3 HOUR, '学术讨论', 4, 'CANCELLED', 0.00, '导师临时有事');

-- =====================================================
-- 第六步：数据验证和统计
-- =====================================================

-- 验证数据插入结果
SELECT '🎉 数据库初始化完成！' as message;
SELECT '===========================================' as divider;

SELECT '👥 用户统计：' as info;
SELECT 
    role as '角色',
    COUNT(*) as '数量',
    GROUP_CONCAT(username ORDER BY username SEPARATOR ', ') as '用户名列表'
FROM t_user 
GROUP BY role 
ORDER BY 
    CASE role 
        WHEN 'ADMIN' THEN 1 
        WHEN 'TEACHER' THEN 2 
        WHEN 'USER' THEN 3 
    END;

SELECT '🏢 空间统计：' as info;
SELECT 
    type as '空间类型',
    COUNT(*) as '数量',
    GROUP_CONCAT(name ORDER BY name SEPARATOR ', ') as '空间列表'
FROM t_space 
GROUP BY type 
ORDER BY COUNT(*) DESC;

SELECT '📅 预约统计：' as info;
SELECT 
    status as '预约状态',
    COUNT(*) as '数量',
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM t_reservation), 1) as '占比%'
FROM t_reservation 
GROUP BY status 
ORDER BY COUNT(*) DESC;

SELECT '📊 总体数据统计：' as info;
SELECT 
    (SELECT COUNT(*) FROM t_user) as '用户总数',
    (SELECT COUNT(*) FROM t_space) as '空间总数',
    (SELECT COUNT(*) FROM t_reservation) as '预约总数',
    (SELECT COUNT(*) FROM t_reservation WHERE status = 'PENDING') as '待处理预约',
    (SELECT COUNT(*) FROM t_space WHERE status = 'AVAILABLE') as '可用空间';

SELECT '✅ 数据库初始化成功！可以开始测试了！' as final_message;
SELECT '🚀 建议测试顺序：' as test_guide;
SELECT '1️⃣ 登录测试 (admin/123456)' as step1;
SELECT '2️⃣ 空间列表 (应显示28个空间)' as step2;
SELECT '3️⃣ 创建预约测试' as step3;
SELECT '4️⃣ QR码生成测试' as step4;
