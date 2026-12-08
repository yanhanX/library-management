package com.example.library.exception;

// 导入业务异常
import com.example.library.common.ServiceException;
// 导入日志门面
import org.slf4j.Logger;
// 导入日志工厂
import org.slf4j.LoggerFactory;
// 导入控制器增强注解
import org.springframework.web.bind.annotation.ControllerAdvice;
// 导入异常处理方法注解
import org.springframework.web.bind.annotation.ExceptionHandler;
// 导入视图模型
import org.springframework.web.servlet.ModelAndView;
// 导入请求对象
import javax.servlet.http.HttpServletRequest;

/**
 * 全局异常处理器：把业务异常与系统异常统一转成错误页，避免堆栈直接输出到浏览器。
 */
@ControllerAdvice
public class GlobalExceptionHandler {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(GlobalExceptionHandler.class);

    // 处理业务异常，提示信息可读
    @ExceptionHandler(ServiceException.class)
    public ModelAndView handleServiceException(ServiceException e, HttpServletRequest request) {
        // 记录业务异常，级别为 warn
        log.warn("业务异常: uri={}, message={}", request.getRequestURI(), e.getMessage());
        // 构建视图模型，指向业务提示页
        ModelAndView mv = new ModelAndView("error/business");
        // 放入提示信息
        mv.addObject("message", e.getMessage());
        // 放入返回地址，页面提供“返回上一页”按钮
        mv.addObject("backUrl", request.getHeader("Referer"));
        // 返回视图
        return mv;
    }

    // 处理数据库相关异常：库没起、库没导入、账号密码错、事务开启失败都会落到这里
    // DataAccessException 覆盖 SQL 执行失败，TransactionException 覆盖连接事务开启失败
    @ExceptionHandler({org.springframework.dao.DataAccessException.class,
            org.springframework.transaction.TransactionException.class,
            java.sql.SQLException.class})
    public ModelAndView handleDatabaseException(Exception e, HttpServletRequest request) {
        // 记录完整堆栈，便于管理员定位
        log.error("数据库异常: uri={}", request.getRequestURI(), e);
        // 构建 500 视图
        ModelAndView mv = new ModelAndView("error/500");
        // 给出可直接照做的排查提示
        mv.addObject("message", "数据库访问失败。请依次检查：① MySQL 服务是否已启动；"
                + "② 是否已导入 library_db（执行 db/library.sql）；"
                + "③ jdbc.properties 中的地址、账号、密码是否正确。");
        // 返回视图
        return mv;
    }

    // 处理其余未捕获异常
    @ExceptionHandler(Exception.class)
    public ModelAndView handleException(Exception e, HttpServletRequest request) {
        // 记录完整堆栈，便于排查
        log.error("系统异常: uri={}", request.getRequestURI(), e);
        // 构建视图模型，指向 500 页面
        ModelAndView mv = new ModelAndView("error/500");
        // 页面只显示概要，不暴露堆栈细节
        mv.addObject("message", "系统处理请求时出现异常，请稍后重试或联系管理员。");
        // 返回视图
        return mv;
    }
}
