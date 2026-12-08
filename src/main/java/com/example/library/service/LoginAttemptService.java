package com.example.library.service;

// 导入时间类型
import java.time.LocalDateTime;

/**
 * 登录失败计数服务。
 * 单独拆出来的原因：登录方法本身带事务，失败时抛异常会让事务回滚，
 * 如果把失败次数写在同一个事务里，计数会被一起回滚掉。
 * 这里用 REQUIRES_NEW 开独立事务，保证计数与锁定时间必定落库。
 */
// 独立事务的登录计数接口，实现类为 LoginAttemptServiceImpl
public interface LoginAttemptService {

    // 记录一次登录失败，达到上限时写入锁定时间
    void recordFail(String username, int failCount, LocalDateTime lockUntil);

    // 登录成功后清零失败次数
    void reset(String username);
}
