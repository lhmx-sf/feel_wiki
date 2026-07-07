package com.feelwiki.config;

import com.baomidou.mybatisplus.extension.plugins.MybatisPlusInterceptor;
import org.mybatis.spring.annotation.MapperScan;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * MyBatis-Plus 配置：插件 + Mapper 扫描
 * 3.5.9 起 PaginationInnerInterceptor 已移除，分页通过 MybatisPlusInterceptor 自动处理
 */
@Configuration
@MapperScan("com.feelwiki.mapper")
public class MybatisPlusConfig {

    @Bean
    public MybatisPlusInterceptor mybatisPlusInterceptor() {
        MybatisPlusInterceptor interceptor = new MybatisPlusInterceptor();
        return interceptor;
    }
}