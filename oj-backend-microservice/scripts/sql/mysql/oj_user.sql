CREATE TABLE user
(
    id          BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    username    VARCHAR(50)  NOT NULL UNIQUE COMMENT '登录账号',
    password    VARCHAR(255) NOT NULL COMMENT '密码（加密后）',
    nickname    VARCHAR(50) COMMENT '昵称',
    avatar      VARCHAR(255) COMMENT '头像URL',
    email       VARCHAR(100) COMMENT '邮箱',
    phone       VARCHAR(20) COMMENT '手机号',
    status      TINYINT  DEFAULT 1 COMMENT '账号状态：1 正常 0 禁用',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted     TINYINT  DEFAULT 0 COMMENT '逻辑删除：0 否 1 是'
) COMMENT ='用户表';

CREATE TABLE role
(
    id          BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '角色ID',
    role_code   VARCHAR(50) UNIQUE COMMENT '角色编码（ADMIN/USER）',
    role_name   VARCHAR(50) COMMENT '角色名称',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) COMMENT ='角色表';


CREATE TABLE user_role
(
    user_id BIGINT COMMENT '用户ID',
    role_id BIGINT COMMENT '角色ID',
    PRIMARY KEY (user_id, role_id)
) COMMENT ='用户角色关联表';
