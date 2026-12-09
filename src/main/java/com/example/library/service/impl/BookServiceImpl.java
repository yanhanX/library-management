package com.example.library.service.impl;

// 导入图书实体
import com.example.library.entity.Book;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入业务异常
import com.example.library.common.ServiceException;
// 导入图书 DAO
import com.example.library.dao.BookDao;
// 导入目录 DAO
import com.example.library.dao.CategoryDao;
// 导入借阅 DAO
import com.example.library.dao.BorrowDao;
// 导入业务接口
import com.example.library.service.BookService;
// 导入日志门面
import org.slf4j.Logger;
// 导入日志工厂
import org.slf4j.LoggerFactory;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入服务注解
import org.springframework.stereotype.Service;
// 导入事务注解
import org.springframework.transaction.annotation.Transactional;
// 导入列表接口
import java.util.List;

/**
 * 图书业务实现：业务规则与事务边界都写在这一层，控制器只负责转发。
 */
@Service
public class BookServiceImpl implements BookService {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(BookServiceImpl.class);

    // 注入图书 DAO
    @Autowired
    private BookDao bookDao;
    // 注入分类 DAO，用于校验分类是否存在
    @Autowired
    private CategoryDao categoryDao;
    // 注入借阅 DAO，用于删除前校验关联
    @Autowired
    private BorrowDao borrowDao;

    // 分页查询
    @Override
    public PageResult<Book> page(String keyword, Long categoryId, Integer status, int pageNum, int pageSize) {
        // 页码小于 1 时修正为 1
        int page = pageNum < 1 ? 1 : pageNum;
        // 页大小限定在 5 到 50 之间，避免一次查全表
        int size = pageSize < 5 ? 10 : (pageSize > 50 ? 50 : pageSize);
        // 计算偏移量
        int offset = (page - 1) * size;
        // 先查总数
        long total = bookDao.count(keyword, categoryId, status);
        // 总页数
        int totalPages = total == 0 ? 1 : (int) ((total + size - 1) / size);
        // 页码超过总页数时回到最后一页
        if (page > totalPages) {
            // 修正页码
            page = totalPages;
            // 重新计算偏移量
            offset = (page - 1) * size;
        }
        // 查询当前页数据
        List<Book> rows = bookDao.findPage(keyword, categoryId, status, offset, size);
        // 组装分页结果
        return new PageResult<Book>(page, size, total, rows);
    }

    // 按主键查询
    @Override
    public Book getById(Long id) {
        // 查询并返回
        return bookDao.findById(id);
    }

    // 新增或修改
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void save(Book book) {
        // 图书编号统一去空格
        book.setBookNo(book.getBookNo() == null ? null : book.getBookNo().trim());
        // 书名去空格
        book.setTitle(book.getTitle() == null ? null : book.getTitle().trim());
        // 分类必须存在
        if (book.getCategoryId() == null || categoryDao.findById(book.getCategoryId()) == null) {
            // 抛出业务异常
            throw new ServiceException("所选分类不存在，请重新选择");
        }
        // 馆藏册数必须为正
        if (book.getTotalCount() == null || book.getTotalCount() < 1) {
            // 抛出业务异常
            throw new ServiceException("馆藏总册数必须大于 0");
        }
        // 状态默认在架
        if (book.getStatus() == null) {
            // 默认在架
            book.setStatus(1);
        }
        // 按编号查询是否已存在
        Book sameNo = bookDao.findByBookNo(book.getBookNo());
        // 新增时编号重复直接拒绝
        if (book.getId() == null) {
            // 判断重复
            if (sameNo != null) {
                // 提示编号重复
                throw new ServiceException("图书编号已存在：" + book.getBookNo());
            }
            // 新增时可借册数等于馆藏册数
            book.setAvailableCount(book.getTotalCount());
            // 执行插入
            bookDao.insert(book);
            // 记录日志
            log.info("新增图书成功: {}", book.getTitle());
            // 结束
            return;
        }
        // 修改时先查原记录
        Book old = bookDao.findById(book.getId());
        // 原记录不存在时提示
        if (old == null) {
            // 抛出异常
            throw new ServiceException("图书不存在或已被删除");
        }
        // 修改时编号不能与其他图书重复
        if (sameNo != null && !sameNo.getId().equals(book.getId())) {
            // 提示编号重复
            throw new ServiceException("图书编号已被其他图书占用：" + book.getBookNo());
        }
        // 已借出的册数 = 馆藏 - 可借
        int borrowed = old.getTotalCount() - old.getAvailableCount();
        // 新的馆藏册数不能少于已借出册数，否则库存会变成负数
        if (book.getTotalCount() < borrowed) {
            // 抛出提示
            throw new ServiceException("当前已借出 " + borrowed + " 册，馆藏总册数不能小于该值");
        }
        // 重新计算可借册数
        book.setAvailableCount(book.getTotalCount() - borrowed);
        // 执行更新
        bookDao.update(book);
        // 记录日志
        log.info("修改图书成功: id={}, title={}", book.getId(), book.getTitle());
    }

    // 删除图书
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long id) {
        // 查询图书
        Book book = bookDao.findById(id);
        // 不存在时提示
        if (book == null) {
            // 抛出异常
            throw new ServiceException("图书不存在或已被删除");
        }
        // 查询该图书的借阅记录数
        long total = borrowDao.countByBook(id);
        // 有借阅记录时不允许删除，避免破坏历史数据
        if (total > 0) {
            // 抛出提示
            throw new ServiceException("该图书存在 " + total + " 条借阅记录，不能删除，可改为下架");
        }
        // 执行删除
        bookDao.delete(id);
        // 记录日志
        log.info("删除图书成功: id={}, title={}", id, book.getTitle());
    }

    // 馆藏浏览分页，规则与图书分页一致，仅数据来源换成馆藏条件
    @Override
    public PageResult<Book> catalog(String keyword, Long categoryId, Integer borrowState,
                                   String sortField, String sortDir, int pageNum, int pageSize) {
        // 页码修正
        int page = pageNum < 1 ? 1 : pageNum;
        // 页大小限定在 5-50 之间
        int size = pageSize < 5 ? 12 : (pageSize > 50 ? 50 : pageSize);
        // 偏移量
        int offset = (page - 1) * size;
        // 总数
        long total = bookDao.countCatalog(keyword, categoryId, borrowState);
        // 总页数
        int totalPages = total == 0 ? 1 : (int) ((total + size - 1) / size);
        // 越界回退
        if (page > totalPages) {
            // 修正页码
            page = totalPages;
            // 重算偏移
            offset = (page - 1) * size;
        }
        // 查询数据
        List<Book> rows = bookDao.findCatalog(keyword, categoryId, borrowState, sortField, sortDir, offset, size);
        // 返回分页封装
        return new PageResult<Book>(page, size, total, rows);
    }

    // 查询可借图书
    @Override
    public List<Book> listBorrowable() {
        // 直接调用 DAO
        return bookDao.findBorrowable();
    }
}
