-- 创建库
create database if not exists db_oj;

-- 切换库
use db_oj;

-- 用户表
create table if not exists user
(
    id           bigint auto_increment comment 'id' primary key,
    user_account  varchar(256)                           not null comment '账号',
    user_password varchar(512)                           not null comment '密码',
    union_id      varchar(256)                           null comment '微信开放平台id',
    mp_open_id     varchar(256)                           null comment '公众号openId',
    user_name     varchar(256)                           null comment '用户昵称',
    user_avatar   varchar(1024)                          null comment '用户头像',
    user_profile  varchar(512)                           null comment '用户简介',
    user_role     varchar(256) default 'user'            not null comment '用户角色：user/admin/ban',
    create_time   datetime     default CURRENT_TIMESTAMP not null comment '创建时间',
    update_time   datetime     default CURRENT_TIMESTAMP not null on update CURRENT_TIMESTAMP comment '更新时间',
    is_delete     tinyint      default 0                 not null comment '是否删除',
    index idx_union_id (union_id)
) comment '用户' collate = utf8mb4_unicode_ci;

-- 角色表
create table if not exists role
(
    id          bigint auto_increment comment 'id' primary key,
    role_name    varchar(256)                           not null comment '角色名称',
    role_key     varchar(256)                           not null comment '角色权限字符串',
    role_sort    int          default 0                 not null comment '显示顺序',
    status      tinyint      default 0                 not null comment '角色状态（0正常 1停用）',
    create_time  datetime     default CURRENT_TIMESTAMP not null comment '创建时间',
    update_time  datetime     default CURRENT_TIMESTAMP not null on update CURRENT_TIMESTAMP comment '更新时间',
    is_delete    tinyint      default 0                 not null comment '是否删除'
) comment '角色' collate = utf8mb4_unicode_ci;

-- 菜单/权限表
create table if not exists menu
(
    id          bigint auto_increment comment 'id' primary key,
    menu_name    varchar(256)                           not null comment '菜单名称',
    parent_id    bigint       default 0                 not null comment '父菜单ID',
    order_num    int          default 0                 not null comment '显示顺序',
    path        varchar(256)                           null comment '路由地址',
    component   varchar(256)                           null comment '组件路径',
    query       varchar(256)                           null comment '路由参数',
    is_frame     int          default 1                 null comment '是否为外链（0是 1否）',
    is_cache     int          default 0                 null comment '是否缓存（0缓存 1不缓存）',
    menu_type    char(1)      default ''                null comment '菜单类型（M目录 C菜单 F按钮）',
    visible     char(1)      default '0'               null comment '菜单状态（0显示 1隐藏）',
    status      char(1)      default '0'               null comment '菜单状态（0正常 1停用）',
    perms       varchar(100)                           null comment '权限标识',
    icon        varchar(100) default '#'               null comment '菜单图标',
    create_time  datetime     default CURRENT_TIMESTAMP not null comment '创建时间',
    update_time  datetime     default CURRENT_TIMESTAMP not null on update CURRENT_TIMESTAMP comment '更新时间',
    is_delete    tinyint      default 0                 not null comment '是否删除'
) comment '菜单权限' collate = utf8mb4_unicode_ci;

-- 用户角色关联表
create table if not exists user_role
(
    user_id bigint not null comment '用户ID',
    role_id bigint not null comment '角色ID',
    primary key (user_id, role_id)
) comment '用户和角色关联表' collate = utf8mb4_unicode_ci;

-- 角色菜单关联表
create table if not exists role_menu
(
    role_id bigint not null comment '角色ID',
    menu_id bigint not null comment '菜单ID',
    primary key (role_id, menu_id)
) comment '角色和菜单关联表' collate = utf8mb4_unicode_ci;

-- ----------------------------
-- 初始化数据
-- ----------------------------

-- 1. 初始化角色
INSERT INTO role (id, role_name, role_key, role_sort, status) VALUES (1, '超级管理员', 'admin', 1, 0);
INSERT INTO role (id, role_name, role_key, role_sort, status) VALUES (2, '普通用户', 'user', 2, 0);

-- 2. 初始化用户 (admin/admin123)
-- 密码通常需要加密，这里仅作演示，实际应存储 BCrypt 加密后的密码
INSERT INTO user (id, user_account, user_password, user_name, user_role) VALUES (1, 'admin', 'admin123', '管理员', 'admin');

-- 3. 关联用户和角色
INSERT INTO user_role (user_id, role_id) VALUES (1, 1);
