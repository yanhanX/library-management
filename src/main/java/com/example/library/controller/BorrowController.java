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
// 导入图书业务
import com.example.library.service.BookService;
// 导入读者业务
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

/**
 * 借阅管理控制器：借书、还书、逾期列表、罚金缴纳。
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

    // 判断当前账号是否管理员
    private boolean isAdmin(HttpSession session) {
        // 取当前登录人
        User user = (User) session.getAttribute(LoginInterceptor.SESSION_USER);
        // 只有管理员为真
        return user != null && user.isAdmin();
    }

    // 管理员可通过 mine=1 只看自己，普通账号强制只看自己
    private Long scopeOperator(HttpSession session, Integer mine) {
        // 取当前登录人
        User user = (User) session.getAttribute(LoginInterceptor.SESSION_USER);
        // 未登录时由拦截器处理，这里返回空
        if (user == null) {
            // 空表示不加经办人条件
            return null;
        }
        // 普通账号永远只看自己的记录
        if (!user.isAdmin()) {
            // 返回本人编号
            return user.getId();
        }
        // 管理员勾选“只看我的”时按本人过滤，否则看全部
        return mine != null && mine == 1 ? user.getId() : null;
    }

    // 列表页
    @GetMapping("/list")
    public String list(@RequestParam(value = "keyword", required = false) String keyword,
                       @RequestParam(value = "status", required = false) Integer status,
                       @RequestParam(value = "mine", required = false) Integer mine,
                       @RequestParam(value = "page", defaultValue = "1") int page,
                       @RequestParam(value = "size", defaultValue = "10") int size,
                       HttpSession session, Model model) {
        // 计算数据范围：空表示全部，非空表示只看本人经办
        Long operatorId = scopeOperator(session, mine);
        // 分页查询
        PageResult<Borrow> result = borrowService.page(keyword, status, operatorId, page, size);
        // 入模型
        model.addAttribute("page", result);
        // 回填条件
        model.addAttribute("keyword", keyword);
        // 回填状态
        model.addAttribute("status", status);
        // 是否为“只看我的”
        model.addAttribute("mine", operatorId != null);
        // 页面标题随范围变化
        model.addAttribute("scopeTitle", operatorId != null ? "我的借阅" : "全部借阅");
        // 返回列表
        return "borrow/list";
    }

    // 借书表单：借书人固定为当前登录账号
    @GetMapping("/form")
    public String form(HttpSession session, Model model) {
        // 取当前登录人
        User user = (User) session.getAttribute(LoginInterceptor.SESSION_USER);
        // 按账号取得读者档案，没有则自动建立
        model.addAttribute("reader", readerService.getOrCreateForUser(user));
        // 图书下拉：只取在架且有可借册数
        model.addAttribute("books", bookService.listBorrowable());
        // 返回表单
        return "borrow/form";
    }

    // 提交借书：借书人由服务端从登录会话确定，不接受页面传入
    @PostMapping("/save")
    public String save(@RequestParam(value = "bookId", required = false) Long bookId,
                       HttpSession session, RedirectAttributes ra) {
        // 取当前登录人，既是借书人也是经办人
        User operator = (User) session.getAttribute(LoginInterceptor.SESSION_USER);
        // 执行借书
        try {
            // 按账号取得读者档案，避免页面伪造 readerId 代他人借书
            com.example.library.entity.Reader borrower = readerService.getOrCreateForUser(operator);
            // 调用业务，事务在 Service 内
            borrowService.borrow(bookId, borrower.getId(), operator == null ? null : operator.getId());
            // 成功提示
            ra.addFlashAttribute("msg", "借书成功，请提醒读者按时归还");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
            // 回到借书表单
            return "redirect:/borrow/form";
        }
        // 普通账号回“我的借阅”，管理员回全部列表
        return isAdmin(session) ? "redirect:/borrow/list" : "redirect:/borrow/list?mine=1";
    }

    // 还书
    @PostMapping("/return")
    public String giveBack(@RequestParam("id") Long id,
                           @RequestParam(value = "mine", defaultValue = "0") Integer mine,
                           HttpSession session, RedirectAttributes ra) {
        // 取当前登录人
        User operator = (User) session.getAttribute(LoginInterceptor.SESSION_USER);
        // 执行还书
        try {
            // 调用业务
            borrowService.giveBack(id, operator == null ? null : operator.getId(), isAdmin(session));
            // 成功提示
            ra.addFlashAttribute("msg", "归还成功");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
        }
        // 从“我的借阅”进来就回到我的，否则管理员回全部
        if (!isAdmin(session) || (mine != null && mine == 1)) {
            // 回我的借阅
            return "redirect:/borrow/list?mine=1";
        }
        // 管理员回全部列表
        return "redirect:/borrow/list";
    }

    // 逾期清单
    @GetMapping("/overdue")
    public String overdue(Model model) {
        // 查询逾期未还
        model.addAttribute("rows", borrowService.listOverdue());
        // 返回逾期页
        return "borrow/overdue";
    }

    // 罚金列表
    @GetMapping("/fine")
    public String fineList(@RequestParam(value = "status", required = false) Integer status,
                           @RequestParam(value = "mine", required = false) Integer mine,
                           @RequestParam(value = "page", defaultValue = "1") int page,
                           @RequestParam(value = "size", defaultValue = "10") int size,
                           HttpSession session, Model model) {
        // 计算数据范围
        Long operatorId = scopeOperator(session, mine);
        // 分页查询罚金
        PageResult<Fine> result = borrowService.pageFine(status, operatorId, page, size);
        // 入模型
        model.addAttribute("page", result);
        // 回填状态
        model.addAttribute("status", status);
        // 是否为“只看我的”
        model.addAttribute("mine", operatorId != null);
        // 页面标题随范围变化
        model.addAttribute("scopeTitle", operatorId != null ? "我的罚金" : "全部罚金");
        // 返回罚金页
        return "borrow/fine";
    }

    // 缴纳罚金
    @PostMapping("/fine/pay")
    public String payFine(@RequestParam("id") Long id,
                          @RequestParam(value = "mine", defaultValue = "0") Integer mine,
                          HttpSession session, RedirectAttributes ra) {
        // 执行缴纳
        try {
            // 调用业务
            // 取当前登录人用于归属校验
            User operator = (User) session.getAttribute(LoginInterceptor.SESSION_USER);
            // 非管理员只能缴纳自己的罚金
            borrowService.payFine(id, operator == null ? null : operator.getId(), isAdmin(session));
            // 成功提示
            ra.addFlashAttribute("msg", "罚金已登记缴纳");
        } catch (Exception e) {
            // 失败提示
            ra.addFlashAttribute("err", e.getMessage());
        }
        // 从“我的罚金”进来就回到我的，否则管理员回全部
        if (!isAdmin(session) || (mine != null && mine == 1)) {
            // 回我的罚金
            return "redirect:/borrow/fine?mine=1";
        }
        // 管理员回全部罚金
        return "redirect:/borrow/fine";
    }
}
