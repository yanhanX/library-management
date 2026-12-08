package com.example.library.controller;

// 导入注册表单
import com.example.library.entity.RegisterForm;
// 导入业务异常
import com.example.library.common.ServiceException;
// 导入用户业务
import com.example.library.service.UserService;
// 导入日志门面
import org.slf4j.Logger;
// 导入日志工厂
import org.slf4j.LoggerFactory;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入校验注解
import javax.validation.Valid;
// 导入参数校验结果
import org.springframework.validation.BindingResult;
// 导入控制器注解
import org.springframework.stereotype.Controller;
// 导入模型
import org.springframework.ui.Model;
// 导入请求映射注解
import org.springframework.web.bind.annotation.GetMapping;
// 导入请求映射注解
import org.springframework.web.bind.annotation.PostMapping;
// 导入重定向参数
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
// 导入会话
import javax.servlet.http.HttpSession;
// 导入登录拦截器常量
import com.example.library.interceptor.LoginInterceptor;

/**
 * 自助注册控制器：公开访问，不需要登录（已在拦截器中放行）。
 */
@Controller
public class RegisterController {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(RegisterController.class);

    // 注入用户业务
    @Autowired
    private UserService userService;

    // 注册页
    @GetMapping("/register")
    public String registerPage(HttpSession session, Model model) {
        // 已登录用户不需要注册，直接进首页
        if (session.getAttribute(LoginInterceptor.SESSION_USER) != null) {
            // 重定向看板
            return "redirect:/dashboard";
        }
        // 空表单对象，供 JSP 绑定与回显
        model.addAttribute("form", new RegisterForm());
        // 展示已注册账号数，让页面有真实数据
        model.addAttribute("userCount", userService.countUsers());
        // 返回注册视图
        return "register";
    }

    // 注册提交
    @PostMapping("/doRegister")
    public String doRegister(@Valid RegisterForm form, BindingResult binding,
                             Model model, RedirectAttributes ra) {
        // 注解校验失败时回到表单，已填内容自动回显
        if (binding.hasErrors()) {
            // 汇总字段错误为一条提示
            StringBuilder message = new StringBuilder();
            // 遍历全部错误
            for (org.springframework.validation.ObjectError error : binding.getAllErrors()) {
                // 追加提示文字
                message.append(error.getDefaultMessage()).append("；");
            }
            // 放入错误提示
            model.addAttribute("err", message.toString());
            // 回填表单，保留用户已填内容
            model.addAttribute("form", form);
            // 补充账号规模
            model.addAttribute("userCount", userService.countUsers());
            // 返回注册页并保留填写内容
            return "register";
        }
        // 业务校验与落库
        try {
            // 调用业务注册
            userService.register(form);
            // 注册成功后带提示跳转到登录页
            ra.addFlashAttribute("ok", "注册成功，请使用新账号登录");
            // 重定向到登录页
            return "redirect:/login";
        } catch (ServiceException e) {
            // 业务异常：账号或邮箱重复、密码不一致等
            model.addAttribute("err", e.getMessage());
            // 回填表单，保留账号与姓名
            model.addAttribute("form", form);
            // 补充账号规模
            model.addAttribute("userCount", userService.countUsers());
            // 回注册页
            return "register";
        } catch (Exception e) {
            // 兜底：记录堆栈，页面只给友好提示
            log.error("注册异常", e);
            // 通用提示
            model.addAttribute("err", "注册失败，请稍后重试或联系管理员");
            // 回填表单
            model.addAttribute("form", form);
            // 补充账号规模
            model.addAttribute("userCount", userService.countUsers());
            // 回注册页
            return "register";
        }
    }
}
