-- ==================== FeelWiki 数据库初始化脚本 ====================
-- 字符集: utf8mb4  排序规则: utf8mb4_unicode_ci
-- 引擎: InnoDB  所有表带 created_at / updated_at

-- ==================== 用户表 ====================
CREATE TABLE IF NOT EXISTS `users` (
    `id`         BIGINT       NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    `username`   VARCHAR(32)  NOT NULL                COMMENT '用户名（登录用）',
    `password`   VARCHAR(255) NOT NULL                COMMENT '密码（BCrypt）',
    `nickname`   VARCHAR(32)  DEFAULT NULL             COMMENT '昵称',
    `email`      VARCHAR(64)  DEFAULT NULL             COMMENT '邮箱',
    `avatar`     VARCHAR(255) DEFAULT NULL             COMMENT '头像 OSS URL',
    `role`       TINYINT      NOT NULL DEFAULT 0       COMMENT '角色：0=普通用户 1=管理员',
    `status`     TINYINT      NOT NULL DEFAULT 1       COMMENT '状态：0=禁用 1=正常',
    `deleted`    TINYINT      NOT NULL DEFAULT 0       COMMENT '逻辑删除',
    `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- ==================== 站点配置表 ====================
CREATE TABLE IF NOT EXISTS `site_config` (
    `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '配置ID',
    `config_key`   VARCHAR(64)  NOT NULL                COMMENT '配置键',
    `config_value` TEXT                                    COMMENT '配置值',
    `description`  VARCHAR(255) DEFAULT NULL               COMMENT '配置说明',
    `created_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_config_key` (`config_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='站点配置表';

-- ==================== 首页区块表 ====================
CREATE TABLE IF NOT EXISTS `sections` (
    `id`         BIGINT       NOT NULL AUTO_INCREMENT COMMENT '区块ID',
    `title`      VARCHAR(64)  NOT NULL                COMMENT '区块标题',
    `type`       VARCHAR(32)  NOT NULL                COMMENT '区块类型: banner/news/activity/gallery/custom',
    `content`    TEXT                                    COMMENT '区块内容（Markdown）',
    `image_url`  VARCHAR(255) DEFAULT NULL               COMMENT '配图 OSS URL',
    `link_url`   VARCHAR(255) DEFAULT NULL               COMMENT '跳转链接',
    `sort_order` INT          NOT NULL DEFAULT 0       COMMENT '排序（升序）',
    `enabled`    TINYINT      NOT NULL DEFAULT 1       COMMENT '启用：0=禁用 1=启用',
    `deleted`    TINYINT      NOT NULL DEFAULT 0       COMMENT '逻辑删除',
    `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='首页区块表';

-- ==================== 新闻表 ====================
CREATE TABLE IF NOT EXISTS `news` (
    `id`         BIGINT       NOT NULL AUTO_INCREMENT COMMENT '新闻ID',
    `title`      VARCHAR(128) NOT NULL                COMMENT '标题',
    `summary`    VARCHAR(512) DEFAULT NULL               COMMENT '摘要',
    `content`    MEDIUMTEXT                              COMMENT '正文（Markdown）',
    `cover_url`  VARCHAR(255) DEFAULT NULL               COMMENT '封面图 OSS URL',
    `pinned`     TINYINT      NOT NULL DEFAULT 0       COMMENT '置顶：0=否 1=是',
    `status`     TINYINT      NOT NULL DEFAULT 1       COMMENT '状态：0=草稿 1=已发布',
    `deleted`    TINYINT      NOT NULL DEFAULT 0       COMMENT '逻辑删除',
    `created_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='新闻表';

-- ==================== 活动表 ====================
CREATE TABLE IF NOT EXISTS `activities` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '活动ID',
    `title`       VARCHAR(128) NOT NULL                COMMENT '标题',
    `summary`     VARCHAR(512) DEFAULT NULL               COMMENT '摘要',
    `content`     MEDIUMTEXT                              COMMENT '详情（Markdown）',
    `cover_url`   VARCHAR(255) DEFAULT NULL               COMMENT '封面图 OSS URL',
    `start_time`  DATETIME     DEFAULT NULL               COMMENT '开始时间',
    `end_time`    DATETIME     DEFAULT NULL               COMMENT '结束时间',
    `location`    VARCHAR(128) DEFAULT NULL               COMMENT '地点',
    `status`      TINYINT      NOT NULL DEFAULT 1       COMMENT '状态：0=草稿 1=已发布 2=已结束',
    `deleted`     TINYINT      NOT NULL DEFAULT 0       COMMENT '逻辑删除',
    `created_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='活动表';

-- ==================== 成员表（三级架构：届 → 部门 → 成员） ====================
CREATE TABLE IF NOT EXISTS `members` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '成员ID',
    `name`        VARCHAR(32)  NOT NULL                COMMENT '姓名',
    `avatar_url`  VARCHAR(255) DEFAULT NULL               COMMENT '头像 OSS URL',
    `generation`  INT          NOT NULL                COMMENT '届数（如 2024）',
    `department`  VARCHAR(32)  NOT NULL                COMMENT '部门',
    `roles`       VARCHAR(255) DEFAULT NULL               COMMENT '兼任角色（JSON 数组）',
    `description` VARCHAR(512) DEFAULT NULL               COMMENT '简介',
    `sort_order`  INT          NOT NULL DEFAULT 0       COMMENT '排序',
    `deleted`     TINYINT      NOT NULL DEFAULT 0       COMMENT '逻辑删除',
    `created_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_generation` (`generation`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='成员表';

-- ==================== 作品表（动漫推荐 + 画廓合并） ====================
CREATE TABLE IF NOT EXISTS `gallery` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '作品ID',
    `type`          VARCHAR(16)  NOT NULL                COMMENT '类型：anime=动漫推荐 artwork=画廓',
    `title`         VARCHAR(128) NOT NULL                COMMENT '标题',
    `author`        VARCHAR(32)  DEFAULT NULL               COMMENT '作者',
    `cover_url`     VARCHAR(255) DEFAULT NULL               COMMENT '封面/图片 OSS URL',
    `images`        JSON            DEFAULT NULL            COMMENT '多图（JSON 数组）',
    `description`   VARCHAR(512) DEFAULT NULL               COMMENT '简介',
    `content`       MEDIUMTEXT                              COMMENT '推荐理由/详情（Markdown）',
    `tags`          VARCHAR(255) DEFAULT NULL               COMMENT '标签（逗号分隔）',
    `submitter_id`  BIGINT       DEFAULT NULL               COMMENT '投稿用户ID',
    `status`        TINYINT      NOT NULL DEFAULT 0       COMMENT '状态：0=待审核 1=已通过 2=已驳回',
    `reject_reason` VARCHAR(255) DEFAULT NULL               COMMENT '驳回理由',
    `deleted`       TINYINT      NOT NULL DEFAULT 0       COMMENT '逻辑删除',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    KEY `idx_type_status` (`type`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='作品表';

-- ==================== 反馈/联系表 ====================
CREATE TABLE IF NOT EXISTS `contacts` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '反馈ID',
    `category`    VARCHAR(32)  NOT NULL                COMMENT '分类：feedback=反馈 cooperation=合作 other=其他',
    `name`        VARCHAR(32)  NOT NULL                COMMENT '联系人',
    `email`       VARCHAR(64)  NOT NULL                COMMENT '邮箱',
    `content`     TEXT         NOT NULL                COMMENT '内容',
    `reply`       TEXT            DEFAULT NULL            COMMENT '管理员回复',
    `status`      TINYINT      NOT NULL DEFAULT 0       COMMENT '状态：0=未读 1=已读 2=已回复 3=已归档',
    `user_id`     BIGINT       DEFAULT NULL               COMMENT '关联用户ID',
    `deleted`     TINYINT      NOT NULL DEFAULT 0       COMMENT '逻辑删除',
    `created_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at`  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='反馈与联系表';
