package com.dasi.domain.strategy.service.chain.impl;

import com.dasi.domain.strategy.annotation.RuleModelConfig;
import com.dasi.domain.strategy.model.io.RuleCheckResult;
import com.dasi.domain.strategy.model.type.RuleCheckOutcome;
import com.dasi.domain.strategy.model.type.RuleModel;
import com.dasi.domain.strategy.repository.IStrategyRepository;
import lombok.extern.slf4j.Slf4j;
import org.apache.commons.lang3.StringUtils;
import org.springframework.stereotype.Component;

import javax.annotation.Resource;

@Slf4j
@Component
@RuleModelConfig(ruleModel = RuleModel.RULE_LOCK)
public class RuleLockChain extends AbstractStrategyChain {

    @Resource
    private IStrategyRepository strategyRepository;

    @Override
    public RuleCheckResult logic(String userId, Long strategyId) {
        // 1. 获取规则值（抽奖消耗的积分阈值）
        String ruleValue = strategyRepository.queryStrategyRuleValue(strategyId, RuleModel.RULE_LOCK.name());
        if (StringUtils.isBlank(ruleValue)) {
            return next().logic(userId, strategyId);
        }

        // 2. 解析积分阈值
        int pointThreshold = Integer.parseInt(ruleValue);

        // 3. 查询用户当前积分
        Long activityId = strategyRepository.queryActivityIdByStrategyId(strategyId);
        int accountPoint = strategyRepository.queryActivityAccountPoint(userId, activityId);

        // 4. 积分不足则锁定
        if (accountPoint < pointThreshold) {
            log.info("【抽奖】RULE_LOCK 拦截：userId={}, accountPoint={}, threshold={}", userId, accountPoint, pointThreshold);
            return RuleCheckResult.builder()
                    .ruleModel(RuleModel.RULE_LOCK)
                    .ruleCheckOutcome(RuleCheckOutcome.CAPTURE)
                    .isLock(true)
                    .build();
        }

        // 5. 积分充足，放行走下一条规则
        log.info("【抽奖】RULE_LOCK 放行：userId={}, accountPoint={}, threshold={}", userId, accountPoint, pointThreshold);
        return next().logic(userId, strategyId);
    }

}
