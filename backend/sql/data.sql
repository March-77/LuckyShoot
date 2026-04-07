-- =============================================
-- LuckyDraw 抽奖系统 测试数据
-- user_id = admin (id=1) 的用户不在此生成
-- =============================================

USE `lucky_draw`;

-- ============================================
-- 0. 用户表 user
-- ============================================
DELETE FROM `user` WHERE `user_id` = 'admin';
INSERT INTO `user` (`id`, `user_id`, `password`) VALUES
(1, 'admin', '81dc9bdb52d04dc20036dbd8313ed055');

-- ============================================
-- 一、奖品表 award
-- ============================================
INSERT INTO `award` (`award_id`, `award_type`, `award_name`, `award_desc`, `award_value`) VALUES
(101, 'FIXED_ACCOUNT_POINT', '100积分',      '固定获得100积分',          '100'),
(102, 'RANDOM_ACCOUNT_POINT','随机积分',      '随机获得1~50积分',         '1,50'),
(103, 'DISCOUNT_COUPON',     '9折优惠券',     '全场通用9折优惠',          '0.9'),
(104, 'PHYSICAL_PRIZE',      '蓝牙耳机',     '高品质蓝牙耳机',           NULL),
(105, 'PHYSICAL_PRIZE',      '机械键盘',     'RGB机械键盘',              NULL);

-- ============================================
-- 二、抽奖策略 strategy
-- ============================================
INSERT INTO `strategy` (`strategy_id`, `strategy_desc`, `rule_models`) VALUES
(1001, '默认抽奖策略（含锁定规则+兜底规则）', 'RULE_LOCK');

-- ============================================
-- 三、策略奖品 strategy_award
-- ============================================
INSERT INTO `strategy_award` (`strategy_id`, `award_id`, `tree_id`, `award_title`, `award_allocate`, `award_surplus`, `award_rate`, `award_index`) VALUES
(1001, 101, NULL, '100积分',    500,  488,  0.2000, 1),
(1001, 102, NULL, '随机积分',   1000, 978,  0.3000, 2),
(1001, 103, NULL, '9折优惠券',  200,  197,  0.0500, 3),
(1001, 104, 'tree_lock_104', '蓝牙耳机',    10,   9,  0.0100, 4),
(1001, 105, 'tree_lock_105', '机械键盘',     5,   5,  0.0050, 5);

-- ============================================
-- 四、策略规则 strategy_rule
-- ============================================
INSERT INTO `strategy_rule` (`strategy_id`, `rule_model`, `rule_value`, `rule_desc`) VALUES
(1001, 'RULE_LOCK',   '10',            '抽奖消耗10积分，积分不足则锁定'),
(1001, 'RULE_STOCK',  '104,105',       '蓝牙耳机和机械键盘需要校验库存');

-- ============================================
-- 五、规则树 rule_tree（用于 RULE_STOCK 库存校验）
-- ============================================
INSERT INTO `rule_tree` (`tree_id`, `tree_name`, `tree_desc`, `tree_root`) VALUES
('tree_lock_104', '蓝牙耳机库存规则树', '蓝牙耳机抽奖前的库存校验', 'RULE_STOCK'),
('tree_lock_105', '机械键盘库存规则树', '机械键盘抽奖前的库存校验', 'RULE_STOCK');

-- ============================================
-- 六、规则节点 rule_node
-- ============================================
INSERT INTO `rule_node` (`tree_id`, `rule_model`, `rule_desc`, `rule_value`) VALUES
('tree_lock_104', 'RULE_STOCK',   '库存阈值校验',   '0'),
('tree_lock_104', 'RULE_DEFAULT', '默认规则-放行',  NULL),
('tree_lock_105', 'RULE_STOCK',   '库存阈值校验',   '0'),
('tree_lock_105', 'RULE_DEFAULT', '默认规则-放行',  NULL);

-- ============================================
-- 七、规则边 rule_edge
-- ============================================
INSERT INTO `rule_edge` (`tree_id`, `rule_node_from`, `rule_node_to`, `rule_check_type`, `rule_check_result`) VALUES
('tree_lock_104', 'RULE_STOCK',   'RULE_DEFAULT', 'GT', 'PERMIT'),
('tree_lock_104', 'RULE_STOCK',   'RULE_DEFAULT', 'LE', 'CAPTURE'),
('tree_lock_105', 'RULE_STOCK',   'RULE_DEFAULT', 'GT', 'PERMIT'),
('tree_lock_105', 'RULE_STOCK',   'RULE_DEFAULT', 'LE', 'CAPTURE');

-- ============================================
-- 八、活动 activity
-- ============================================
INSERT INTO `activity` (`activity_id`, `strategy_id`, `activity_name`, `activity_desc`, `activity_state`, `activity_begin_time`, `activity_end_time`) VALUES
(100301, 1001, '春季幸运大抽奖', '参与抽奖赢取丰厚奖品！每日签到还可获得额外次数', 'UNDERWAY', '2026-04-01 00:00:00', '2026-05-31 23:59:59');

