package com.llyina.oj.api.user.feign;

import com.llyina.oj.api.user.dto.UserDTO;
import com.llyina.oj.api.user.dto.UserInnerDTO;
import com.llyina.oj.common.core.model.BaseResponse;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.Collection;
import java.util.List;

/**
 * 用户服务 Feign 接口
 */
@FeignClient(name = "oj-user", path = "/api/user/inner", contextId = "userFeignClient")
public interface UserFeignClient {

    /**
     * 根据 id 获取用户
     */
    @GetMapping("/get/id")
    BaseResponse<UserDTO> getUserById(@RequestParam("userId") Long userId);

    /**
     * 根据 id 列表获取用户列表
     */
    @GetMapping("/get/ids")
    BaseResponse<List<UserDTO>> listByIds(@RequestParam("idList") Collection<Long> idList);

    /**
     * 根据账号获取用户
     */
    @GetMapping("/get/account")
    BaseResponse<UserInnerDTO> getUserByUserAccount(@RequestParam("userAccount") String userAccount);

}
