package com.feelwiki;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cache.annotation.EnableCaching;

/**
 * FeelWiki 动漫社团 Wiki 系统启动类
 */
@SpringBootApplication
@EnableCaching  // 启用 Spring Cache 注解（@Cacheable / @CacheEvict）
public class FeelWikiApplication {

    public static void main(String[] args) {
        SpringApplication.run(FeelWikiApplication.class, args);
    }
}
