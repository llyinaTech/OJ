package com.llyina.oj.api.user.dto;

import lombok.Data;
import java.io.Serializable;

/**
 * 内部用户传输对象 (包含敏感信息)
 */
@Data
public class UserInnerDTO implements Serializable {

    private Long id;

    private String userAccount;

    private String userPassword;

    private String userName;

    private String userAvatar;

    private String userProfile;

    private String userRole;

    private static final long serialVersionUID = 1L;
}
