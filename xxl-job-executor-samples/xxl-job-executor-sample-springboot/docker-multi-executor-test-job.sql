-- 在 xxl_job 数据库中执行一次，创建可在 Admin 页面手动触发的测试任务。
-- 任务使用自动注册执行器组，重复执行本脚本不会重复创建同名组和任务。

INSERT INTO `xxl_job_group`(`app_name`, `title`, `address_type`, `address_list`, `update_time`)
SELECT 'xxl-job-executor-multi', 'Docker 多执行器测试', 0, NULL, NOW()
WHERE NOT EXISTS (
    SELECT 1
    FROM `xxl_job_group`
    WHERE `app_name` = 'xxl-job-executor-multi'
);

SET @docker_multi_group_id := (
    SELECT `id`
    FROM `xxl_job_group`
    WHERE `app_name` = 'xxl-job-executor-multi'
    ORDER BY `id`
    LIMIT 1
);

INSERT INTO `xxl_job_info`(
    `job_group`, `job_desc`, `add_time`, `update_time`, `author`, `alarm_email`,
    `schedule_type`, `schedule_conf`, `misfire_strategy`, `executor_route_strategy`,
    `executor_handler`, `executor_param`, `executor_block_strategy`, `executor_timeout`,
    `executor_fail_retry_count`, `glue_type`, `glue_source`, `glue_remark`, `glue_updatetime`,
    `child_jobid`
)
SELECT @docker_multi_group_id, 'Docker 多执行器手动测试', NOW(), NOW(), 'XXL', '',
       'NONE', '', 'DO_NOTHING', 'ROUND',
       'dockerMultiExecutorTestHandler', 'manual-test', 'SERIAL_EXECUTION', 30,
       0, 'BEAN', '', 'Docker 多执行器测试任务', NOW(), ''
WHERE NOT EXISTS (
    SELECT 1
    FROM `xxl_job_info`
    WHERE `job_group` = @docker_multi_group_id
      AND `executor_handler` = 'dockerMultiExecutorTestHandler'
);
