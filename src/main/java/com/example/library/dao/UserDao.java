package com.example.library.dao;

// 导入用户实体
import com.example.library.entity.User;
// 导入时间类型
import java.time.LocalDateTime;

/**
 * 用户数据访问接口。
 */
public interface UserDao {

    // 按登录账号查询用户，登录校验用
    User findByUsername(String username);

    // 按主键查询用户
    User findById(Long id);

    // 更新登录失败次数与锁定时间
    int updateFail(String username, int failCount, LocalDateTime lockUntil);

    // 登录成功后清零失败次数
    int resetFail(String username);

    // 更新密码密文与盐
    int updatePassword(Long id, String password, String salt);

    // 按邮箱查询，注册时做唯一性校验
    User findByEmail(String email);

    // 按身份证号查询，注册时做实名唯一性校验
    User findByIdCard(String idCard);

    // 按手机号查询，注册时做唯一性校验
    User findByPhone(String phone);

    // 新增用户，注册用，返回影响行数
    int insert(User user);

    // 绑定读者档案，注册时建立读者后回写
    int updateReaderId(Long userId, Long readerId);

    // 统计用户总数，注册页显示已有账号规模
    long countAll();
}
