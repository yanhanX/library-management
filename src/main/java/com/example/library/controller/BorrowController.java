package com.example.library.controller;

// 导入借阅实体
import com.example.library.entity.Borrow;
// 导入罚金实体
import com.example.library.entity.Fine;
// 导入用户实体
import com.example.library.entity.User;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入登录拦截器常量
import com.example.library.interceptor.LoginInterceptor;
// 导入借阅业务
import com.example.library.service.BorrowService;
// 导入图书业务，借书表单需要图书下拉
import com.example.library.service.BookService;
// 导入读者业务，借书表单需要读者下拉
import com.example.library.service.ReaderService;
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
// 导入请求映射注解
import org.springframework.web.bind.annotation.RequestMapping;
// 导入参数注解
import org.springframework.web.bind.annotation.RequestParam;
// 导入重定向参数
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
// 导入会话
import javax.servlet.http.HttpSession;
// 导入时间类型
import java.time.LocalDateTime;
// 导入日期格式化
import java.time.format.DateTimeFormatter;

/**
 * 借阅控制器。
 * 管理员负责办理借书、还书、逾期处理与罚金登记；
 * 读者只能查看自己的借阅与罚金记录。
 */
@Controller
@RequestMapping("/borrow")
public class BorrowController {

    // 注入借阅业务
    @Autowired
    private BorrowService borrowService;
    // 注入图书业务，借书表单需要图书下拉
    @Autowired
    private BookService bookService;
    // 注入读者业务，借书表单需要读者下拉
    @Autowired
    private ReaderService readerService;

    // 取当前登录人
    private User currentUser(HttpSession session) {
        // 会话中读取登录用户
        return (User) session.getAttribute(LoginInterceptor.SESSION_USER);
    }

    // 计算数据范围：管理员看全部返回空，读者返回自己的读者编号
    private Long scopeReader(HttpSession session) {
        // 取当前登录人
        User user = currentUser(session);
        // 未登录时由登录拦截器处理，这里按全部处理
        if (user == null) {
            // 空表示不加读者条件
            return null;
        }
        // 管理员看全部
        if (user.isAdmin()) {
            // 空表示不加读者条件
            return null;
        }
        // 读者只能看自己绑定的档案
        return user.getReaderId();
    }

    // 借阅列表：管理员看全部，读者看自己
    @GetMapping("/list")
    public String list(@RequestParam(value = "keyword", required = false) String keyword,
                       @RequestParam(value = "status", required = false) Integer status,
                       @RequestParam(value = "page", defaultValue = "1") int page,
                       @RequestParam(value = "size", defaultValue = "10") int size,
                       HttpSession session, Model model) {
        // 计算数据范围
        Long readerId = scopeReader(session);
        // 分页查询
        PageResult<Borrow> result = borrowService.page(keyword, status, readerId, page, size);
        // 入模型
        model.addAttribute("page", result);
        // 回填条件
        model.addAttribute("keyword", keyword);
        // 回填状态
        model.addAttribute("status", status);
        // 是否为读者视角
        model.addAttribute("readerScope", readerId != null);
        // 页面标题随角色变化
        model.addAttribute("scopeTitle", readerId != null ? "我的借阅" : "借阅管理");
        // 返回列表
        return "borrow/list";
    }

    // 借书表单：由管理员代读者办理
    @GetMapping("/form")
    public String form(Model model) {
        // 读者下拉：只取状态正常的读者
        model.addAttribute("readers", readerService.listActive());
        // 图书下拉：只取在架且有可借册数
        model.addAttribute("books", bookService.listBorrowable());
        // 返回表单
        return "borrow/form";
    }

    // 提交借书：管理员选择读者与图书
    @PostMapping("/save")
    public String save(@RequestParam(value = "readerId", required = false) Long readerId,
                       @RequestParam(value = "bookId", required = false) Long bookId,
                       HttpSession session, RedirectAttributes ra) {
        // 取当前登录人作为经办人
        User operator = currentUser(session);
        // 执行借书
        try {
            // 调用业务，事务在 Service 内
            borrowService.borrow(bookId, readerId, operator == null ? null : operator.getId());
            // 成功提示
            ra.addFlashAttribute("msg", "借书成功，请提醒读者按时归还");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
            // 回到借书表单
            return "redirect:/borrow/form";
        }
        // 回借阅列表
        return "redirect:/borrow/list";
    }

