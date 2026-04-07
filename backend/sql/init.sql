-- =============================================
-- LuckyDraw 抽奖系统 MySQL 初始化脚本
-- 适用于 MySQL 8.0+
-- =============================================
DROP DATABASE IF EXISTS `lucky_draw`;
CREATE DATABASE IF NOT EXISTS `lucky_draw` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `lucky_draw`;

-- ----------------------------
-- 1. 用户表
-- ----------------------------
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `user_id`     VARCHAR(64)  NOT NULL COMMENT '用户id',
    `password`    VARCHAR(256) NOT NULL COMMENT '用户密码',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- ----------------------------
-- 2. 活动表
-- ----------------------------
DROP TABLE IF EXISTS `activity`;
CREATE TABLE `activity` (
    `id`                  BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `activity_id`         BIGINT       NOT NULL COMMENT '活动id',
    `strategy_id`         BIGINT       NOT NULL COMMENT '策略id',
    `activity_name`       VARCHAR(256) NOT NULL COMMENT '活动名称',
    `activity_desc`       VARCHAR(512) DEFAULT NULL COMMENT '活动描述',
    `activity_state`      VARCHAR(16)  NOT NULL COMMENT '活动状态',
    `activity_begin_time` DATETIME     NOT NULL COMMENT '活动开始时间',
    `activity_end_time`   DATETIME     NOT NULL COMMENT '活动结束时间',
    `create_time`         DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`         DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_activity_id` (`activity_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='活动表';

-- ----------------------------
-- 3. 活动充值SKU表
-- ----------------------------
DROP TABLE IF EXISTS `activity_sku`;
CREATE TABLE `activity_sku` (
    `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `sku_id`         BIGINT       NOT NULL COMMENT '库存id',
    `activity_id`    BIGINT       NOT NULL COMMENT '活动id',
    `count`          INT          NOT NULL COMMENT '购买可获得的抽奖次数',
    `stock_allocate` INT          NOT NULL COMMENT '库存分配',
    `stock_surplus`  INT          NOT NULL COMMENT '库存剩余',
    `create_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_sku_id` (`sku_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='活动充值SKU表';

-- ----------------------------
-- 4. 用户活动账户表（分表）
-- ----------------------------
DROP TABLE IF EXISTS `activity_account`;
CREATE TABLE `activity_account` (
    `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `user_id`        VARCHAR(64)  NOT NULL COMMENT '用户id',
    `activity_id`    BIGINT       NOT NULL COMMENT '活动id',
    `account_point`  INT          DEFAULT 0 COMMENT '用户积分',
    `account_luck`   INT          DEFAULT 0 COMMENT '用户幸运值',
    `day_limit`      INT          DEFAULT 0 COMMENT '天上限',
    `month_limit`    INT          DEFAULT 0 COMMENT '月上限',
    `total_allocate` INT          DEFAULT 0 COMMENT '总分配（总抽奖次数）',
    `total_surplus`  INT          DEFAULT 0 COMMENT '总剩余',
    `create_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_activity` (`user_id`, `activity_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户活动账户表';

-- ----------------------------
-- 5. 用户活动日账户表（分表）
-- ----------------------------
DROP TABLE IF EXISTS `activity_account_day`;
CREATE TABLE `activity_account_day` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `activity_id`   BIGINT       NOT NULL COMMENT '活动id',
    `user_id`       VARCHAR(64)  NOT NULL COMMENT '用户id',
    `day_key`       VARCHAR(16)  NOT NULL COMMENT '日期 yyyy-mm-dd',
    `day_limit`     INT          DEFAULT 0 COMMENT '日上限',
    `day_allocate`  INT          DEFAULT 0 COMMENT '日次数-已分配',
    `day_surplus`   INT          DEFAULT 0 COMMENT '日次数-剩余',
    `create_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_activity_day` (`user_id`, `activity_id`, `day_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户活动日账户表';

-- ----------------------------
-- 6. 用户活动月账户表（分表）
-- ----------------------------
DROP TABLE IF EXISTS `activity_account_month`;
CREATE TABLE `activity_account_month` (
    `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `activity_id`    BIGINT       NOT NULL COMMENT '活动id',
    `user_id`        VARCHAR(64)  NOT NULL COMMENT '用户id',
    `month_key`      VARCHAR(16)  NOT NULL COMMENT '月份 yyyy-mm',
    `month_limit`    INT          DEFAULT 0 COMMENT '月上限',
    `month_allocate` INT          DEFAULT 0 COMMENT '月次数-已分配',
    `month_surplus`  INT          DEFAULT 0 COMMENT '月次数-剩余',
    `create_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_activity_month` (`user_id`, `activity_id`, `month_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户活动月账户表';

-- ----------------------------
-- 7. 抽奖策略表
-- ----------------------------
DROP TABLE IF EXISTS `strategy`;
CREATE TABLE `strategy` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增ID',
    `strategy_id`   BIGINT       NOT NULL COMMENT '抽奖策略ID',
    `strategy_desc` VARCHAR(256) NOT NULL COMMENT '抽奖策略描述',
    `rule_models`   VARCHAR(256) DEFAULT NULL COMMENT '抽奖策略模型',
    `create_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_strategy_id` (`strategy_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='抽奖策略表';

-- ----------------------------
-- 8. 策略奖品表
-- ----------------------------
DROP TABLE IF EXISTS `strategy_award`;
CREATE TABLE `strategy_award` (
    `id`             BIGINT        NOT NULL AUTO_INCREMENT COMMENT '自增ID',
    `strategy_id`    BIGINT        NOT NULL COMMENT '抽奖策略ID',
    `award_id`       BIGINT        NOT NULL COMMENT '抽奖奖品ID',
    `tree_id`        VARCHAR(32)   DEFAULT NULL COMMENT '规则树ID',
    `award_title`    VARCHAR(256)  NOT NULL COMMENT '奖品标题',
    `award_allocate` INT           NOT NULL COMMENT '奖品库存总量',
    `award_surplus`  INT           NOT NULL COMMENT '奖品库存余量',
    `award_rate`     DECIMAL(10,4) NOT NULL COMMENT '奖品中奖概率',
    `award_index`    INT           NOT NULL COMMENT '奖品排列序号',
    `create_time`    DATETIME      DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`    DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_strategy_id` (`strategy_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='策略奖品表';

-- ----------------------------
-- 9. 策略规则表
-- ----------------------------
DROP TABLE IF EXISTS `strategy_rule`;
CREATE TABLE `strategy_rule` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增ID',
    `strategy_id` BIGINT       NOT NULL COMMENT '抽奖策略ID',
    `rule_model`  VARCHAR(64)  NOT NULL COMMENT '规则模型',
    `rule_value`  VARCHAR(256) DEFAULT NULL COMMENT '规则值',
    `rule_desc`   VARCHAR(256) DEFAULT NULL COMMENT '规则描述',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_strategy_model` (`strategy_id`, `rule_model`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='策略规则表';

-- ----------------------------
-- 10. 奖品表
-- ----------------------------
DROP TABLE IF EXISTS `award`;
CREATE TABLE `award` (
    `id`          INT          NOT NULL AUTO_INCREMENT COMMENT '自增ID',
    `award_id`    BIGINT       NOT NULL COMMENT '奖品ID',
    `award_type`  VARCHAR(32)  NOT NULL COMMENT '奖品类型',
    `award_name`  VARCHAR(256) NOT NULL COMMENT '奖品名称',
    `award_desc`  VARCHAR(512) DEFAULT NULL COMMENT '奖品描述',
    `award_value` VARCHAR(512) DEFAULT NULL COMMENT '奖品配置',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_award_id` (`award_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='奖品表';

-- ----------------------------
-- 11. 规则树表
-- ----------------------------
DROP TABLE IF EXISTS `rule_tree`;
CREATE TABLE `rule_tree` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增主键',
    `tree_id`     VARCHAR(32)  NOT NULL COMMENT '规则树业务ID',
    `tree_name`   VARCHAR(256) DEFAULT NULL COMMENT '规则树名称',
    `tree_desc`   VARCHAR(512) DEFAULT NULL COMMENT '规则树描述',
    `tree_root`   VARCHAR(64)  NOT NULL COMMENT '根节点的规则模型',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_tree_id` (`tree_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='规则树表';

-- ----------------------------
-- 12. 规则节点表
-- ----------------------------
DROP TABLE IF EXISTS `rule_node`;
CREATE TABLE `rule_node` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增主键',
    `tree_id`     VARCHAR(32)  NOT NULL COMMENT '规则树ID',
    `rule_model`  VARCHAR(64)  NOT NULL COMMENT '规则模型',
    `rule_desc`   VARCHAR(256) DEFAULT NULL COMMENT '规则描述',
    `rule_value`  VARCHAR(256) DEFAULT NULL COMMENT '规则值',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_tree_id` (`tree_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='规则节点表';

-- ----------------------------
-- 13. 规则边表
-- ----------------------------
DROP TABLE IF EXISTS `rule_edge`;
CREATE TABLE `rule_edge` (
    `id`                BIGINT      NOT NULL AUTO_INCREMENT COMMENT '自增主键',
    `tree_id`           VARCHAR(32) NOT NULL COMMENT '规则树ID',
    `rule_node_from`    VARCHAR(32) NOT NULL COMMENT '起点节点',
    `rule_node_to`      VARCHAR(32) NOT NULL COMMENT '终点节点',
    `rule_check_type`   VARCHAR(32) DEFAULT NULL COMMENT '检查类型',
    `rule_check_result` VARCHAR(32) DEFAULT NULL COMMENT '检查结果',
    `create_time`       DATETIME    DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`       DATETIME    DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_tree_id` (`tree_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='规则边表';

-- ----------------------------
-- 14. 行为表
-- ----------------------------
DROP TABLE IF EXISTS `behavior`;
CREATE TABLE `behavior` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `activity_id`   BIGINT       NOT NULL COMMENT '活动id',
    `behavior_type` VARCHAR(32)  NOT NULL COMMENT '行为类型',
    `behavior_name` VARCHAR(64)  NOT NULL COMMENT '行为名称',
    `reward_type`   VARCHAR(32)  NOT NULL COMMENT '行为奖励类型',
    `reward_value`  VARCHAR(256) DEFAULT NULL COMMENT '行为奖励值',
    `reward_desc`   VARCHAR(512) DEFAULT NULL COMMENT '奖励描述',
    `create_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_activity_behavior` (`activity_id`, `behavior_type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='行为表';

-- ----------------------------
-- 15. 交易定义表
-- ----------------------------
DROP TABLE IF EXISTS `trade`;
CREATE TABLE `trade` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `trade_id`    BIGINT       NOT NULL COMMENT '交易id',
    `activity_id` BIGINT       NOT NULL COMMENT '活动id',
    `trade_type`  VARCHAR(64)  NOT NULL COMMENT '交易类型 (CONVERT_*, RECHARGE*)',
    `trade_point` INT          NOT NULL COMMENT '交易积分',
    `trade_money` VARCHAR(64)  DEFAULT NULL COMMENT '交易金额',
    `trade_value` VARCHAR(256) DEFAULT NULL COMMENT '交易配置值',
    `trade_name`  VARCHAR(256) DEFAULT NULL COMMENT '交易名称',
    `trade_desc`  VARCHAR(512) DEFAULT NULL COMMENT '交易描述',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_trade_id` (`trade_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交易定义表';

-- ----------------------------
-- 16. 交易订单表（分表，实际表名带 _000 后缀）
-- ----------------------------
DROP TABLE IF EXISTS `trade_order_000`;
CREATE TABLE `trade_order_000` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `order_id`    VARCHAR(64)  NOT NULL COMMENT '订单id',
    `biz_id`      VARCHAR(64)  DEFAULT NULL COMMENT '业务幂等id',
    `user_id`     VARCHAR(64)  NOT NULL COMMENT '用户id',
    `trade_id`    BIGINT       NOT NULL COMMENT '交易id',
    `activity_id` BIGINT       NOT NULL COMMENT '活动id',
    `trade_type`  VARCHAR(64)  NOT NULL COMMENT '交易类型',
    `trade_state` VARCHAR(16)  NOT NULL COMMENT '订单状态',
    `trade_time`  DATETIME     NOT NULL COMMENT '交易时间',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='交易订单表';

-- ----------------------------
-- 17. 抽奖订单表（分表，实际表名带 _000 后缀）
-- ----------------------------
DROP TABLE IF EXISTS `raffle_order_000`;
CREATE TABLE `raffle_order_000` (
    `id`           BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `order_id`     VARCHAR(64)  NOT NULL COMMENT '订单id',
    `user_id`      VARCHAR(64)  NOT NULL COMMENT '用户id',
    `activity_id`  BIGINT       NOT NULL COMMENT '活动id',
    `strategy_id`  BIGINT       NOT NULL COMMENT '策略id',
    `raffle_time`  DATETIME     NOT NULL COMMENT '下单时间',
    `raffle_state` VARCHAR(16)  NOT NULL COMMENT '订单状态',
    `create_time`  DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`  DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='抽奖订单表';

-- ----------------------------
-- 18. 充值订单表（分表，实际表名带 _000 后缀）
-- ----------------------------
DROP TABLE IF EXISTS `recharge_order_000`;
CREATE TABLE `recharge_order_000` (
    `id`             BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `order_id`       VARCHAR(64)  NOT NULL COMMENT '订单id',
    `biz_id`         VARCHAR(64)  DEFAULT NULL COMMENT '业务幂等id',
    `activity_id`    BIGINT       NOT NULL COMMENT '活动id',
    `user_id`        VARCHAR(64)  NOT NULL COMMENT '用户id',
    `sku_id`         BIGINT       NOT NULL COMMENT '库存id',
    `count`          INT          NOT NULL COMMENT '本次下单获得的次数',
    `recharge_state` VARCHAR(16)  NOT NULL COMMENT '订单状态',
    `recharge_time`  DATETIME     NOT NULL COMMENT '下单时间',
    `create_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`    DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='充值订单表';

-- ----------------------------
-- 19. 活动中奖记录表（分表，实际表名带 _000 后缀）
-- ----------------------------
DROP TABLE IF EXISTS `activity_award_000`;
CREATE TABLE `activity_award_000` (
    `id`          BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `user_id`     VARCHAR(64)  NOT NULL COMMENT '用户id',
    `activity_id` BIGINT       NOT NULL COMMENT '活动id',
    `order_id`    VARCHAR(64)  NOT NULL COMMENT '订单id',
    `award_id`    BIGINT       NOT NULL COMMENT '奖品id',
    `award_name`  VARCHAR(256) DEFAULT NULL COMMENT '奖品标题',
    `award_time`  DATETIME     NOT NULL COMMENT '中奖时间',
    `award_state` VARCHAR(16)  NOT NULL COMMENT '奖品发放状态',
    `create_time` DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='活动中奖记录表';

-- ----------------------------
-- 20. 用户奖品表（分表，实际表名带 _000 后缀）
-- ----------------------------
DROP TABLE IF EXISTS `user_award_000`;
CREATE TABLE `user_award_000` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增ID',
    `order_id`      VARCHAR(64)  NOT NULL COMMENT '订单ID',
    `user_id`       VARCHAR(64)  NOT NULL COMMENT '用户ID',
    `award_id`      BIGINT       NOT NULL COMMENT '奖品ID',
    `activity_id`   BIGINT       NOT NULL COMMENT '活动ID',
    `award_source`  VARCHAR(32)  NOT NULL COMMENT '奖品来源',
    `award_name`    VARCHAR(256) DEFAULT NULL COMMENT '奖品名称',
    `award_desc`    VARCHAR(512) DEFAULT NULL COMMENT '奖品描述',
    `award_deadline` DATETIME    DEFAULT NULL COMMENT '奖品期限',
    `award_time`    DATETIME     NOT NULL COMMENT '中奖时间',
    `create_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_activity` (`user_id`, `activity_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户奖品表';

-- ----------------------------
-- 21. 行为奖励订单表（分表，实际表名带 _000 后缀）
-- ----------------------------
DROP TABLE IF EXISTS `reward_order_000`;
CREATE TABLE `reward_order_000` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `order_id`      VARCHAR(64)  NOT NULL COMMENT '订单id',
    `biz_id`        VARCHAR(64)  DEFAULT NULL COMMENT '业务id',
    `user_id`       VARCHAR(64)  NOT NULL COMMENT '用户id',
    `activity_id`   BIGINT       NOT NULL COMMENT '活动id',
    `behavior_type` VARCHAR(32)  NOT NULL COMMENT '行为类型',
    `reward_type`   VARCHAR(32)  NOT NULL COMMENT '奖励类型',
    `reward_value`  VARCHAR(256) DEFAULT NULL COMMENT '奖励值',
    `reward_state`  VARCHAR(16)  NOT NULL COMMENT '奖励状态',
    `reward_desc`   VARCHAR(512) DEFAULT NULL COMMENT '奖励描述',
    `reward_time`   DATETIME     NOT NULL COMMENT '奖励时间',
    `create_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   DATETIME     DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_biz_id` (`biz_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='行为奖励订单表';

-- ----------------------------
-- 22. 任务表（分表）
-- ----------------------------
DROP TABLE IF EXISTS `task`;
CREATE TABLE `task` (
    `id`          BIGINT        NOT NULL AUTO_INCREMENT COMMENT '自增id',
    `user_id`     VARCHAR(64)   NOT NULL COMMENT '用户id',
    `message_id`  VARCHAR(64)   NOT NULL COMMENT '消息id',
    `topic`       VARCHAR(128)  NOT NULL COMMENT '消息主题',
    `message`     VARCHAR(4096) DEFAULT NULL COMMENT '消息主体',
    `task_state`  VARCHAR(16)   NOT NULL COMMENT '任务状态',
    `create_time` DATETIME      DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='任务表';
