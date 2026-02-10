package com.llyina.oj.auth.controller;

import cn.dev33.satoken.stp.StpUtil;
import com.llyina.oj.api.user.dto.UserDTO;
import com.llyina.oj.api.user.dto.UserInnerDTO;
import com.llyina.oj.api.user.feign.UserFeignClient;
import com.llyina.oj.auth.model.dto.UserLoginRequest;
import com.llyina.oj.common.core.exception.BusinessException;
import com.llyina.oj.common.core.exception.ErrorCode;
import com.llyina.oj.common.core.model.BaseResponse;
import com.llyina.oj.common.core.utils.ResultUtils;
import io.swagger.v3.oas.annotations.Operation;
import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpServletRequest;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.BeanUtils;
import org.springframework.util.DigestUtils;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/")
public class AuthController {

    @Resource
    private UserFeignClient userFeignClient;
    
    // 盐值，混淆密码
    private static final String SALT = "llyina";

    /**
     * 用户登录
     */
    @PostMapping("/login")
    public BaseResponse<UserDTO> userLogin(@RequestBody UserLoginRequest userLoginRequest, HttpServletRequest request) {
        if (userLoginRequest == null) {
            throw new BusinessException(ErrorCode.PARAMS_ERROR);
        }
        String userAccount = userLoginRequest.getUserAccount();
        String userPassword = userLoginRequest.getUserPassword();
        if (StringUtils.isAnyBlank(userAccount, userPassword)) {
            throw new BusinessException(ErrorCode.PARAMS_ERROR);
        }
        // 1. 远程调用 oj-user 查询用户信息
        BaseResponse<UserInnerDTO> response = userFeignClient.getUserByUserAccount(userAccount);
        if (response == null || response.getData() == null) {
            throw new BusinessException(ErrorCode.PARAMS_ERROR, "用户不存在");
        }
        UserInnerDTO user = response.getData();
        
        // 2. 校验密码
        String encryptPassword = DigestUtils.md5DigestAsHex((SALT + userPassword).getBytes());
        if (!user.getUserPassword().equals(encryptPassword)) {
            throw new BusinessException(ErrorCode.PARAMS_ERROR, "用户名或密码错误");
        }
        
        // 3. 记录用户登录态
        StpUtil.login(user.getId());

        // 4. 返回脱敏后的 UserDTO
        UserDTO userDTO = new UserDTO();
        BeanUtils.copyProperties(user, userDTO);
        
        return ResultUtils.success(userDTO);
    }

    /**
     * 用户注销
     */
    @PostMapping("/logout")
    @Operation(summary = "用户注销")
    public BaseResponse<Boolean> userLogout(HttpServletRequest request) {
        StpUtil.logout();
        return ResultUtils.success(true);
    }
}
