package com.example.library.controller;

// 导入图书实体
import com.example.library.entity.Book;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入图书业务
import com.example.library.service.BookService;
// 导入分类业务，馆藏页需要分类下拉
import com.example.library.service.CategoryService;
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
// 导入参数注解
import org.springframework.web.bind.annotation.RequestParam;

/**
 * 馆藏浏览控制器：面向读者提供全部图书的只读清单，并标注每本书的借出状态。
 * 该页面不做增删改，任何已登录账号都能访问。
 */
@Controller
@RequestMapping("/catalog")
public class CatalogController {

    // 注入图书业务
    @Autowired
    private BookService bookService;
    // 注入分类业务，用于分类筛选
    @Autowired
    private CategoryService categoryService;

    // 馆藏清单
    @GetMapping("/list")
    public String list(@RequestParam(value = "keyword", required = false) String keyword,
                       @RequestParam(value = "categoryId", required = false) Long categoryId,
                       @RequestParam(value = "borrowState", required = false) Integer borrowState,
                       @RequestParam(value = "sort", defaultValue = "bookNo:asc") String sort,
                       @RequestParam(value = "page", defaultValue = "1") int page,
                       @RequestParam(value = "size", defaultValue = "12") int size,
                       Model model) {
        // 排序参数形如 title:asc，用冒号拆成字段与方向，缺少时回落到默认值
        String sortField = "bookNo";
        // 默认升序
        String sortDir = "asc";
        // 有值才解析
        if (sort != null && !sort.trim().isEmpty()) {
            // 按冒号拆分
            String[] parts = sort.split(":");
            // 至少要有字段名
            if (parts.length > 0 && !parts[0].trim().isEmpty()) {
                // 字段名
                sortField = parts[0].trim();
            }
            // 有方向时取第二个片段
            if (parts.length > 1 && !parts[1].trim().isEmpty()) {
                // 方向
                sortDir = parts[1].trim();
            }
        }
        // 分页查询馆藏，包含在架与下架的图书
        PageResult<Book> result = bookService.catalog(keyword, categoryId, borrowState, sortField, sortDir, page, size);
        // 结果入模型
        model.addAttribute("page", result);
        // 回填关键词
        model.addAttribute("keyword", keyword);
        // 回填分类
        model.addAttribute("categoryId", categoryId);
        // 回填补出状态
        model.addAttribute("borrowState", borrowState);
        // 回填组合后的排序值，供下拉框选中
        model.addAttribute("sort", sortField + ":" + sortDir);
        // 分类下拉数据
        model.addAttribute("categories", categoryService.listAll());
        // 返回馆藏视图
        return "catalog/list";
    }
}