-- ============================================
-- 九、活动充值SKU activity_sku
-- ============================================
INSERT INTO `activity_sku` (`sku_id`, `activity_id`, `count`, `stock_allocate`, `stock_surplus`) VALUES
(9011, 100301, 10, 1000, 1000),
(9012, 100301, 50,  500,  500);

-- ============================================
-- 十、交易定义 trade
-- ============================================
INSERT INTO `trade` (`trade_id`, `activity_id`, `trade_type`, `trade_point`, `trade_money`, `trade_value`, `trade_name`, `trade_desc`) VALUES
(1001, 100301, 'CONVERT_RAFFLE', 1,   NULL,  'sku_9011', '兑换抽奖次数', '消耗1积分兑换1次抽奖机会'),
(1002, 100301, 'CONVERT_AWARD',  200, NULL,  '104',      '兑换蓝牙耳机', '消耗200积分兑换蓝牙耳机'),
(1003, 100301, 'RECHARGE_POINT', 0,   '1.00','sku_9011', '充值积分',     '支付1.00元获得10积分'),
(1004, 100301, 'REWARD_POINT',   0,   NULL,  'SIGN',     '签到奖励积分', '每日签到奖励10积分');

-- ============================================
-- 十一、行为定义 behavior
-- ============================================
INSERT INTO `behavior` (`activity_id`, `behavior_type`, `behavior_name`, `reward_type`, `reward_value`, `reward_desc`) VALUES
(100301, 'SIGN',    '每日签到', 'POINT', '10',     '每日签到奖励10积分'),
(100301, 'SHARE',   '分享活动', 'POINT', '20',     '分享活动奖励20积分'),
(100301, 'COMMENT', '评论互动', 'SKU',   'sku_9011','评论奖励1次抽奖机会');

-- ============================================
-- 十二、admin 用户活动账户
-- ============================================
-- 主账户（给 admin 用户分配 100 积分用于测试）
DELETE FROM `activity_account` WHERE `user_id` = 'admin';
INSERT INTO `activity_account` (`user_id`, `activity_id`, `account_point`, `account_luck`, `day_limit`, `month_limit`, `total_allocate`, `total_surplus`) VALUES
('admin', 100301, 100, 0, 100, 3000, 100, 100);

-- 日账户
DELETE FROM `activity_account_day` WHERE `user_id` = 'admin';
INSERT INTO `activity_account_day` (`user_id`,`activity_id`,  `day_key`, `day_limit`, `day_allocate`, `day_surplus`) VALUES
('admin', 100301, '2026-04-07', 100, 100, 100);

-- 月账户
DELETE FROM `activity_account_month` WHERE `user_id` = 'admin';
INSERT INTO `activity_account_month` (`user_id`,`activity_id`, `month_key`, `month_limit`, `month_allocate`, `month_surplus`) VALUES
('admin', 100301, '2026-04', 3000, 100, 100);

-- ============================================
-- 十三、充值订单 recharge_order
-- ============================================
INSERT INTO `recharge_order_000` (`order_id`, `biz_id`, `activity_id`, `user_id`, `sku_id`, `count`, `recharge_state`, `recharge_time`) VALUES
('RCH20260401001', NULL, 100301, 'admin', 9011, 10, 'USED', '2026-04-01 10:00:00'),
('RCH20260405001', NULL, 100301, 'admin', 9012, 50, 'USED', '2026-04-05 14:30:00'),
('RCH20260407001', NULL, 100301, 'admin', 9011, 10, 'USED', '2026-04-07 09:00:00');

-- ============================================
-- 十四、交易订单 trade_order（兑换抽奖次数）
-- ============================================
INSERT INTO `trade_order_000` (`order_id`, `biz_id`, `user_id`, `trade_id`, `activity_id`, `trade_type`, `trade_state`, `trade_time`) VALUES
('TRD20260401001', NULL, 'admin', 1001, 100301, 'CONVERT_RAFFLE', 'USED',      '2026-04-01 10:05:00'),
('TRD20260401002', NULL, 'admin', 1001, 100301, 'CONVERT_RAFFLE', 'USED',      '2026-04-01 10:06:00'),
('TRD20260401003', NULL, 'admin', 1001, 100301, 'CONVERT_RAFFLE', 'CANCELLED', '2026-04-01 10:07:00'),
('TRD20260405001', NULL, 'admin', 1001, 100301, 'CONVERT_RAFFLE', 'USED',      '2026-04-05 14:35:00'),
('TRD20260405002', NULL, 'admin', 1001, 100301, 'CONVERT_RAFFLE', 'USED',      '2026-04-05 14:36:00');

