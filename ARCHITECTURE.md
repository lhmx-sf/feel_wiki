# 动漫社团 Wiki 系统 — 架构设计方案

## 一、项目概述

从零搭建一个**动漫社团 Wiki 网站**，前后端分离架构。

| 端               | 用户                 | 功能                                                        |
| ---------------- | -------------------- | ----------------------------------------------------------- |
| **前台**（6 页） | 访客 / 注册用户      | 单页滚动首页 + 新闻/活动/成员/作品/反馈；注册用户可投稿作品 |
| **后台**（9 页） | 仅高层管理（role=1） | 管理网站所有内容 + 用户权限 + 审核用户投稿                  |

**首页设计参考**：明日方舟官网（ak.hypergryph.com）单页滚动风格，每个区块独立可编辑。

---

## 二、技术栈

| 层级     | 选型                     | 说明                                 |
| -------- | ------------------------ | ------------------------------------ |
| 后端框架 | SpringBoot 3.x + Java 21 | RESTful API                          |
| ORM      | MyBatis-Plus             | CRUD 简化 + 分页插件                 |
| 数据库   | MySQL 8.0                | 主存储                               |
| 缓存     | Redis 7                  | Spring Cache 注解式缓存 + JWT 黑名单 |
| 对象存储 | 阿里云 OSS               | 图片/视频云端存储 + CDN 加速         |
| 认证     | Spring Security + JWT    | 无状态认证，role 区分用户/管理员     |
| API 文档 | Knife4j (Swagger)        | 自动生成                             |
| 前端框架 | Vue 3 + Vite             | Composition API                      |
| UI 库    | Element Plus             | 后台；前台按需引入                   |
| 状态管理 | Pinia                    |                                      |
| HTTP     | Axios                    | 拦截器自动注入 token                 |
| Markdown | cherry-markdown          | 区块内容编辑器 + 前台渲染            |
| 部署     | Docker Compose           | Nginx + Java + MySQL + Redis         |

---

## 三、项目结构

```
feel_wiki/
├── frontend/                          # Vue 3 前端
│   ├── src/
│   │   ├── views/
│   │   │   ├── public/                # 前台 6 页
│   │   │   │   ├── HomePage.vue       # 首页（单页滚动，多区块）
│   │   │   │   ├── NewsPage.vue       # 新闻列表 + 弹窗详情
│   │   │   │   ├── ActivityPage.vue   # 活动列表 + 弹窗详情
│   │   │   │   ├── MemberPage.vue     # 成员展示（当前届/历史届 Tab）
│   │   │   │   ├── GalleryPage.vue    # 作品展示（动漫推荐+画廊 Tab）
│   │   │   │   └── ContactPage.vue    # 反馈 & 合作联系
│   │   │   └── admin/                 # 后台 9 页
│   │   │       ├── Dashboard.vue      # 仪表盘
│   │   │       ├── SectionManager.vue # 首页区块管理
│   │   │       ├── NewsManager.vue    # 新闻管理
│   │   │       ├── ActivityManager.vue# 活动管理
│   │   │       ├── MemberManager.vue  # 成员管理（三层架构+换届）
│   │   │       ├── GalleryManager.vue # 作品管理（动漫+画廊合并）
│   │   │       ├── ContactManager.vue # 反馈管理（查看/回复/归档）
│   │   │       ├── UserManager.vue    # 用户管理（角色/禁用）
│   │   │       └── SiteConfig.vue     # 站点配置
│   │   ├── router/index.ts
│   │   ├── stores/                    # Pinia
│   │   ├── api/                       # Axios 封装 + API 模块
│   │   ├── components/                # 公共组件（弹窗/灯箱/导航栏）
│   │   └── utils/
│   └── vite.config.ts
├── backend/                           # SpringBoot 后端
│   ├── src/main/java/com/feelwiki/
│   │   ├── controller/
│   │   │   ├── public/                # 公开接口
│   │   │   ├── user/                  # 注册用户接口
│   │   │   └── admin/                 # 管理接口（需 JWT + role=1）
│   │   ├── service/                   # 业务逻辑 + 缓存注解
│   │   ├── mapper/                    # MyBatis-Plus Mapper
│   │   ├── entity/                    # 数据库实体
│   │   ├── dto/                       # 请求/响应 DTO
│   │   ├── config/                    # Security / CORS / MyBatis / Redis
│   │   ├── security/                  # JWT Filter + 工具类
│   │   └── common/                    # Result / 异常处理 / 分页
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   └── db/migration/              # SQL 初始化脚本
│   └── pom.xml
├── docker-compose.yml
└── docs/
```

