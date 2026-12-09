package com.example.library.controller;

// 导入分类实体
import com.example.library.entity.Category;
// 导入分类业务
import com.example.library.service.CategoryService;
// 导入模型
import org.springframework.ui.Model;
// 导入控制器注解
import org.springframework.stereotype.Controller;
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
 * 分类管理控制器：分类增删改查，仅管理员可进入（由拦截器限制）。
 */
@Controller
@RequestMapping("/category")
public class CategoryController {

    // 注入分类业务
    @Autowired
    private CategoryService categoryService;

    // 列表页：关键词 + 状态筛选 + 分页
    @GetMapping("/list")
    public String list(@RequestParam(value = "keyword", required = false) String keyword,
                       @RequestParam(value = "status", required = false) Integer status,
                       @RequestParam(value = "page", defaultValue = "1") int page,
                       @RequestParam(value = "size", defaultValue = "10") int size,
                       Model model) {
        // 分页查询分类
        com.example.library.common.PageResult<com.example.library.entity.Category> result =
                categoryService.page(keyword, status, page, size);
        // 分页结果入模型
        model.addAttribute("page", result);
        // 回填关键词
        model.addAttribute("keyword", keyword);
        // 回填状态
        model.addAttribute("status", status);
        // 返回列表视图
        return "category/list";
    }

    // 新增页
    @GetMapping("/form")
    public String addForm(Model model) {
        // 空对象
        model.addAttribute("category", new Category());
        // 返回表单
        return "category/form";
    }

    // 修改页
    @GetMapping("/form/{id}")
    public String editForm(@PathVariable("id") Long id, Model model, RedirectAttributes ra) {
        // 查询分类
        Category category = categoryService.getById(id);
        // 不存在时提示
        if (category == null) {
            // 闪存提示
            ra.addFlashAttribute("err", "分类不存在");
            // 回列表
            return "redirect:/category/list";
        }
        // 放入模型
        model.addAttribute("category", category);
        // 返回表单
        return "category/form";
    }

    // 保存
    @PostMapping("/save")
    public String save(Category category, Model model, RedirectAttributes ra) {
        // 是否为新增
        boolean isAdd = category.getId() == null;
        // 执行保存
        try {
            // 调用业务
            categoryService.save(category);
            // 成功提示
            ra.addFlashAttribute("msg", isAdd ? "新增分类成功" : "修改分类成功");
            // 回列表
            return "redirect:/category/list";
        } catch (Exception e) {
            // 失败时回表单保留内容
            model.addAttribute("err", e.getMessage());
            // 返回表单
            return "category/form";
        }
    }

    // 删除
    @PostMapping("/delete")
    public String delete(@RequestParam("id") Long id, RedirectAttributes ra) {
        // 执行删除
        try {
            // 调用业务
            categoryService.delete(id);
            // 成功提示
            ra.addFlashAttribute("msg", "删除成功");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
        }
        // 回列表
        return "redirect:/category/list";
    }
}
