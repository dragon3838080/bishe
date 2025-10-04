package com.campus.reservation;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * 校园空间预约系统主应用类
 * 
 * @author Campus Team
 * @version 1.0.0
 */
@SpringBootApplication
@EnableCaching
@EnableScheduling
public class CampusReservationApplication {

    public static void main(String[] args) {
        SpringApplication.run(CampusReservationApplication.class, args);
        System.out.println("🏫 校园空间预约系统启动成功！");
        System.out.println("📱 支持平台：微信小程序、Android、iOS");
        System.out.println("🌐 API文档：http://localhost:8080/swagger-ui.html");
        System.out.println("💾 数据库：MySQL 8.0+");
        System.out.println("🚀 版本：v1.0.0");
    }
}
