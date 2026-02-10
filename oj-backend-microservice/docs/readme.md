# OJ 系统后端微服务项目架构设计

本项目在标准微服务架构基础上，结合企业级开发痛点（依赖循环、代码冗余、安全隔离），设计了如下 **高可维护性分层架构**。

## 1. 核心设计理念

1.  **模块职责垂直拆分**：将系统划分为 `基础设施(Infra)`、`核心业务(Biz)`、`通用支撑(Support)` 三大域。
2.  **公共模块水平细化**：拒绝臃肿的 `common` 包，按功能细分为 `core`、`database`、`security` 等，按需引入。
3.  **接口契约分离 (API Module)**：所有跨服务调用接口（Feign Client）与 DTO 独立抽离，**彻底解决微服务循环依赖问题**。
4.  **沙箱物理隔离**：将代码执行环境 (`oj-sandbox`) 独立为支撑服务，便于部署在隔离网络或容器中。

## 2. 项目整体目录结构

```text
oj-backend-microservice
├── pom.xml                         # 父工程 (依赖版本锁定、Maven 聚合)
├── oj-common                       # 【公共模块集】 (禁止业务逻辑，仅含基础设施封装)
│   ├── oj-common-core              # 核心包：全局异常、统一响应、Context 上下文、工具类
│   ├── oj-common-database          # 数据包：MyBatis-Plus 配置、自动填充、多租户/分库分表插件
│   ├── oj-common-security          # 安全包：Sa-Token/SpringSecurity 封装、权限拦截器
│   ├── oj-common-redis             # 缓存包：RedisTemplate 序列化、分布式锁注解、Redisson
│   ├── oj-common-swagger           # 文档包：Knife4j 统一配置
│   ├── oj-common-mq                # 消息包：RabbitMQ/RocketMQ 基础配置与消息体定义
│   └── pom.xml
├── oj-api                          # 【接口契约层】 (纯 POJO 与 Feign 接口，无任何业务实现)
│   ├── oj-api-user                 # 用户服务对外接口 (UserClient, UserDTO)
│   ├── oj-api-question             # 题目服务对外接口
│   ├── oj-api-judge                # 判题服务对外接口
│   └── pom.xml
├── oj-infra                        # 【基础设施层】
│   ├── oj-gateway                  # 网关服务：路由转发、全局限流、黑白名单
│   └── oj-auth                     # 认证中心：OAuth2 认证、SSO 单点登录
├── oj-biz                          # 【核心业务层】 (领域驱动设计)
│   ├── oj-user                     # 用户服务：账号管理、角色权限、个人中心
│   ├── oj-question                 # 题目服务：题库管理、标签体系、题目审核
│   ├── oj-judge                    # 判题服务：判题状态机、任务调度、结果聚合 (不含沙箱)
│   ├── oj-submission               # 提交服务：代码提交记录、做题统计
│   ├── oj-contest                  # 比赛服务：赛制逻辑 (ACM/OI)、排行榜 (Redis ZSet)
│   └── oj-stat                     # 数据统计服务：大屏展示、运营报表
├── oj-support                      # 【通用支撑层】
│   ├── oj-sandbox                  # 代码沙箱：Docker/Seccomp 隔离执行 (核心中的核心)
│   ├── oj-file                     # 文件服务：MinIO/OSS 对象存储封装
│   ├── oj-message                  # 消息中心：站内信、邮件、短信发送
│   └── oj-search                   # 搜索服务：Elasticsearch 题目/用户搜索
├── scripts                         # 运维脚本
│   ├── sql                         # 初始化 SQL
│   └── docker                      # Docker Compose / K8s 配置
└── docs                            # 架构与设计文档
```

## 3. 关键模块设计说明

### 3.1 为什么需要 `oj-api` 模块？
在微服务开发中，`Service A` 调用 `Service B` 通常需要 Feign Client。如果直接引入 B 的依赖，很容易产生**循环依赖**（A 依赖 B，B 又依赖 A）。
**解决方案**：将所有服务的 DTO（传输对象）和 Feign 接口定义剥离到 `oj-api` 模块。
- `oj-user` 实现 `oj-api-user` 定义的接口。
- `oj-question` 需要调用用户服务时，仅需引入 `oj-api-user` 依赖。

