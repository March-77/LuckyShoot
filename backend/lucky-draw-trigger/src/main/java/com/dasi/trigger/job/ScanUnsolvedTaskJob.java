package com.dasi.trigger.job;

import com.dasi.domain.task.model.entity.TaskEntity;
import com.dasi.domain.task.model.type.TaskState;
import com.dasi.domain.task.service.scan.ITaskScan;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import javax.annotation.Resource;
import java.util.List;
import java.util.concurrent.ThreadPoolExecutor;
import java.util.stream.Collectors;

@Slf4j
@Component
public class ScanUnsolvedTaskJob {

    @Resource
    private ITaskScan taskScan;

    @Resource
    private ThreadPoolExecutor sendExecutor;

    @Scheduled(cron = "0/5 * * * * ?")
    public void scanUnsolvedTask() {
        try {
            List<TaskEntity> taskEntityList = taskScan.queryUnsolvedTask();
            if (taskEntityList == null || taskEntityList.isEmpty()) {
                log.debug("【扫描】没有发现未处理任务");
                return;
            }

            String messageIds = taskEntityList.stream()
                    .map(TaskEntity::getMessageId)
                    .collect(Collectors.joining(","));
            log.info("【扫描】发现未处理任务：messageIds={}", messageIds);

            for (TaskEntity taskEntity : taskEntityList) {
                sendExecutor.execute(() -> {
                    try {
                        taskScan.sendMessage(taskEntity);
                        log.info("【扫描】重新发送未完成任务成功：topic={}, messageId={}", taskEntity.getTopic(), taskEntity.getMessageId());
                    } catch (Exception e) {
                        taskEntity.setTaskState(TaskState.FAILED);
                        taskScan.updateTaskState(taskEntity);
                        log.error("【扫描】重新发送未完成任务失败：topic={}, messageId={}, error={}", taskEntity.getTopic(), taskEntity.getMessageId(), e.getMessage());
                    }
                });
            }
        } catch (Exception e) {
            log.error("【扫描】本次任务处理失败：error={}", e.getMessage());
        }
    }
}
