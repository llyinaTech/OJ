CREATE TABLE submission
(
    id           BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '提交ID',
    user_id      BIGINT COMMENT '用户ID',
    question_id  BIGINT COMMENT '题目ID',
    language     VARCHAR(20) COMMENT '编程语言',
    code         MEDIUMTEXT COMMENT '提交代码',
    status       VARCHAR(30) COMMENT '判题状态：PENDING/RUNNING/AC/WA/TLE/MLE/CE',
    time_cost    INT COMMENT '耗时（ms）',
    memory_cost  INT COMMENT '内存消耗（MB）',
    judge_result TEXT COMMENT '判题详细结果（JSON）',
    create_time  DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间'
) COMMENT ='代码提交记录表';
