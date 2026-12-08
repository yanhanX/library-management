package com.example.library.common;

/**
 * 业务异常类：Service 层校验失败时抛出，由全局异常处理器转成页面提示。
 * 继承 RuntimeException，保证事务回滚生效。
 */
public class ServiceException extends RuntimeException {

    // 序列化版本号，避免反序列化告警
    private static final long serialVersionUID = 1L;

    // 错误提示信息，直接展示给用户
    private final String message;

    // 构造方法，传入业务提示
    public ServiceException(String message) {
        // 调用父类构造，便于日志打印堆栈
        super(message);
        // 保存提示信息
        this.message = message;
    }

    // 重写获取消息方法
    @Override
    public String getMessage() {
        // 返回业务提示
        return message;
    }
}
