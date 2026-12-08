package com.example.library.controller;

// 导入读者实体
import com.example.library.entity.Reader;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入读者业务
import com.example.library.service.ReaderService;
// 导入参数校验结果
import org.springframework.validation.BindingResult;
// 导入校验注解
import javax.validation.Valid;
// 导入控制器注解
import org.springframework.stereotype.Controller;
// 导入模型
import org.springframework.ui.Model;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入请求映射注解
import org.springframework.web.bind.annotation.GetMapping;
// 导入请求映射注解
import org.springframework.web.bind.annotation.PostMapping;
// 导入路径变量注解
import org.springframework.web.bind.annotation.PathVariable;
// 导入请求映射注解
import org.springframework.web.bind.annotation.RequestMapping;
// 导入参数注解
import org.springframework.web.bind.annotation.RequestParam;
// 导入重定向参数
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/**
 * 读者管理控制器。
 */
@Controller
@RequestMapping("/reader")
public class ReaderController {

    // 注入读者业务
    @Autowired
    private ReaderService readerService;

    // 列表页
    @GetMapping("/list")
    public String list(@RequestParam(value = "keyword", required = false) String keyword,
                       @RequestParam(value = "status", required = false) Integer status,
                       @RequestParam(value = "page", defaultValue = "1") int page,
                       @RequestParam(value = "size", defaultValue = "10") int size,
                       Model model) {
        // 分页查询
        PageResult<Reader> result = readerService.page(keyword, status, page, size);
        // 结果入模型
        model.addAttribute("page", result);
        // 回填条件
        model.addAttribute("keyword", keyword);
        // 回填状态
        model.addAttribute("status", status);
        // 返回列表
        return "reader/list";
    }

    // 新增页
    @GetMapping("/form")
    public String addForm(Model model) {
        // 空对象
        model.addAttribute("reader", new Reader());
        // 返回表单
        return "reader/form";
    }

    // 修改页
    @GetMapping("/form/{id}")
    public String editForm(@PathVariable("id") Long id, Model model, RedirectAttributes ra) {
        // 查询读者
        Reader reader = readerService.getById(id);
        // 不存在提示
        if (reader == null) {
            // 闪存提示
            ra.addFlashAttribute("err", "读者不存在");
            // 回列表
            return "redirect:/reader/list";
        }
        // 入模型
        model.addAttribute("reader", reader);
        // 返回表单
        return "reader/form";
    }

    // 保存
    @PostMapping("/save")
    public String save(@Valid Reader reader, BindingResult binding, Model model, RedirectAttributes ra) {
        // 校验失败回显
        if (binding.hasErrors()) {
            // 汇总字段错误
            StringBuilder message = new StringBuilder();
            // 遍历错误
            for (org.springframework.validation.ObjectError error : binding.getAllErrors()) {
                // 追加提示
                message.append(error.getDefaultMessage()).append("；");
            }
            // 放入提示
            model.addAttribute("err", message.toString());
            // 返回表单
            return "reader/form";
        }
        // 是否新增
        boolean isAdd = reader.getId() == null;
        // 执行保存
        try {
            // 调用业务
            readerService.save(reader);
            // 成功提示
            ra.addFlashAttribute("msg", isAdd ? "新增读者成功" : "修改读者成功");
            // 回列表
            return "redirect:/reader/list";
        } catch (Exception e) {
            // 失败时回到表单
            model.addAttribute("err", e.getMessage());
            // 返回表单
            return "reader/form";
        }
    }

    // 删除
    @PostMapping("/delete")
    public String delete(@RequestParam("id") Long id, RedirectAttributes ra) {
        // 执行删除
        try {
            // 调用业务
            readerService.delete(id);
            // 成功提示
            ra.addFlashAttribute("msg", "删除成功");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
        }
        // 回列表
        return "redirect:/reader/list";
    }
}