---

## 四、数据库设计（10 张表）

### 4.1 users — 网站用户

| 字段                    | 类型               | 说明                                |
| ----------------------- | ------------------ | ----------------------------------- |
| id                      | BIGINT PK          | 自增                                |
| username                | VARCHAR(50) UNIQUE | 登录名                              |
| password                | VARCHAR(255)       | BCrypt 加密                         |
| nickname                | VARCHAR(50)        | 显示昵称                            |
| email                   | VARCHAR(200)       | 邮箱                                |
| avatar                  | VARCHAR(500)       | 头像 URL（OSS）                     |
| role                    | TINYINT            | 0=普通用户 1=高层管理（可进后台）   |
| member_id               | BIGINT             | 关联 members.id（绑定社团成员身份） |
| status                  | TINYINT            | 0=禁用 1=正常                       |
| last_login              | DATETIME           | 最后登录时间                        |
| created_at / updated_at | DATETIME           |                                     |

> 任何人都可注册，但 role=1 才可进后台。后台权限由管理员在后台授予。

### 4.2 sections — 首页区块

首页单页滚动，每个区块（Hero / 关于我们 / 社团历史 等）是一条记录，前台按 `order_num` 渲染。

| 字段                    | 类型               | 说明                                   |
| ----------------------- | ------------------ | -------------------------------------- |
| id                      | BIGINT PK          | 自增                                   |
| section_key             | VARCHAR(50) UNIQUE | 标识：hero / about / history / join_us |
| title                   | VARCHAR(200)       | 区块标题                               |
| content                 | LONGTEXT           | Markdown/HTML 内容                     |
| background              | VARCHAR(500)       | 背景图 URL（OSS）                      |
| status                  | TINYINT            | 0=隐藏 1=显示                          |
| order_num               | INT                | 排列顺序                               |
| created_at / updated_at | DATETIME           |                                        |

### 4.3 section_revisions — 区块版本历史

| 字段       | 类型         | 说明               |
| ---------- | ------------ | ------------------ |
| id         | BIGINT PK    | 自增               |
| section_id | BIGINT FK    | 关联 sections.id   |
| content    | LONGTEXT     | 历史版本内容       |
| commit_msg | VARCHAR(500) | 修改说明           |
| created_by | BIGINT       | 修改人（users.id） |
| created_at | DATETIME     |                    |

### 4.4 news — 新闻公告

| 字段                    | 类型         | 说明            |
| ----------------------- | ------------ | --------------- |
| id                      | BIGINT PK    | 自增            |
| title                   | VARCHAR(200) |                 |
| summary                 | VARCHAR(500) | 摘要            |
| content                 | LONGTEXT     | 正文            |
| cover_image             | VARCHAR(500) | 封面图（OSS）   |
| is_pinned               | TINYINT      | 置顶            |
| status                  | TINYINT      | 0=草稿 1=已发布 |
| published_at            | DATETIME     | 发布时间        |
| created_at / updated_at | DATETIME     |                 |

### 4.5 activities — 活动/漫展

| 字段                    | 类型         | 说明                              |
| ----------------------- | ------------ | --------------------------------- |
| id                      | BIGINT PK    | 自增                              |
| title                   | VARCHAR(200) |                                   |
| description             | LONGTEXT     | 活动介绍                          |
| cover_image             | VARCHAR(500) | 封面图（OSS）                     |
| location                | VARCHAR(300) | 地点                              |
| start_time              | DATETIME     | 开始时间                          |
| end_time                | DATETIME     | 结束时间                          |
| status                  | TINYINT      | 0=草稿 1=报名中 2=进行中 3=已结束 |
| created_at / updated_at | DATETIME     |                                   |

### 4.6 anime — 动漫作品推荐

> 前台与 gallery 合并在一个"作品展示"页，Tab 切换。共用 `/api/public/gallery?type=anime` 查询。
> 注册用户可投稿推荐，管理员审核通过后公开显示。

