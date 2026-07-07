# 仓库指南

## 项目结构与模块组织

本项目是一个动漫社团 Wiki 网站（中英双语）。采用单体仓库（monorepo）结构，分为两个主要模块：

- **`frontend/`** — Vue 3 + Vite + Element Plus + Pinia 前端。源码位于 `src/views/public/`（6 个公开页面：首页、新闻、活动、成员、作品、反馈）和 `src/views/admin/`（9 个后台页面）。共享代码（路由、状态管理、API 模块、组件、工具函数）分别位于 `src/` 下各对应目录。
- **`backend/`** — SpringBoot 3.x + Java 21 + MyBatis-Plus + MySQL 8 + Redis 7 后端。包结构为 `com.feelwiki.{controller/public|user|admin, service, mapper, entity, dto, config, security, common}`。资源配置文件包括 `application.yml` 和 `db/migration/`。
- **`docker-compose.yml`** — 编排 Nginx、Java、MySQL 和 Redis 容器。
- **根目录文档** — `ARCHITECTURE.md`（技术架构设计）和 `WIKI_DESIGN.md`（功能设计说明）。

项目目前处于规划和框架搭建阶段，尚未提交源码。

## 构建、测试与开发命令

| 命令                      | 作用范围 | 说明                               |
| ------------------------- | -------- | ---------------------------------- |
| `npm run dev`             | 前端     | 启动 Vite 开发服务器（支持热更新） |
| `npm run build`           | 前端     | 生产构建，输出到 `dist/`           |
| `npm run lint`            | 前端     | 运行 ESLint 代码检查               |
| `mvn spring-boot:run`     | 后端     | 启动 SpringBoot 应用               |
| `mvn test`                | 后端     | 运行所有 JUnit 测试                |
| `mvn package -DskipTests` | 后端     | 构建可执行 JAR 包                  |
| `docker-compose up -d`    | 全栈     | 本地启动所有容器                   |
| `docker-compose down`     | 全栈     | 停止所有容器                       |

## 编码风格与命名规范

- **缩进**：所有文件使用 2 空格。
- **前端**：使用 Vue 3 Composition API（`<script setup>`）。组件文件采用 PascalCase（如 `HomePage.vue`）。路由、状态管理和 API 模块使用 camelCase。`.ts` 文件全部使用 TypeScript。
- **后端**：遵循 Java 标准命名规范。类名使用 PascalCase（如 `UserController.java`），方法和变量使用 camelCase。包名全小写（如 `com.feelwiki.service`）。RESTful 接口路径使用 kebab-case（如 `/api/public/site-config`）。
- **格式化工具**：前端使用 ESLint，后端遵循 Checkstyle 规范。

## 测试指南

- **前端**：使用 Vitest 编写单元测试。测试文件放在被测试源码旁，命名格式为 `*.spec.ts`。测试命名应描述所验证的行为（例如 `should display error on invalid email`）。
- **后端**：使用 JUnit 5 + Mockito。遵循 Spring Boot 测试切片注解（`@WebMvcTest`、`@DataJpaTest`）。每个 Service / Controller 对应一个测试类。
- 提交前必须确保所有测试通过。后端运行 `mvn test`，前端运行 `npm run test`。

## 提交与拉取请求指南

本项目采用 [约定式提交](https://www.conventionalcommits.org/zh-hans/)。消息格式如下：

```
<类型>(<作用域>): <描述>
```

类型包括 `feat`、`fix`、`docs`、`style`、`refactor`、`test`、`chore`。作用域对应模块名称 —— `frontend` 或 `backend`。示例：

- `feat(frontend): add gallery lightbox preview`
- `fix(backend): correct password complexity regex`

拉取请求描述必须包含变更摘要、关联的 Issue 编号以及测试场景检查清单。涉及 UI 变更时需附带截图。

## Agent 相关说明

本仓库包含 `.claude/skills/` 目录，内置 20 余个 Agent 技能（中文增强版）。使用 AI 编程助手前，请先加载相关技能文件。常用技能包括 `brainstorming`、`test-driven-development`、`systematic-debugging` 和 `verification-before-completion`。完整技能列表及使用规则请参见 `CLAUDE.md`。
