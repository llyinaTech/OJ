package com.llyina.oj.api.user.dto;

import lombok.Data;

import java.io.Serializable;

/**
 * 用户信息 DTO (脱敏后)
 */
@Data
public class UserDTO implements Serializable {

    /**
     * id
     */
    private Long id;

    /**
     * 用户昵称
     */
    private String userName;

    /**
     * 用户头像
     */
    private String userAvatar;

    /**
     * 用户简介
     */
    private String userProfile;

    /**
     * 用户角色: user, admin
     */
    private String userRole;

    private static final long serialVersionUID = 1L;
}
