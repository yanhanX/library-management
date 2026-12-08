package com.example.library.service;

// 导入用户实体
import com.example.library.entity.User;
// 导入注册表单
import com.example.library.entity.RegisterForm;

/**
 * 用户业务接口：登录校验、失败锁定、密码修改、自助注册。
 */
public interface UserService {

    // 登录校验：成功返回用户，失败抛出业务异常或返回 null
    User login(String username, String password);

    // 自助注册：校验唯一性与密码强度，写入加盐哈希，成功后返回新用户
    User register(RegisterForm form);

    // 统计已注册账号数，注册页展示
    long countUsers();

    // 按主键查询用户
    User getById(Long id);

    // 修改密码，需校验原密码
    void changePassword(Long userId, String oldPassword, String newPassword);
}