-- ============================================
-- 十五、抽奖订单 raffle_order
-- ============================================
INSERT INTO `raffle_order_000` (`order_id`, `user_id`, `activity_id`, `strategy_id`, `raffle_time`, `raffle_state`) VALUES
('RFL20260401001', 'admin', 100301, 1001, '2026-04-01 10:10:00', 'USED'),
('RFL20260401002', 'admin', 100301, 1001, '2026-04-01 10:10:01', 'USED'),
('RFL20260405001', 'admin', 100301, 1001, '2026-04-05 14:40:00', 'USED'),
('RFL20260405002', 'admin', 100301, 1001, '2026-04-05 14:40:01', 'USED'),
('RFL20260405003', 'admin', 100301, 1001, '2026-04-05 14:40:02', 'USED');

-- ============================================
-- 十六、活动中奖记录 activity_award
-- ============================================
INSERT INTO `activity_award_000` (`user_id`, `activity_id`, `order_id`, `award_id`, `award_name`, `award_time`, `award_state`) VALUES
('admin', 100301, 'RFL20260401001', 101, '100积分',   '2026-04-01 10:10:00', 'USED'),
('admin', 100301, 'RFL20260401002', 103, '9折优惠券', '2026-04-01 10:10:01', 'CREATED'),
('admin', 100301, 'RFL20260405001', 102, '随机积分',  '2026-04-05 14:40:00', 'USED'),
('admin', 100301, 'RFL20260405002', 101, '100积分',   '2026-04-05 14:40:01', 'CREATED'),
('admin', 100301, 'RFL20260405003', 101, '100积分',   '2026-04-05 14:40:02', 'CREATED');

-- ============================================
-- 十七、用户奖品 user_award
-- ============================================
INSERT INTO `user_award_000` (`order_id`, `user_id`, `award_id`, `activity_id`, `award_source`, `award_name`, `award_desc`, `award_deadline`, `award_time`) VALUES
('RFL20260401002', 'admin', 103, 100301, 'RAFFLE',  '9折优惠券', '全场通用9折优惠', '2026-05-31 23:59:59', '2026-04-01 10:10:01'),
('RFL20260405001', 'admin', 102, 100301, 'RAFFLE',  '随机积分',  '获得随机积分奖励', NULL,                '2026-04-05 14:40:00');

-- ============================================
-- 十八、行为奖励订单 reward_order
-- ============================================
INSERT INTO `reward_order_000` (`order_id`, `biz_id`, `user_id`, `activity_id`, `behavior_type`, `reward_type`, `reward_value`, `reward_state`, `reward_desc`, `reward_time`) VALUES
('RWD20260401001', NULL, 'admin', 100301, 'SIGN',  'POINT', '10', 'USED',      '每日签到奖励10积分',   '2026-04-01 08:00:00'),
('RWD20260402001', NULL, 'admin', 100301, 'SIGN',  'POINT', '10', 'USED',      '每日签到奖励10积分',   '2026-04-02 09:00:00'),
('RWD20260403001', NULL, 'admin', 100301, 'SIGN',  'POINT', '10', 'USED',      '每日签到奖励10积分',   '2026-04-03 07:30:00'),
('RWD20260404001', NULL, 'admin', 100301, 'SIGN',  'POINT', '10', 'USED',      '每日签到奖励10积分',   '2026-04-04 08:15:00'),
('RWD20260405001', NULL, 'admin', 100301, 'SIGN',  'POINT', '10', 'USED',      '每日签到奖励10积分',   '2026-04-05 09:00:00'),
('RWD20260406001', NULL, 'admin', 100301, 'SIGN',  'POINT', '10', 'USED',      '每日签到奖励10积分',   '2026-04-06 10:00:00'),
('RWD20260407001', NULL, 'admin', 100301, 'SIGN',  'POINT', '10', 'USED',      '每日签到奖励10积分',   '2026-04-07 08:00:00'),
('RWD20260403002', NULL, 'admin', 100301, 'SHARE', 'POINT', '20', 'USED',      '分享活动奖励20积分',   '2026-04-03 12:00:00'),
('RWD20260406002', NULL, 'admin', 100301, 'SHARE', 'POINT', '20', 'USED',      '分享活动奖励20积分',   '2026-04-06 15:00:00');

-- ============================================
-- 十九、任务表 task
-- ============================================
INSERT INTO `task` (`user_id`, `message_id`, `topic`, `message`, `task_state`) VALUES
('admin', 'MSG20260401001', 'dispatch-behavior-reward',  '{"userId":"admin","activityId":100301,"behaviorType":"SIGN"}',  'DISTRIBUTED'),
('admin', 'MSG20260405001', 'dispatch-activity-award',   '{"userId":"admin","activityId":100301,"orderId":"RFL20260405001","awardId":102}', 'DISTRIBUTED'),
('admin', 'MSG20260407001', 'activity-sku-stock-empty',  '{"skuId":9011,"activityId":100301}', 'FAILED');
