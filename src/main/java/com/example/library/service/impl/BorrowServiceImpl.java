package com.example.library.service.impl;

// 导入借阅实体
import com.example.library.entity.Book;
// 导入读者实体
import com.example.library.entity.Borrow;
// 导入罚金实体
import com.example.library.entity.Fine;
// 导入读者实体
import com.example.library.entity.Reader;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入业务异常
import com.example.library.common.ServiceException;
// 导入图书 DAO
import com.example.library.dao.BookDao;
// 导入借阅 DAO
import com.example.library.dao.BorrowDao;
// 导入罚金 DAO
import com.example.library.dao.FineDao;
// 导入读者 DAO
import com.example.library.dao.ReaderDao;
// 导入业务接口
import com.example.library.service.BorrowService;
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
// 导入金额类型
import java.math.BigDecimal;
// 导入时间类型
import java.time.Duration;
// 导入时间类型
import java.time.LocalDateTime;
// 导入列表接口
import java.util.List;

/**
 * 借阅业务实现：借书、还书是本项目唯一的业务流转链路。
 * 借书需要同时扣减库存并新增记录，还书需要同时回写库存、修改状态、生成罚金，
 * 任何一步失败都必须整体回滚，所以两个方法都标注 rollbackFor = Exception.class。
 */
@Service
public class BorrowServiceImpl implements BorrowService {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(BorrowServiceImpl.class);
    // 借阅期限（天）
    private static final int LOAN_DAYS = 30;
    // 逾期罚金单价（元/天）
    private static final BigDecimal FINE_PER_DAY = new BigDecimal("0.50");

    // 注入借阅 DAO
    @Autowired
    private BorrowDao borrowDao;
    // 注入图书 DAO
    @Autowired
    private BookDao bookDao;
    // 注入读者 DAO
    @Autowired
    private ReaderDao readerDao;
    // 注入罚金 DAO
    @Autowired
    private FineDao fineDao;

    // 分页查询借阅记录
    @Override
    public PageResult<Borrow> page(String keyword, Integer status, Long readerId, int pageNum, int pageSize) {
        // 先把到期未还的记录标记为逾期，保证列表状态准确
        borrowDao.markOverdue();
        // 页码修正
        int page = pageNum < 1 ? 1 : pageNum;
        // 页大小限定
        int size = pageSize < 5 ? 10 : (pageSize > 50 ? 50 : pageSize);
        // 偏移量
        int offset = (page - 1) * size;
        // 总数
        long total = borrowDao.count(keyword, status, readerId);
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
        List<Borrow> rows = borrowDao.findPage(keyword, status, readerId, offset, size);
        // 返回分页封装
        return new PageResult<Borrow>(page, size, total, rows);
    }

