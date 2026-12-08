package com.example.library.service.impl;

// 导入用户 DAO
import com.example.library.dao.UserDao;
// 导入业务接口
import com.example.library.service.LoginAttemptService;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入事务传播行为枚举
import org.springframework.transaction.annotation.Propagation;
// 导入事务注解
import org.springframework.transaction.annotation.Transactional;
// 导入服务注解
import org.springframework.stereotype.Service;
// 导入时间类型
import java.time.LocalDateTime;

/**
 * 登录失败计数实现，所有方法都开独立事务。
 */
@Service
public class LoginAttemptServiceImpl implements LoginAttemptService {

    // 注入用户 DAO
    @Autowired
    private UserDao userDao;

    // 记录失败次数，独立事务提交
    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW, rollbackFor = Exception.class)
    public void recordFail(String username, int failCount, LocalDateTime lockUntil) {
        // 更新失败次数与可能的锁定时间
        userDao.updateFail(username, failCount, lockUntil);
    }

    // 清零失败次数，独立事务提交
    @Override
    @Transactional(propagation = Propagation.REQUIRES_NEW, rollbackFor = Exception.class)
    public void reset(String username) {
        // 清零失败次数并解除锁定
        userDao.resetFail(username);
    }
}
