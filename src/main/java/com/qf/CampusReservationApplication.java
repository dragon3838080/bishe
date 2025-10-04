package com.qf;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.boot.autoconfigure.domain.EntityScan;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * 校园空间动态预约系统启动类
 * Campus Space Dynamic Reservation System
 */
@SpringBootApplication
@ComponentScan(basePackages = "com.qf.*")
@MapperScan({ "com.qf.dao" })
@EnableScheduling
public class CampusReservationApplication {

    public static void main(String[] args) {
        System.out.println("=== 校园空间动态预约系统启动中... ===");
        SpringApplication.run(CampusReservationApplication.class, args);
        System.out.println("=== 校园空间动态预约系统启动完成! ===");
        System.out.println("=== 访问地址: http://localhost:8888/campus/v1 ===");
    }
}