| 字段                    | 类型          | 说明                                    |
| ----------------------- | ------------- | --------------------------------------- |
| id                      | BIGINT PK     | 自增                                    |
| title                   | VARCHAR(200)  | 作品名称                                |
| original_title          | VARCHAR(200)  | 原名（日文）                            |
| cover_image             | VARCHAR(500)  | 封面图（OSS）                           |
| anime_type              | VARCHAR(50)   | TV动画 / 剧场版 / OVA / WEB             |
| genre                   | VARCHAR(200)  | 标签（逗号分隔）                        |
| rating                  | DECIMAL(2,1)  | 社团评分 0~10                           |
| summary                 | VARCHAR(1000) | 简介                                    |
| review                  | LONGTEXT      | 社团推荐语（Markdown）                  |
| submitter_id            | BIGINT        | 提交者（users.id，管理员自填则为 NULL） |
| status                  | TINYINT       | 0=待审核 1=已发布 2=已驳回              |
| reject_reason           | VARCHAR(500)  | 驳回理由                                |
| order_num               | INT           | 排序                                    |
| created_at / updated_at | DATETIME      |                                         |

### 4.7 gallery — 社团作品

> 注册用户可投稿，管理员审核通过后公开显示。

| 字段                    | 类型          | 说明                                    |
| ----------------------- | ------------- | --------------------------------------- |
| id                      | BIGINT PK     | 自增                                    |
| title                   | VARCHAR(200)  | 作品标题                                |
| author                  | VARCHAR(50)   | 作者名                                  |
| cover_image             | VARCHAR(500)  | 缩略图（OSS）                           |
| category                | VARCHAR(50)   | 插画 / COS / 视频 / 同人 / 摄影         |
| description             | VARCHAR(1000) | 作品说明                                |
| images                  | TEXT          | 图片 URL 列表（JSON 数组，OSS）         |
| video_url               | VARCHAR(500)  | 视频链接（可选）                        |
| submitter_id            | BIGINT        | 提交者（users.id，管理员自填则为 NULL） |
| status                  | TINYINT       | 0=待审核 1=已发布 2=已驳回              |
| reject_reason           | VARCHAR(500)  | 驳回理由                                |
| is_featured             | TINYINT       | 是否精选（首页展示）                    |
| created_at / updated_at | DATETIME      |                                         |

### 4.8 members — 社团成员

**组织架构：**

```
高层管理层 (tier=1) —— 决策层
  社长×1  副社长×2  秘书×1  团支书×1  财务×1  宣传×1
      ↓ 管理
各部门部长 (tier=2) —— 执行层，不参与管理决策
  COS部  绘画部  WOTA艺部（火龙界隈） 道具部  轻音部
  TCG部  文学部  宅舞部              武打部
      ↓
普通社员 (tier=3) —— 成员层
```

| 字段                    | 类型         | 说明                         |
| ----------------------- | ------------ | ---------------------------- |
| id                      | BIGINT PK    | 自增                         |
| name                    | VARCHAR(50)  | 姓名/昵称                    |
| avatar                  | VARCHAR(500) | 头像 URL（OSS）              |
| tier                    | TINYINT      | 1=高层管理 2=部长 3=社员     |
| role                    | VARCHAR(50)  | 职务，**从预设列表下拉选择** |
| department              | VARCHAR(50)  | 部门，**从预设列表下拉选择** |
| term                    | VARCHAR(20)  | 届数，如 "2026-2027"         |
| intro                   | VARCHAR(500) | 个人简介                     |
| order_num               | INT          | 同级排序权重                 |
| status                  | TINYINT      | 0=历史届 1=当前届            |
| created_at / updated_at | DATETIME     |                              |

**规则：**

- 每年换届，`status` 标记当前届。一键切换：当前届全部改为 0，新录入的为 1
- 同一人可兼职多条记录（如张三：副社长 + COS部部长 = 2 行）
- 职务/部门预设存在 `site_config.member_roles`（JSON），后台可动态修改

**预设配置（site_config.member_roles）：**

```json
{
  "tiers": {
    "1": {
      "label": "高层管理",
      "roles": [
        { "role": "社长", "dept_required": false, "max_count": 1 },
        { "role": "副社长", "dept_required": false, "max_count": 2 },
        { "role": "秘书", "dept_required": false, "max_count": 1 },
        { "role": "团支书", "dept_required": false, "max_count": 1 },
        { "role": "财务", "dept_required": false, "max_count": 1 },
        { "role": "宣传", "dept_required": false, "max_count": 1 }
      ]
    },
    "2": {
      "label": "部长",
      "roles": [{ "role": "部长", "dept_required": true, "max_count": 1 }]
    },
    "3": {
      "label": "社员",
      "roles": [{ "role": "社员", "dept_required": true, "max_count": 0 }]
    }
  },
  "departments": [
    "COS部",
    "绘画部",
    "WOTA艺部（火龙界隈）",
    "道具部",
    "轻音部",
    "TCG部",
    "文学部",
    "宅舞部",
    "武打部"
  ]
}
```

