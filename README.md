# LuckyShoot

LuckyShoot 是一个前后端分离的营销抽奖系统，围绕活动、策略、奖品、账户额度和用户抽奖流程构建，后端采用多模块领域分层结构。

## 主要能力

- 用户注册与登录
- 抽奖活动、策略和奖品配置
- 抽奖账户、行为返利和额度兑换
- 抽奖、中奖记录与奖品发放流程
- Redis 动态配置与缓存
- RabbitMQ 异步消息
- 限流、熔断和降级处理

## 技术栈

- 后端：Java 8、Spring Boot 2.7、MyBatis
- 前端：Vue 3、Vue Router、Vite
- 数据与中间件：MySQL、Redis、RabbitMQ、ZooKeeper
- 架构：DDD 分层、多模块 Maven 工程

## 目录结构

```text
LuckyShoot/
├─ backend/
│  ├─ lucky-draw-api/             # 对外接口定义
│  ├─ lucky-draw-app/             # Spring Boot 启动模块
│  ├─ lucky-draw-domain/          # 领域模型与业务规则
│  ├─ lucky-draw-infrastructure/  # 数据访问和外部依赖
│  ├─ lucky-draw-trigger/         # HTTP / 消息触发入口
│  ├─ lucky-draw-types/           # 公共类型
│  ├─ sql/                        # 初始化脚本
│  └─ docker-compose.yml
└─ frontend/                      # Vue 用户端与配置页
```

## 本地启动

### 1. 启动基础设施

```bash
cd backend
docker compose up -d mysql redis rabbitmq zookeeper
```

使用 `backend/sql/init.sql` 和 `backend/sql/data.sql` 初始化 MySQL。

### 2. 配置并启动后端

当前入口启用 `dev` Profile。请根据本地 MySQL、Redis、RabbitMQ 和 ZooKeeper 地址创建或提供 `lucky-draw-app/src/main/resources/application-dev.yml`，不要提交真实密码。

```bash
cd backend
mvn clean package -DskipTests
mvn -pl lucky-draw-app -am spring-boot:run
```

### 3. 启动前端

```bash
cd frontend
npm install
npm run dev
```

## 接口范围

后端控制器位于 `lucky-draw-trigger`，包含：

- 用户注册、登录
- 活动、账户、奖品和抽奖记录查询
- 抽奖、行为返利、兑换和签到
- 动态配置读取与切换

## 说明

仓库适合作为 DDD、营销抽奖和高并发业务设计的学习项目。生产部署前需要补齐环境隔离、密钥管理、持久化卷和中间件高可用配置。
