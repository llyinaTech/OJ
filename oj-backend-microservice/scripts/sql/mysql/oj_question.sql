CREATE TABLE question
(
    id           BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '题目ID',
    title        VARCHAR(200) NOT NULL COMMENT '题目标题',
    description  TEXT         NOT NULL COMMENT '题目描述（Markdown）',
    input_desc   TEXT COMMENT '输入描述',
    output_desc  TEXT COMMENT '输出描述',
    difficulty   TINYINT COMMENT '难度：1 简单 2 中等 3 困难',
    time_limit   INT COMMENT '时间限制（ms）',
    memory_limit INT COMMENT '内存限制（MB）',
    author_id    BIGINT COMMENT '创建人ID',
    status       TINYINT  DEFAULT 1 COMMENT '状态：1 上架 0 下架',
    create_time  DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time  DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted      TINYINT  DEFAULT 0 COMMENT '逻辑删除：0 否 1 是'
) COMMENT ='题目表';

CREATE TABLE tag
(
    id   BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '标签ID',
    name VARCHAR(50) UNIQUE COMMENT '标签名称'
) COMMENT ='题目标签表';

CREATE TABLE question_tag
(
    question_id BIGINT COMMENT '题目ID',
    tag_id      BIGINT COMMENT '标签ID',
    PRIMARY KEY (question_id, tag_id)
) COMMENT ='题目-标签关联表';


CREATE TABLE question_case
(
    id          BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用例ID',
    question_id BIGINT COMMENT '题目ID',
    input_data  TEXT COMMENT '输入数据',
    output_data TEXT COMMENT '期望输出',
    score       INT DEFAULT 0 COMMENT '该用例分值（OI赛制）'
) COMMENT ='题目测试用例表';