### 4.9 contacts — 意见反馈 & 合作联系

| 字段                    | 类型         | 说明                            |
| ----------------------- | ------------ | ------------------------------- |
| id                      | BIGINT PK    | 自增                            |
| name                    | VARCHAR(50)  | 联系人                          |
| email                   | VARCHAR(200) | 邮箱                            |
| phone                   | VARCHAR(20)  | 电话（可选）                    |
| org_name                | VARCHAR(200) | 所属组织（合作类必填）          |
| category                | TINYINT      | 1=意见反馈 2=合作联系 3=其他    |
| title                   | VARCHAR(300) | 主题                            |
| content                 | TEXT         | 详细内容                        |
| status                  | TINYINT      | 0=未读 1=已读 2=已回复 3=已归档 |
| reply                   | TEXT         | 管理员回复                      |
| replied_by              | BIGINT       | 回复人（users.id）              |
| replied_at              | DATETIME     | 回复时间                        |
| created_at / updated_at | DATETIME     |                                 |

### 4.10 site_config — 站点配置

| 字段         | 类型                | 说明   |
| ------------ | ------------------- | ------ |
| id           | BIGINT PK           | 自增   |
| config_key   | VARCHAR(100) UNIQUE | 配置键 |
| config_value | TEXT                | 配置值 |

常用 key：`site_name` `site_logo` `site_description` `primary_color` `nav_menu`(JSON) `footer_info` `member_roles`(JSON)

---

## 五、Redis 缓存系统

### 5.1 架构概览

```
前台请求 → Nginx → Controller → Service → Redis 命中? ──→ 返回
                                              ↓ 未命中
                                         MySQL → 写 Redis → 返回

后台写操作 → MySQL 写入成功 → 删除对应缓存 → 下次读自动重建
```

使用 **Spring Cache** 注解（`@Cacheable` / `@CacheEvict` / `@CachePut`）声明式管理。

### 5.2 缓存策略

| 数据       | Key                   | TTL         | 清除时机                           |
| ---------- | --------------------- | ----------- | ---------------------------------- |
| 首页区块   | `section:list`        | 30 min      | 编辑区块时                         |
| 新闻列表   | `news:page:{n}`       | 5 min       | 增/改/删新闻时                     |
| 新闻详情   | `news:{id}`           | 30 min      | 改/删新闻时                        |
| 置顶新闻   | `news:pinned`         | 5 min       | 增/改/删新闻时                     |
| 活动列表   | `activity:page:{n}`   | 5 min       | 增/改/删活动时                     |
| 活动详情   | `activity:{id}`       | 30 min      | 改/删活动时                        |
| 作品列表   | `gallery:page:{n}`    | 10 min      | 增/改/删/审核时清除（仅 status=1） |
| 作品详情   | `gallery:{id}`        | 30 min      | 改/删作品时                        |
| 精选作品   | `gallery:featured`    | 10 min      | 增/改/删作品时                     |
| 成员列表   | `member:list`         | 30 min      | 增/改/删成员时                     |
| 站点配置   | `site:config`         | 60 min      | 保存配置时                         |
| JWT 黑名单 | `jwt:black:{tokenId}` | =剩余有效期 | 登出时写入                         |

### 5.3 四种防护模式

| 模式         | 问题                           | 方案                                                |
| ------------ | ------------------------------ | --------------------------------------------------- |
| **穿透保护** | 恶意查不存在的 key → 穿透到 DB | 查不到也缓存空值，TTL 2min                          |
| **雪崩保护** | 大量缓存同时过期 → DB 压力骤增 | TTL 加随机值：30min → 30~36min                      |
| **击穿保护** | 热点 key 过期瞬间大量并发查 DB | Redis SETNX 互斥锁，只让一个线程查 DB               |
| **旁路缓存** | 读/写缓存同步                  | 读：缓存未命中 → 查 DB → 写缓存；写：写 DB → 删缓存 |

### 5.4 Key 命名规范

