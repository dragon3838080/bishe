package com.qf.controller;

import com.qf.entity.User;
import com.qf.entity.Space;
import com.qf.entity.enums.UserRole;
import com.qf.entity.enums.SpaceType;
import com.qf.entity.enums.SpaceStatus;
import com.qf.repository.UserRepository;
import com.qf.repository.SpaceRepository;
import cn.hutool.crypto.digest.DigestUtil;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

/**
 * 初始化控制器 - 用于初始化测试数据
 */
@Slf4j
@RestController
@RequestMapping("/api/init")
@CrossOrigin
public class InitController {

        @Autowired
        private UserRepository userRepository;

        /**
         * 初始化测试用户
         * 访问: http://localhost:8888/campus/v1/api/init/users
         */
        @GetMapping("/users")
        public Map<String, Object> initUsers() {
                Map<String, Object> result = new HashMap<>();

                try {
                        // MD5加密的123456
                        String password = DigestUtil.md5Hex("123456");
                        log.info("初始化用户，密码MD5: {}", password);

                        // 创建或更新admin用户
                        User admin = userRepository.findByUsername("admin").orElse(new User());
                        admin.setUsername("admin");
                        admin.setPassword(password);
                        admin.setRole(UserRole.ADMIN);
                        admin.setRealName("系统管理员");
                        admin.setEmail("admin@campus.edu");
                        admin.setCreditScore(100);
                        admin.setStatus(1);
                        userRepository.save(admin);

                        // 创建或更新student001用户
                        User student1 = userRepository.findByUsername("student001").orElse(new User());
                        student1.setUsername("student001");
                        student1.setPassword(password);
                        student1.setRole(UserRole.USER);
                        student1.setRealName("张三");
                        student1.setEmail("zhangsan@student.edu");
                        student1.setStudentId("2024001");
                        student1.setCreditScore(100);
                        student1.setStatus(1);
                        userRepository.save(student1);

                        // 创建或更新student002用户
                        User student2 = userRepository.findByUsername("student002").orElse(new User());
                        student2.setUsername("student002");
                        student2.setPassword(password);
                        student2.setRole(UserRole.USER);
                        student2.setRealName("李四");
                        student2.setEmail("lisi@student.edu");
                        student2.setStudentId("2024002");
                        student2.setCreditScore(100);
                        student2.setStatus(1);
                        userRepository.save(student2);

                        result.put("success", true);
                        result.put("message", "用户初始化成功！");
                        result.put("users", new String[][] {
                                        { "admin", "123456", "管理员" },
                                        { "student001", "123456", "学生" },
                                        { "student002", "123456", "学生" }
                        });

                        log.info("用户初始化成功");

                } catch (Exception e) {
                        log.error("用户初始化失败", e);
                        result.put("success", false);
                        result.put("message", "初始化失败: " + e.getMessage());
                }

                return result;
        }

        /**
         * 测试MD5加密
         */
        @GetMapping("/test-md5")
        public Map<String, String> testMd5(@RequestParam(defaultValue = "123456") String password) {
                Map<String, String> result = new HashMap<>();
                result.put("original", password);
                result.put("md5", DigestUtil.md5Hex(password));
                return result;
        }

        /**
         * 初始化空间数据
         * 访问: http://localhost:8888/campus/v1/api/init/spaces
         */
        @GetMapping("/spaces")
        public Map<String, Object> initSpaces() {
                Map<String, Object> result = new HashMap<>();

                try {
                        // 检查是否已有空间数据
                        long existingCount = spaceRepository.count();
                        if (existingCount > 0) {
                                result.put("success", false);
                                result.put("message", "空间数据已存在，共" + existingCount + "个空间");
                                return result;
                        }

                        // 创建教室
                        createSpace("教学楼A-101", "教学楼A栋1楼101室", SpaceType.CLASSROOM, 40,
                                        "多媒体教室，适合小班教学和研讨", "投影仪,音响,白板,空调");
                        createSpace("教学楼A-201", "教学楼A栋2楼201室", SpaceType.CLASSROOM, 60,
                                        "大型多媒体教室", "投影仪,音响,白板,空调,录播系统");
                        createSpace("教学楼B-105", "教学楼B栋1楼105室", SpaceType.CLASSROOM, 30,
                                        "小型教室，适合小组讨论", "白板,空调,桌椅");

                        // 创建会议室
                        createSpace("会议室C-301", "行政楼C栋3楼301室", SpaceType.MEETING_ROOM, 20,
                                        "中型会议室，配备完善的会议设施", "投影仪,音响,话筒,空调,茶水间");
                        createSpace("会议室C-302", "行政楼C栋3楼302室", SpaceType.MEETING_ROOM, 10,
                                        "小型会议室", "投影仪,白板,空调");

                        // 创建图书馆学习室
                        createSpace("图书馆研讨室1", "图书馆3楼研讨区", SpaceType.LIBRARY_STUDY_ROOM, 8,
                                        "安静的小组学习空间", "白板,插座,空调");
                        createSpace("图书馆研讨室2", "图书馆3楼研讨区", SpaceType.LIBRARY_STUDY_ROOM, 6,
                                        "安静的小组学习空间", "白板,插座,空调");

                        // 创建实验室
                        createSpace("计算机实验室1", "信息楼3楼", SpaceType.LAB, 30,
                                        "配备最新计算机设备的实验室", "30台电脑,投影仪,打印机,空调");
                        createSpace("物理实验室", "实验楼2楼", SpaceType.LAB, 25,
                                        "基础物理实验室", "实验设备,投影仪,空调");

                        // 创建体育场馆
                        createSpace("体育馆篮球场", "体育馆1楼", SpaceType.GYM, 100,
                                        "标准篮球场地", "篮球架,计分板,音响,更衣室");
                        createSpace("羽毛球场1号", "体育馆2楼", SpaceType.GYM, 4,
                                        "标准羽毛球场", "羽毛球网,计分板,更衣室");

                        long totalCreated = spaceRepository.count();
                        result.put("success", true);
                        result.put("message", "空间初始化成功！");
                        result.put("totalSpaces", totalCreated);

                        log.info("空间初始化成功，共创建{}个空间", totalCreated);

                } catch (Exception e) {
                        log.error("空间初始化失败", e);
                        result.put("success", false);
                        result.put("message", "初始化失败: " + e.getMessage());
                }

                return result;
        }

        private void createSpace(String name, String location, SpaceType type, int capacity,
                        String description, String equipment) {
                Space space = new Space();
                space.setName(name);
                space.setLocation(location);
                space.setType(type);
                space.setCapacity(capacity);
                space.setDescription(description);
                space.setEquipment(equipment);
                space.setStatus(SpaceStatus.AVAILABLE);
                space.setPricePerHour(new java.math.BigDecimal("0.00"));
                space.setAdvanceBookingDays(7);
                space.setMinBookingDuration(30);
                space.setMaxBookingDuration(480);
                space.setOpenTime(java.time.LocalTime.of(8, 0));
                space.setCloseTime(java.time.LocalTime.of(22, 0));
                spaceRepository.save(space);
        }

        @Autowired
        private SpaceRepository spaceRepository;
}