    // 借书
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void borrow(Long bookId, Long readerId, Long operatorId) {
        // 图书编号与读者编号必填
        if (bookId == null || readerId == null) {
            // 抛出异常
            throw new ServiceException("请选择图书与读者");
        }
        // 查询图书
        Book book = bookDao.findById(bookId);
        // 图书不存在
        if (book == null) {
            // 抛出异常
            throw new ServiceException("图书不存在");
        }
        // 图书必须处在架状态
        if (book.getStatus() == null || book.getStatus() != 1) {
            // 抛出异常
            throw new ServiceException("《" + book.getTitle() + "》已下架，不能借阅");
        }
        // 可借册数必须大于 0
        if (book.getAvailableCount() == null || book.getAvailableCount() < 1) {
            // 抛出异常
            throw new ServiceException("《" + book.getTitle() + "》暂无可借册数");
        }
        // 查询读者
        Reader reader = readerDao.findById(readerId);
        // 读者不存在
        if (reader == null) {
            // 抛出异常
            throw new ServiceException("读者不存在");
        }
        // 挂失读者不能借书
        if (reader.getStatus() == null || reader.getStatus() != 1) {
            // 抛出异常
            throw new ServiceException("读者" + reader.getName() + "已挂失，不能借阅");
        }
        // 在借册数
        long borrowing = borrowDao.countActiveByReader(readerId);
        // 超出借阅额度
        if (reader.getMaxBorrow() != null && borrowing >= reader.getMaxBorrow()) {
            // 抛出异常
            throw new ServiceException("读者" + reader.getName() + "已达可借上限 " + reader.getMaxBorrow() + " 册");
        }
        // 未缴罚金超过 10 元时限制继续借阅
        BigDecimal unpaid = fineDao.sumUnpaidByReader(readerId);
        // 判断金额
        if (unpaid.compareTo(new BigDecimal("10.00")) > 0) {
            // 抛出提示
            throw new ServiceException("读者未缴罚金 " + unpaid + " 元，请先缴纳后再借阅");
        }
        // 同一本书未归还时不能重复借
        if (borrowDao.countActiveByBookAndReader(bookId, readerId) > 0) {
            // 抛出提示
            throw new ServiceException("该读者已借阅《" + book.getTitle() + "》且尚未归还");
        }
        // 扣减库存，返回 0 说明被其他请求抢先借完
        int affected = bookDao.decreaseAvailable(bookId);
        // 判断扣减结果
        if (affected == 0) {
            // 抛出让事务回滚
            throw new ServiceException("《" + book.getTitle() + "》已被借完，请刷新后重试");
        }
        // 组装借阅记录
        Borrow borrow = new Borrow();
        // 图书编号
        borrow.setBookId(bookId);
        // 读者编号
        borrow.setReaderId(readerId);
        // 借出时间取当前
        borrow.setBorrowTime(LocalDateTime.now());
        // 应还时间 = 当前 + 借期
        borrow.setDueTime(LocalDateTime.now().plusDays(LOAN_DAYS));
        // 初始状态为借出中
        borrow.setStatus(0);
        // 初始罚金为 0
        borrow.setFineAmount(BigDecimal.ZERO);
        // 经办人
        borrow.setOperatorId(operatorId);
        // 插入记录
        borrowDao.insert(borrow);
        // 记录日志
        log.info("借书成功: bookId={}, readerId={}, operatorId={}", bookId, readerId, operatorId);
    }

    // 还书
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void giveBack(Long borrowId, Long operatorId) {
        // 借阅记录必填
        if (borrowId == null) {
            // 抛出异常
            throw new ServiceException("请选择要归还的借阅记录");
        }
        // 查询记录
        Borrow borrow = borrowDao.findById(borrowId);
        // 记录不存在
        if (borrow == null) {
            // 抛出异常
            throw new ServiceException("借阅记录不存在");
        }
        // 已归还的记录不能重复归还
        if (borrow.getStatus() != null && borrow.getStatus() == 1) {
            // 抛出异常
            throw new ServiceException("该记录已归还，不能重复操作");
        }
        // 当前时间
        LocalDateTime now = LocalDateTime.now();
        // 逾期天数：应还时间早于当前才算逾期
        long overdueDays = 0L;
        // 判断是否逾期
        if (borrow.getDueTime() != null && borrow.getDueTime().isBefore(now)) {
            // 计算相隔天数
            overdueDays = Duration.between(borrow.getDueTime(), now).toDays();
            // 至少算 1 天
            if (overdueDays < 1) {
                // 修正为 1
                overdueDays = 1;
            }
        }
        // 计算罚金
        BigDecimal fine = FINE_PER_DAY.multiply(BigDecimal.valueOf(overdueDays));
        // 更新记录：写归还时间、状态改已还、记录罚金
        int affected = borrowDao.updateReturn(borrowId, now, fine);
        // 返回 0 说明状态已被其他请求修改
        if (affected == 0) {
            // 抛出让事务回滚
            throw new ServiceException("该记录状态已变化，请刷新后重试");
        }
        // 库存加回
        bookDao.increaseAvailable(borrow.getBookId());
        // 有罚金时生成罚金记录
        if (fine.compareTo(BigDecimal.ZERO) > 0) {
            // 组装罚金对象
            Fine fineRecord = new Fine();
            // 借阅记录
            fineRecord.setBorrowId(borrowId);
            // 读者
            fineRecord.setReaderId(borrow.getReaderId());
            // 金额
            fineRecord.setAmount(fine);
            // 原因
            fineRecord.setReason("逾期 " + overdueDays + " 天归还《" + borrow.getBookTitle() + "》");
            // 状态未缴
            fineRecord.setStatus(0);
            // 插入罚金
            fineDao.insert(fineRecord);
        }
        // 记录日志
        log.info("还书成功: borrowId={}, 逾期 {} 天, 罚金 {}, operatorId={}", borrowId, overdueDays, fine, operatorId);
    }

