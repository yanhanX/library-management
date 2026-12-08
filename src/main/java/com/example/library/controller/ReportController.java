package com.example.library.controller;

// 导入报表业务
import com.example.library.service.ReportService;
// 导入控制器注解
import org.springframework.stereotype.Controller;
// 导入模型
import org.springframework.ui.Model;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入请求映射注解
import org.springframework.web.bind.annotation.GetMapping;
// 导入请求映射注解
import org.springframework.web.bind.annotation.RequestMapping;
// 导入映射类型
import java.util.Map;

/**
 * 统计报表控制器，仅管理员可访问（由拦截器拦截 /report/**）。
 */
@Controller
@RequestMapping("/report")
public class ReportController {

    // 注入报表业务
    @Autowired
    private ReportService reportService;

    // 报表页
    @GetMapping("/index")
    public String index(Model model) {
        // 查询报表数据
        Map<String, Object> data = reportService.report();
        // 入模型
        model.addAttribute("data", data);
        // 返回报表视图
        return "report/index";
    }
}
