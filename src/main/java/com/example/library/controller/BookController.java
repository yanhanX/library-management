package com.example.library.controller;

// 导入图书实体
import com.example.library.entity.Book;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入分类业务
import com.example.library.service.CategoryService;
// 导入图书业务
import com.example.library.service.BookService;
// 导入参数校验结果
import org.springframework.validation.BindingResult;
// 导入校验注解
import javax.validation.Valid;
// 导入控制器注解
import org.springframework.stereotype.Controller;
// 导入模型
import org.springframework.ui.Model;
// 导入请求映射注解
import org.springframework.web.bind.annotation.GetMapping;
// 导入请求映射注解
import org.springframework.web.bind.annotation.PostMapping;
// 导入路径变量注解
import org.springframework.web.bind.annotation.PathVariable;
// 导入参数注解
import org.springframework.web.bind.annotation.RequestMapping;
// 导入参数注解
import org.springframework.web.bind.annotation.RequestParam;
// 导入重定向参数
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;

/**
 * 图书管理控制器：只负责接收参数、调用业务、返回视图名。
 */
@Controller
@RequestMapping("/book")
public class BookController {

    // 注入图书业务
    @Autowired
    private BookService bookService;
    // 注入分类业务，表单需要分类下拉
    @Autowired
    private CategoryService categoryService;

    // 列表页，带条件检索与分页
    @GetMapping("/list")
    public String list(@RequestParam(value = "keyword", required = false) String keyword,
                       @RequestParam(value = "categoryId", required = false) Long categoryId,
                       @RequestParam(value = "status", required = false) Integer status,
                       @RequestParam(value = "page", defaultValue = "1") int page,
                       @RequestParam(value = "size", defaultValue = "10") int size,
                       Model model) {
        // 调用业务分页查询
        PageResult<Book> result = bookService.page(keyword, categoryId, status, page, size);
        // 查询结果放入模型
        model.addAttribute("page", result);
        // 回填查询条件
        model.addAttribute("keyword", keyword);
        // 回填分类条件
        model.addAttribute("categoryId", categoryId);
        // 回填状态条件
        model.addAttribute("status", status);
        // 分类下拉数据
        model.addAttribute("categories", categoryService.listEnabled());
        // 返回列表视图
        return "book/list";
    }

    // 新增页
    @GetMapping("/form")
    public String addForm(Model model) {
        // 空对象，表单绑定用
        model.addAttribute("book", new Book());
        // 分类下拉
        model.addAttribute("categories", categoryService.listEnabled());
        // 返回表单视图
        return "book/form";
    }

    // 修改页
    @GetMapping("/form/{id}")
    public String editForm(@PathVariable("id") Long id, Model model, RedirectAttributes ra) {
        // 查询图书
        Book book = bookService.getById(id);
        // 不存在时提示并回列表
        if (book == null) {
            // 闪存提示
            ra.addFlashAttribute("err", "图书不存在或已被删除");
            // 回列表
            return "redirect:/book/list";
        }
        // 放入模型
        model.addAttribute("book", book);
        // 分类下拉
        model.addAttribute("categories", categoryService.listEnabled());
        // 返回表单视图
        return "book/form";
    }

    // 保存，@Valid 做服务端校验
    @PostMapping("/save")
    public String save(@Valid Book book, BindingResult binding, Model model, RedirectAttributes ra) {
        // 校验不通过时回到表单，已填内容自动回显
        if (binding.hasErrors()) {
            // 汇总所有字段错误为一条提示
            StringBuilder message = new StringBuilder();
            // 遍历全部错误
            for (org.springframework.validation.ObjectError error : binding.getAllErrors()) {
                // 追加提示文字
                message.append(error.getDefaultMessage()).append("；");
            }
            // 放入错误提示
            model.addAttribute("err", message.toString());
            // 分类下拉需要重新准备
            model.addAttribute("categories", categoryService.listEnabled());
            // 返回表单
            return "book/form";
        }
        // 是否为新增，用于成功提示
        boolean isAdd = book.getId() == null;
        // 保存业务数据
        try {
            // 调用业务保存
            bookService.save(book);
            // 成功提示
            ra.addFlashAttribute("msg", isAdd ? "新增图书成功" : "修改图书成功");
        } catch (Exception e) {
            // 业务异常时直接回表单，保留已填内容并定位到出错字段
            model.addAttribute("err", e.getMessage());
            // 分类下拉需要重新准备
            model.addAttribute("categories", categoryService.listEnabled());
            // 返回表单
            return "book/form";
        }
        // 回列表
        return "redirect:/book/list";
    }

    // 删除
    @PostMapping("/delete")
    public String delete(@RequestParam("id") Long id, RedirectAttributes ra) {
        // 调用业务删除
        try {
            // 执行删除
            bookService.delete(id);
            // 成功提示
            ra.addFlashAttribute("msg", "删除成功");
        } catch (Exception e) {
            // 失败提示，例如存在借阅记录
            ra.addFlashAttribute("err", e.getMessage());
        }
        // 回列表
        return "redirect:/book/list";
    }
}