    // 按主键查询
    @Override
    public Borrow getById(Long id) {
        // 调用 DAO
        return borrowDao.findById(id);
    }

    // 修改应还日期
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateDueTime(Long borrowId, LocalDateTime dueTime) {
        // 主键与日期必填
        if (borrowId == null || dueTime == null) {
            // 抛出提示
            throw new ServiceException("请选择借阅记录并填写应还日期");
        }
        // 查询记录
        Borrow borrow = borrowDao.findById(borrowId);
        // 记录必须存在
        if (borrow == null) {
            // 抛出提示
            throw new ServiceException("借阅记录不存在");
        }
        // 应还日期必须晚于借出时间
        if (borrow.getBorrowTime() != null && !dueTime.isAfter(borrow.getBorrowTime())) {
            // 抛出提示
            throw new ServiceException("应还日期必须晚于借出时间");
        }
        // 执行更新
        int affected = borrowDao.updateDueTime(borrowId, dueTime);
        // 影响行数为 0 说明记录已被删除
        if (affected == 0) {
            // 抛出提示
            throw new ServiceException("借阅记录不存在或已被删除");
        }
        // 记录日志
        log.info("修改应还日期成功: borrowId={}, dueTime={}", borrowId, dueTime);
    }

    // 删除借阅记录
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long borrowId) {
        // 主键必填
        if (borrowId == null) {
            // 抛出提示
            throw new ServiceException("请选择要删除的借阅记录");
        }
        // 查询记录
        Borrow borrow = borrowDao.findById(borrowId);
        // 记录必须存在
        if (borrow == null) {
            // 抛出提示
            throw new ServiceException("借阅记录不存在");
        }
        // 未归还的记录删除后要把库存加回，避免账实不符
        if (borrow.getStatus() != null && borrow.getStatus() != 1) {
            // 库存加回
            bookDao.increaseAvailable(borrow.getBookId());
        }
        // 先删子表罚金，避免外键阻止删除
        fineDao.deleteByBorrowId(borrowId);
        // 再删借阅记录
        borrowDao.deleteById(borrowId);
        // 记录日志
        log.info("删除借阅记录成功: borrowId={}, readerId={}, bookId={}", borrowId,
                borrow.getReaderId(), borrow.getBookId());
    }

    // 查询逾期列表
    @Override
    public List<Borrow> listOverdue() {
        // 先刷新逾期状态
        borrowDao.markOverdue();
        // 返回逾期记录
        return borrowDao.findOverdue();
    }

    // 分页查询罚金
    @Override
    public PageResult<Fine> pageFine(Integer status, Long readerId, int pageNum, int pageSize) {
        // 页码修正
        int page = pageNum < 1 ? 1 : pageNum;
        // 页大小限定
        int size = pageSize < 5 ? 10 : (pageSize > 50 ? 50 : pageSize);
        // 偏移量
        int offset = (page - 1) * size;
        // 总数
        long total = fineDao.count(status, readerId);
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
        List<Fine> rows = fineDao.findPage(status, readerId, offset, size);
        // 返回分页封装
        return new PageResult<Fine>(page, size, total, rows);
    }

    // 缴纳罚金
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void payFine(Long fineId) {
        // 编号必填
        if (fineId == null) {
            // 抛出异常
            throw new ServiceException("请选择罚金记录");
        }
        // 罚金记录必须存在
        Fine fine = fineDao.findById(fineId);
        // 不存在时给出提示
        if (fine == null) {
            // 抛出异常
            throw new ServiceException("罚金记录不存在");
        }
        // 执行更新，返回 0 表示记录不存在或已缴
        int affected = fineDao.pay(fineId);
        // 判断结果
        if (affected == 0) {
            // 抛出提示
            throw new ServiceException("罚金记录不存在或已缴纳");
        }
        // 记录日志
        log.info("罚金缴纳成功: fineId={}", fineId);
    }
}