    // 还书：管理员办理
    @PostMapping("/return")
    public String giveBack(@RequestParam("id") Long id, HttpSession session, RedirectAttributes ra) {
        // 取当前登录人作为经办人
        User operator = currentUser(session);
        // 执行还书
        try {
            // 调用业务
            borrowService.giveBack(id, operator == null ? null : operator.getId());
            // 成功提示
            ra.addFlashAttribute("msg", "归还成功");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
        }
        // 回借阅列表
        return "redirect:/borrow/list";
    }

    // 编辑应还日期
    @GetMapping("/edit")
    public String edit(@RequestParam("id") Long id, Model model, RedirectAttributes ra) {
        // 查询记录
        Borrow borrow = borrowService.getById(id);
        // 不存在时回列表
        if (borrow == null) {
            // 闪存提示
            ra.addFlashAttribute("err", "借阅记录不存在");
            // 回列表
            return "redirect:/borrow/list";
        }
        // 记录入模型
        model.addAttribute("borrow", borrow);
        // 应还日期格式化为 datetime-local 需要的文本
        model.addAttribute("dueTimeText", borrow.getDueTime() == null ? ""
                : borrow.getDueTime().format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm")));
        // 返回编辑页
        return "borrow/edit";
    }

    // 保存应还日期
    @PostMapping("/update")
    public String update(@RequestParam("id") Long id,
                         @RequestParam(value = "dueTime", required = false) String dueTime,
                         RedirectAttributes ra) {
        // 执行修改
        try {
            // 解析日期，空值交给业务层报错
            LocalDateTime parsed = (dueTime == null || dueTime.trim().isEmpty())
                    ? null : LocalDateTime.parse(dueTime);
            // 调用业务
            borrowService.updateDueTime(id, parsed);
            // 成功提示
            ra.addFlashAttribute("msg", "应还日期已更新");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", "保存失败：" + e.getMessage());
        }
        // 回列表
        return "redirect:/borrow/list";
    }

    // 删除借阅记录
    @PostMapping("/delete")
    public String delete(@RequestParam("id") Long id, RedirectAttributes ra) {
        // 执行删除
        try {
            // 调用业务
            borrowService.delete(id);
            // 成功提示
            ra.addFlashAttribute("msg", "借阅记录已删除");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
        }
        // 回列表
        return "redirect:/borrow/list";
    }

    // 逾期清单：管理员处理
    @GetMapping("/overdue")
    public String overdue(Model model) {
        // 查询逾期未还
        model.addAttribute("rows", borrowService.listOverdue());
        // 返回逾期页
        return "borrow/overdue";
    }

    // 罚金列表：管理员看全部，读者看自己
    @GetMapping("/fine")
    public String fineList(@RequestParam(value = "status", required = false) Integer status,
                           @RequestParam(value = "page", defaultValue = "1") int page,
                           @RequestParam(value = "size", defaultValue = "10") int size,
                           HttpSession session, Model model) {
        // 计算数据范围
        Long readerId = scopeReader(session);
        // 分页查询罚金
        PageResult<Fine> result = borrowService.pageFine(status, readerId, page, size);
        // 入模型
        model.addAttribute("page", result);
        // 回填状态
        model.addAttribute("status", status);
        // 是否为读者视角
        model.addAttribute("readerScope", readerId != null);
        // 页面标题随角色变化
        model.addAttribute("scopeTitle", readerId != null ? "我的罚金" : "罚金管理");
        // 返回罚金页
        return "borrow/fine";
    }

    // 缴纳罚金：管理员登记
    @PostMapping("/fine/pay")
    public String payFine(@RequestParam("id") Long id, RedirectAttributes ra) {
        // 执行缴纳
        try {
            // 调用业务
            borrowService.payFine(id);
            // 成功提示
            ra.addFlashAttribute("msg", "罚金已登记缴纳");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
        }
        // 回罚金列表
        return "redirect:/borrow/fine";
    }
}
