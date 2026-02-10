package com.llyina.oj.user.controller;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.llyina.oj.api.user.dto.UserDTO;
import com.llyina.oj.api.user.dto.UserInnerDTO;
import com.llyina.oj.api.user.feign.UserFeignClient;
import com.llyina.oj.common.core.model.BaseResponse;
import com.llyina.oj.common.core.utils.ResultUtils;
import com.llyina.oj.user.domain.entity.User;
import com.llyina.oj.user.service.UserService;
import jakarta.annotation.Resource;
import org.springframework.beans.BeanUtils;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Collection;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 用户服务内部接口
 */
@RestController
@RequestMapping("/inner")
public class UserInnerController implements UserFeignClient {

    @Resource
    private UserService userService;

    @Override
    @GetMapping("/get/id")
    public BaseResponse<UserDTO> getUserById(@RequestParam("userId") Long userId) {
        User user = userService.getById(userId);
        if (user == null) {
            return ResultUtils.success(null);
        }
        UserDTO userDTO = new UserDTO();
        BeanUtils.copyProperties(user, userDTO);
        return ResultUtils.success(userDTO);
    }

    @Override
    @GetMapping("/get/ids")
    public BaseResponse<List<UserDTO>> listByIds(@RequestParam("idList") Collection<Long> idList) {
        List<User> userList = userService.listByIds(idList);
        List<UserDTO> userDTOList = userList.stream().map(user -> {
            UserDTO userDTO = new UserDTO();
            BeanUtils.copyProperties(user, userDTO);
            return userDTO;
        }).collect(Collectors.toList());
        return ResultUtils.success(userDTOList);
    }

    @Override
    @GetMapping("/get/account")
    public BaseResponse<UserInnerDTO> getUserByUserAccount(@RequestParam("userAccount") String userAccount) {
        QueryWrapper<User> queryWrapper = new QueryWrapper<>();
        queryWrapper.eq("user_account", userAccount);
        User user = userService.getOne(queryWrapper);
        if (user == null) {
            return ResultUtils.success(null);
        }
        UserInnerDTO userInnerDTO = new UserInnerDTO();
        BeanUtils.copyProperties(user, userInnerDTO);
        return ResultUtils.success(userInnerDTO);
    }
}