```
格式：feelwiki:{业务}:{标识}:{子标识}
feelwiki:section:list
feelwiki:news:page:1        feelwiki:news:id:42        feelwiki:news:pinned
feelwiki:activity:page:2    feelwiki:activity:id:7
feelwiki:gallery:page:1     feelwiki:gallery:id:5      feelwiki:gallery:featured
feelwiki:member:list
feelwiki:site:config
feelwiki:jwt:black:token-abc123
feelwiki:lock:section:hero
```

### 5.5 application.yml 缓存配置

```yaml
spring:
  cache:
    type: redis
    redis:
      time-to-live: 1800000
      cache-null-values: true
      key-prefix: feelwiki:
      use-key-prefix: true
  data:
    redis:
      host: ${REDIS_HOST:localhost}
      port: 6379
      password: ${REDIS_PASSWORD:}
      timeout: 3000ms
      lettuce:
        pool:
          max-active: 8
          max-idle: 8
          min-idle: 2
```

### 5.6 Docker Compose

```yaml
redis:
  image: redis:7-alpine
  container_name: feelwiki-redis
  command: redis-server --appendonly yes --requirepass ${REDIS_PASSWORD}
  volumes:
    - redis_data:/data
  ports:
    - "6379:6379"
  restart: unless-stopped
```

---

## 六、阿里云 OSS 对象存储

所有图片、视频存 OSS，数据库只存 URL，开启 CDN 加速。

### 上传流程

```
前端选文件 → 后端中转上传 OSS（简单模式，小文件）
        或
前端选文件 → 后端签发签名 → 前端直传 OSS（大文件/多图，分片+断点续传）
→ 得到 OSS URL → 回填表单 / 存数据库
```

### POM 依赖

```xml
<dependency>
    <groupId>com.aliyun.oss</groupId>
    <artifactId>aliyun-sdk-oss</artifactId>
    <version>3.17.4</version>
</dependency>
```

### application.yml 配置

```yaml
aliyun:
  oss:
    endpoint: oss-cn-hangzhou.aliyuncs.com
    access-key-id: ${ALIYUN_ACCESS_KEY_ID}
    access-key-secret: ${ALIYUN_ACCESS_KEY_SECRET}
    bucket-name: feelwiki-assets
    cdn-domain: https://cdn.feelwiki.example.com
    base-path: upload/
```

### OSS 目录规划

```
feelwiki-assets/
└── upload/
    ├── news/2026/07/        # 新闻封面
    ├── activity/2026/07/    # 活动封面
    ├── anime/2026/07/       # 动漫作品封面
    ├── gallery/2026/07/     # 画廊作品图
    ├── member/              # 成员头像
    └── site/                # Logo / Favicon
```

### OssUtil 核心方法

```java
public class OssUtil {
    String uploadFile(String dir, MultipartFile file);           // 服务端上传
    Map<String, String> generateUploadSignature(String dir);     // 前端直传签名
    void deleteFile(String objectKey);                           // 删除
    void deleteByUrl(String ossUrl);                             // 按 URL 删除
    String getCdnUrl(String objectKey);                          // 生成 CDN URL
}
```

### 上传接口

```
POST   /api/admin/upload              # 单文件上传
POST   /api/admin/upload/batch        # 多文件上传（画廊用）
GET    /api/admin/upload/signature    # 获取直传签名（可选）
```

---

## 七、API 设计

### 7.1 公开接口 — 无需认证

```
POST   /api/public/register               # 用户注册
GET    /api/public/sections               # 首页全部区块（一次性返回）
GET    /api/public/news                   # 新闻列表（分页）
GET    /api/public/news/:id               # 新闻详情
GET    /api/public/activities             # 活动列表（分页）
GET    /api/public/activities/:id         # 活动详情
GET    /api/public/members                # 当前届成员
GET    /api/public/members?term=2025      # 历史届成员
GET    /api/public/gallery                # 作品列表（?type=anime|work&category=）
GET    /api/public/gallery/:id            # 作品详情
GET    /api/public/gallery/featured       # 精选作品
POST   /api/public/contacts               # 提交反馈/合作
GET    /api/public/site-config            # 站点配置
```

### 7.2 用户接口 — 需登录（所有注册用户）

```
POST   /api/user/login                    # 登录
POST   /api/user/logout                   # 登出（token 进黑名单）
GET    /api/user/profile                  # 个人信息
PUT    /api/user/profile                  # 修改信息（昵称/邮箱/头像）
GET    /api/user/contacts                 # 我提交的反馈记录
# 投稿（提交后 status 自动为 0=待审核，需管理员审核通过才公开）
POST   /api/user/gallery                  # 投稿社团作品
GET    /api/user/gallery                  # 我的投稿记录及审核状态
POST   /api/user/anime                    # 推荐动漫作品
GET    /api/user/anime                    # 我的动漫推荐记录
```

