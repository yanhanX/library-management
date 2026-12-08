package com.example.library.interceptor;

// 导入用户实体
import com.example.library.entity.User;
// 导入日志门面
import org.slf4j.Logger;
// 导入日志工厂
import org.slf4j.LoggerFactory;
// 导入 Spring 拦截器接口
import org.springframework.web.servlet.HandlerInterceptor;
// 导入请求对象
import javax.servlet.http.HttpServletRequest;
// 导入响应对象
import javax.servlet.http.HttpServletResponse;
// 导入会话对象
import javax.servlet.http.HttpSession;

/**
 * 登录拦截器：校验 Session 中是否存在登录用户。
 * 未登录时区分普通请求与 AJAX 请求：普通请求重定向到登录页并带提示，
 * AJAX 请求返回 401 JSON，避免页面出现空白或 500。
 */
public class LoginInterceptor implements HandlerInterceptor {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(LoginInterceptor.class);
    // Session 中保存登录用户的键名，全局统一
    public static final String SESSION_USER = "loginUser";

    // 控制器执行前回调
    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
            throws Exception {
        // 获取当前会话，不存在时不新建
        HttpSession session = request.getSession(false);
        // 从会话中取出登录用户
        User user = session == null ? null : (User) session.getAttribute(SESSION_USER);
        // 已登录直接放行
        if (user != null) {
            // 返回 true 表示继续执行
            return true;
        }
        // 记录未登录访问的路径，便于排查
        log.info("未登录访问被拦截: {}", request.getRequestURI());
        // 判断是否为 AJAX 请求
        String requestedWith = request.getHeader("X-Requested-With");
        // 异步请求返回 JSON 提示
        if ("XMLHttpRequest".equalsIgnoreCase(requestedWith)) {
            // 设置状态码 401 表示未认证
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            // 设置内容类型与编码
            response.setContentType("application/json;charset=UTF-8");
            // 输出统一提示
            response.getWriter().write("{\"code\":401,\"message\":\"登录已失效，请重新登录\"}");
            // 中断处理链
            return false;
        }
        // 普通请求重定向到登录页
        response.sendRedirect(request.getContextPath() + "/login?timeout=1");
        // 中断处理链
        return false;
    }
}
