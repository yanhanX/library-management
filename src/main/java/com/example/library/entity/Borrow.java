package com.example.library.entity;

// 导入金额类型
import java.math.BigDecimal;
// 导入时间类型
import java.time.LocalDateTime;
// 导入时间格式化器
import java.time.format.DateTimeFormatter;

/**
 * 借阅记录实体类，与表 t_borrow 对应，同时承载联表查询出的图书名、读者名。
 */
public class Borrow {

    // 主键
    private Long id;
    // 图书编号
    private Long bookId;
    // 读者编号
    private Long readerId;
    // 借出时间
    private LocalDateTime borrowTime;
    // 应还时间
    private LocalDateTime dueTime;
    // 归还时间
    private LocalDateTime returnTime;
    // 状态：0 借出中，1 已归还，2 逾期未还
    private Integer status;
    // 罚金金额
    private BigDecimal fineAmount;
    // 经办用户编号
    private Long operatorId;
    // 创建时间
    private LocalDateTime createTime;
    // 修改时间
    private LocalDateTime updateTime;
    // 图书编号字符串，列表展示用，不对应表中列
    private String bookNo;
    // 书名，列表展示用
    private String bookTitle;
    // 读者证号，列表展示用
    private String readerNo;
    // 读者姓名，列表展示用
    private String readerName;
    // 经办人姓名，列表展示用
    private String operatorName;
    // 逾期天数，页面计算展示用
    private Integer overdueDays;

    // 无参构造
    public Borrow() {
    }

    // 获取主键
    public Long getId() {
        // 返回主键
        return id;
    }

    // 设置主键
    public void setId(Long id) {
        // 保存主键
        this.id = id;
    }

    // 获取图书编号
    public Long getBookId() {
        // 返回图书编号
        return bookId;
    }

    // 设置图书编号
    public void setBookId(Long bookId) {
        // 保存图书编号
        this.bookId = bookId;
    }

    // 获取读者编号
    public Long getReaderId() {
        // 返回读者编号
        return readerId;
    }

    // 设置读者编号
    public void setReaderId(Long readerId) {
        // 保存读者编号
        this.readerId = readerId;
    }

    // 获取借出时间
    public LocalDateTime getBorrowTime() {
        // 返回借出时间
        return borrowTime;
    }

    // 设置借出时间
    public void setBorrowTime(LocalDateTime borrowTime) {
        // 保存借出时间
        this.borrowTime = borrowTime;
    }

    // 获取应还时间
    public LocalDateTime getDueTime() {
        // 返回应还时间
        return dueTime;
    }

    // 设置应还时间
    public void setDueTime(LocalDateTime dueTime) {
        // 保存应还时间
        this.dueTime = dueTime;
    }

    // 获取归还时间
    public LocalDateTime getReturnTime() {
        // 返回归还时间
        return returnTime;
    }

    // 设置归还时间
    public void setReturnTime(LocalDateTime returnTime) {
        // 保存归还时间
        this.returnTime = returnTime;
    }

    // 获取状态
    public Integer getStatus() {
        // 返回状态
        return status;
    }

    // 设置状态
    public void setStatus(Integer status) {
        // 保存状态
        this.status = status;
    }

    // 获取罚金
    public BigDecimal getFineAmount() {
        // 返回罚金
        return fineAmount;
    }

    // 设置罚金
    public void setFineAmount(BigDecimal fineAmount) {
        // 保存罚金
        this.fineAmount = fineAmount;
    }

    // 获取经办人编号
    public Long getOperatorId() {
        // 返回经办人编号
        return operatorId;
    }

    // 设置经办人编号
    public void setOperatorId(Long operatorId) {
        // 保存经办人编号
        this.operatorId = operatorId;
    }

    // 获取创建时间
    public LocalDateTime getCreateTime() {
        // 返回创建时间
        return createTime;
    }

    // 设置创建时间
    public void setCreateTime(LocalDateTime createTime) {
        // 保存创建时间
        this.createTime = createTime;
    }

    // 获取修改时间
    public LocalDateTime getUpdateTime() {
        // 返回修改时间
        return updateTime;
    }

    // 设置修改时间
    public void setUpdateTime(LocalDateTime updateTime) {
        // 保存修改时间
        this.updateTime = updateTime;
    }

    // 获取图书编号字符串
    public String getBookNo() {
        // 返回图书编号
        return bookNo;
    }

    // 设置图书编号字符串
    public void setBookNo(String bookNo) {
        // 保存图书编号
        this.bookNo = bookNo;
    }

    // 获取书名
    public String getBookTitle() {
        // 返回书名
        return bookTitle;
    }

    // 设置书名
    public void setBookTitle(String bookTitle) {
        // 保存书名
        this.bookTitle = bookTitle;
    }

    // 获取读者证号
    public String getReaderNo() {
        // 返回读者证号
        return readerNo;
    }

    // 设置读者证号
    public void setReaderNo(String readerNo) {
        // 保存读者证号
        this.readerNo = readerNo;
    }

    // 获取读者姓名
    public String getReaderName() {
        // 返回读者姓名
        return readerName;
    }

    // 设置读者姓名
    public void setReaderName(String readerName) {
        // 保存读者姓名
        this.readerName = readerName;
    }

    // 获取经办人姓名
    public String getOperatorName() {
        // 返回经办人姓名
        return operatorName;
    }

    // 设置经办人姓名
    public void setOperatorName(String operatorName) {
        // 保存经办人姓名
        this.operatorName = operatorName;
    }

    // 获取逾期天数
    public Integer getOverdueDays() {
        // 返回逾期天数
        return overdueDays;
    }

    // 设置逾期天数
    public void setOverdueDays(Integer overdueDays) {
        // 保存逾期天数
        this.overdueDays = overdueDays;
    }

    // 便于日志输出
    @Override
    public String toString() {
        // 返回借阅摘要
        return "Borrow{id=" + id + ", bookId=" + bookId + ", readerId=" + readerId + ", status=" + status + "}";
    }

    // 页面展示用的时间格式
    private static final DateTimeFormatter DISPLAY_FORMAT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    // 获取格式化后的借出时间，供 JSP 直接输出
    public String getBorrowTimeText() {
        // 空值返回空串，避免页面出现 null
        return borrowTime == null ? "" : borrowTime.format(DISPLAY_FORMAT);
    }

    // 获取格式化后的应还时间
    public String getDueTimeText() {
        // 空值返回空串
        return dueTime == null ? "" : dueTime.format(DISPLAY_FORMAT);
    }

    // 获取格式化后的归还时间
    public String getReturnTimeText() {
        // 空值返回空串
        return returnTime == null ? "" : returnTime.format(DISPLAY_FORMAT);
    }
}
