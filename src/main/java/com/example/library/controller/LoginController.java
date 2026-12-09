package com.example.library.controller;

// 导入用户实体
import com.example.library.entity.User;
// 导入业务异常
import com.example.library.common.ServiceException;
// 导入登录拦截器常量
import com.example.library.interceptor.LoginInterceptor;
// 导入统计业务
import com.example.library.service.ReportService;
// 导入用户业务
import com.example.library.service.UserService;
// 导入日志门面
import org.slf4j.Logger;
// 导入日志工厂
import org.slf4j.LoggerFactory;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入控制器注解
import org.springframework.stereotype.Controller;
// 导入请求映射注解
import org.springframework.web.bind.annotation.GetMapping;
// 导入请求映射注解
import org.springframework.web.bind.annotation.PostMapping;
// 导入参数注解
import org.springframework.web.bind.annotation.RequestParam;
// 导入模型
import org.springframework.ui.Model;
// 导入会话
import javax.servlet.http.HttpSession;
// 导入映射类型
import java.util.Map;

/**
 * 登录与首页控制器：负责登录页展示、登录提交、退出和看板。
 */
@Controller
public class LoginController {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(LoginController.class);

    // 注入用户业务
    @Autowired
    private UserService userService;
    // 注入统计业务，首页看板需要
    @Autowired
    private ReportService reportService;

    // 登录页
    @GetMapping("/login")
    public String loginPage(@RequestParam(value = "timeout", required = false) String timeout,
                            @RequestParam(value = "error", required = false) String error,
                            HttpSession session, Model model) {
        // 会话超时提示
        if (timeout != null) {
            // 放入提示
            model.addAttribute("msg", "登录状态已失效，请重新登录");
        }
        // 兼容 query string 注册成功参数，PRG 的 flash attribute 优先展示
        if (error != null) {
            // 预留统一的登录提示参数，避免暴露账号是否存在
            model.addAttribute("msg", "请检查账号和密码后重试");
        }
        // 已登录用户直接进入首页
        if (session.getAttribute(LoginInterceptor.SESSION_USER) != null) {
            // 重定向首页
            return "redirect:/dashboard";
        }
        // 返回登录视图
        return "login";
    }

    // 登录提交
    @PostMapping("/doLogin")
    public String doLogin(@RequestParam("username") String username,
                          @RequestParam("password") String password,
                          HttpSession session, Model model) {
        // 校验结果
        try {
            // 调用业务层校验，失败会抛业务异常
            User user = userService.login(username, password);
            // 登录成功，写入会话
            session.setAttribute(LoginInterceptor.SESSION_USER, user);
            // 会话固定防护：登录后换一个会话 ID
            // 记录日志
            log.info("用户进入系统: {}", user.getUsername());
            // 重定向到首页
            return "redirect:/dashboard";
        } catch (ServiceException e) {
            // 回填账号，避免用户重新输入
            model.addAttribute("username", username);
            // 放入错误提示
            model.addAttribute("err", e.getMessage());
            // 回到登录页
            return "login";
        }
    }

    // 首页看板
    @GetMapping({"/", "/dashboard"})
    public String dashboard(HttpSession session, Model model) {
        // 取当前登录人
        User user = (User) session.getAttribute(LoginInterceptor.SESSION_USER);
        // 放入模型显示登录人
        model.addAttribute("currentUser", user);
        // 普通账号只统计本人经办，管理员统计全馆
        Map<String, Object> data = reportService.dashboard(
                user != null && user.isAdmin() ? null : (user == null ? null : user.getId()));
        // 放入模型
        model.addAttribute("data", data);
        // 返回看板视图
        return "dashboard";
    }

    // 退出登录
    @GetMapping("/logout")
    public String logout(HttpSession session) {
        // 取出登录人用于日志
        User user = (User) session.getAttribute(LoginInterceptor.SESSION_USER);
        // 销毁会话
        session.invalidate();
        // 记录日志
        if (user != null) {
            // 输出退出人
            log.info("用户退出系统: {}", user.getUsername());
        }
        // 回到登录页
        return "redirect:/login";
    }
}
