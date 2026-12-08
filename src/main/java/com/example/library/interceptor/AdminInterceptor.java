package com.example.library.interceptor;

// 导入用户实体
import com.example.library.entity.User;
// 导入日志门面
import org.slf4j.Logger;
// 导入日志工厂
import org.slf4j.LoggerFactory;
// 导入拦截器接口
import org.springframework.web.servlet.HandlerInterceptor;
// 导入请求对象
import javax.servlet.http.HttpServletRequest;
// 导入响应对象
import javax.servlet.http.HttpServletResponse;
// 导入会话对象
import javax.servlet.http.HttpSession;

/**
 * 管理员权限拦截器：对删除、分类维护、统计报表等敏感入口做角色校验。
 * 普通馆员访问时直接返回 403 页面，而不是执行后报错。
 */
public class AdminInterceptor implements HandlerInterceptor {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(AdminInterceptor.class);

    // 控制器执行前回调
    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
            throws Exception {
        // 获取会话
        HttpSession session = request.getSession(false);
        // 取出登录用户
        User user = session == null ? null : (User) session.getAttribute(LoginInterceptor.SESSION_USER);
        // 用户存在且为管理员时放行
        if (user != null && user.isAdmin()) {
            // 继续执行
            return true;
        }
        // 记录越权访问尝试
        log.warn("越权访问被拦截: user={}, uri={}",
                user == null ? "anonymous" : user.getUsername(), request.getRequestURI());
        // 设置状态码 403 表示无权限
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        // 转发到统一的 403 页面，保留提示信息
        request.setAttribute("message", "当前账号没有该操作权限，请联系管理员。");
        // 使用请求转发，地址栏路径不变
        request.getRequestDispatcher("/WEB-INF/views/error/403.jsp").forward(request, response);
        // 中断处理链
        return false;
    }
}