### 7.3 管理接口 — 需 JWT + role=1

```
# 首页区块
GET    /api/admin/sections               # 列表
PUT    /api/admin/sections/:id           # 编辑
PUT    /api/admin/sections/reorder       # 调整顺序

# 新闻 / 活动 / 作品 — 均为标准 CRUD，作品用 type 区分动漫和画廊

# 审核管理
GET    /api/admin/gallery/pending         # 待审核作品列表
PUT    /api/admin/gallery/:id/approve     # 审核通过（status → 1）
PUT    /api/admin/gallery/:id/reject      # 驳回（status → 2，需填 reject_reason）
GET    /api/admin/anime/pending           # 待审核动漫推荐列表
PUT    /api/admin/anime/:id/approve       # 审核通过
PUT    /api/admin/anime/:id/reject        # 驳回

# 反馈管理
GET    /api/admin/contacts               # 列表（?category=&status=）
GET    /api/admin/contacts/:id           # 详情
PUT    /api/admin/contacts/:id/reply     # 回复
PUT    /api/admin/contacts/:id/status    # 变更状态（已读/归档）
DELETE /api/admin/contacts/:id           # 删除

# 用户管理
GET    /api/admin/users                  # 列表
PUT    /api/admin/users/:id/role         # 设/取消管理员
PUT    /api/admin/users/:id/status       # 启用/禁用

# 站点配置
PUT    /api/admin/site-config            # 批量更新
```

---

## 八、路由设计

```
前台（6 条路由）:
  /                 首页（单页滚动）
  /news             新闻列表（弹窗详情）
  /activities       活动列表（弹窗详情）
  /members          成员展示（当前届/历史届 Tab）
  /gallery          作品展示（动漫推荐/社团画廊 Tab，灯箱预览）
  /contact          反馈 & 合作联系

  登录/注册：导航栏弹窗，不占独立路由

后台（9 条路由，/admin 前缀）:
  /admin/dashboard      仪表盘
  /admin/sections       首页区块
  /admin/news           新闻管理
  /admin/activities     活动管理
  /admin/members        成员管理
  /admin/gallery        作品管理（动漫+画廊）
  /admin/contacts       反馈管理
  /admin/users          用户管理
  /admin/settings       站点配置
```

---

## 九、实施步骤

| 步骤                | 内容                                                                                                                                                                 |
| ------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **1. 项目骨架**     | Vite 创建 Vue 3 项目 + Spring Initializr 创建 SpringBoot 项目 + Docker Compose（MySQL、Redis） + 注册阿里云 OSS                                                      |
| **2. 后端基础设施** | application.yml（数据源/Redis/JWT/OSS）、统一响应 `Result<T>`、全局异常处理、Spring Security+JWT Filter、MyBatis-Plus 分页、CORS、Knife4j、`@EnableCaching`、OssUtil |
| **3. 后端业务模块** | 按序开发：users → site_config → sections → news → activities → members → gallery → contacts                                                                          |
| **4. 前端基础框架** | Axios 封装（拦截器+token）、路由守卫（admin 路由校验 role=1）、Pinia、前台/后台两套布局、cherry-markdown 编辑器                                                      |
| **5. 前端页面开发** | 先后台管理页（Dashboard→CRUD），再前台展示页（首页单页滚动→列表→弹窗→灯箱）                                                                                          |
| **6. 联调部署**     | 前后端联调、Docker Compose 生产配置、Nginx 反向代理                                                                                                                  |

---

## 十、验证清单

1. `docker-compose up` 一键启动
2. 访问 `http://localhost` → 前台首页（单页滚动各区块正常）
3. 点击导航"登录" → 弹窗注册/登录
4. 登录后提交反馈 → 自动填入姓名邮箱
5. 管理员登录 → `http://localhost/admin` 进入后台
6. 后台编辑首页区块 → 前台实时刷新
7. 后台发布新闻/活动 → 前台列表 + 弹窗详情
8. 后台添加成员（含兼职多角色）→ 前台分层展示
9. 后台切换届数 → 前台查看历史届
10. 后台上传作品图片 → OSS 存储 → 前台画廊灯箱预览
11. 后台回复反馈 → 用户端可查看
12. `http://localhost:8080/api/doc.html` Swagger 验证全部接口