### 3.2 判题系统架构 (`oj-judge` vs `oj-sandbox`)
OJ 系统的核心痛点是**安全性**与**性能**。
- **oj-judge (调度官)**：负责从 MQ 拉取提交任务，管理判题状态（Waiting -> Judging -> AC/WA），控制重判逻辑。它是一个标准的微服务，可以直接访问数据库。
- **oj-sandbox (执行者)**：**纯粹的计算节点**。它不连接数据库，只提供一个 HTTP/TCP 接口：`execute(code, input) -> output`。
    - **隔离性**：建议部署在独立的 Docker 容器甚至虚拟机中。
    - **安全性**：使用 Java Security Manager (旧) 或 Docker/Seccomp (新) 限制系统调用。
    - **扩展性**：可以根据负载动态增加 Sandbox 节点。

## 4. 技术栈选型

| 模块 | 技术组件 | 说明 |
| :--- | :--- | :--- |
| **注册/配置中心** | Nacos | 服务发现与动态配置管理 |
| **网关** | Spring Cloud Gateway | 统一入口，集成 Sentinel 限流 |
| **RPC 调用** | OpenFeign | 声明式服务调用 |
| **流量防护** | Sentinel | 熔断降级，防止雪崩 |
| **分布式事务** | Seata (AT模式) | 保证跨服务数据一致性 (如比赛报名扣积分) |
| **判题队列** | RabbitMQ / RocketMQ | 削峰填谷，保证判题服务不被冲垮 |
| **分布式缓存** | Redis + Redisson | 排行榜、分布式锁、Session 共享 |
| **搜索引擎** | Elasticsearch | 题目全文检索 |
| **对象存储** | MinIO / AliOSS | 存储题目图片、测试用例文件 |
| **链路追踪** | SkyWalking / Zipkin | 生产环境排查调用链耗时 |

## 5. 开发规范

1.  **包名规范**：`com.llyina.oj.{module}.{layer}`
    - 例：`com.llyina.oj.user.controller`
2.  **异常处理**：
    - 业务异常统一抛出 `BusinessException`。
    - 内部断言使用 `ThrowUtils.throwIf(...)`。
3.  **数据模型**：
    - `DO/Entity`: 数据库实体，严禁透传到 Controller。
    - `DTO`: 服务间传输 / 前端提交参数。
    - `VO`: 返回给前端的展示对象 (剔除敏感字段)。

## 6. 项目启动与开发路线图 (Roadmap)

针对本项目，建议按照以下阶段进行迭代开发：

### 第一阶段：基础设施建设 (Infrastructure)
> 目标：搭建好微服务的地基，确保后续业务开发只需关注逻辑，无需重复造轮子。

1.  **工程初始化**：建立 Maven 父子工程结构，配置 `pom.xml` 依赖管理 (Dependency Management)。
2.  **公共模块 (`oj-common`)**：
    -   封装全局异常处理 (`GlobalExceptionHandler`)。
    -   定义统一响应结果 (`BaseResponse`, `ResultUtils`)。
    -   集成 Swagger/Knife4j 接口文档。
3.  **网关与认证 (`oj-gateway` & `oj-auth`)**：
    -   搭建 Nacos 注册中心。
    -   实现网关路由转发。
    -   (可选) 初步实现基于 JWT 的登录校验。

### 第二阶段：核心业务开发 (Core Business)
> 目标：打通 "用户 -> 题目 -> 提交" 的基本链路。

1.  **接口契约定义 (`oj-api`)**：定义用户服务和题目服务的 Feign 接口与 DTO。
2.  **用户服务 (`oj-user`)**：实现注册、登录、信息查询接口。
3.  **题目服务 (`oj-question`)**：实现题目的增删改查 (CRUD)，管理员发布题目。
4.  **提交服务 (`oj-submission`)**：接收用户代码提交，写入数据库，并发送消息到 MQ。

### 第三阶段：判题核心攻坚 (Judge Core)
> 目标：实现 OJ 最核心的判题逻辑，确保代码能够安全、正确地运行。

1.  **代码沙箱 (`oj-sandbox`)**：
    -   实现原生 Java 进程执行代码 (简单版)。
    -   **进阶**：接入 Docker Java API，实现容器化隔离执行。
2.  **判题调度 (`oj-judge`)**：
    -   监听 MQ 消息。
    -   调用沙箱执行代码。
    -   比对运行结果 (Output) 与预期结果 (Answer)。
    -   更新判题状态 (Accepted / Wrong Answer)。

### 第四阶段：优化与完善 (Optimization)
1.  **微服务治理**：接入 Sentinel 限流、SkyWalking 链路追踪。
2.  **前端对接**：对接前端项目，联调接口。
3.  **部署上线**：编写 Docker Compose 脚本，一键部署所有服务。
