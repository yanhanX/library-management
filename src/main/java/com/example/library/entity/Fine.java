package com.example.library.entity;

// 导入金额类型
import java.math.BigDecimal;
// 导入时间类型
import java.time.LocalDateTime;

/**
 * 罚金实体类，与表 t_fine 对应。
 */
public class Fine {

    // 主键
    private Long id;
    // 借阅记录编号
    private Long borrowId;
    // 读者编号
    private Long readerId;
    // 罚金金额
    private BigDecimal amount;
    // 罚金原因
    private String reason;
    // 状态：0 未缴，1 已缴
    private Integer status;
    // 缴纳时间
    private LocalDateTime payTime;
    // 创建时间
    private LocalDateTime createTime;
    // 修改时间
    private LocalDateTime updateTime;
    // 读者姓名，列表展示用
    private String readerName;
    // 书名，列表展示用
    private String bookTitle;

    // 无参构造
    public Fine() {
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

    // 获取借阅记录编号
    public Long getBorrowId() {
        // 返回借阅记录编号
        return borrowId;
    }

    // 设置借阅记录编号
    public void setBorrowId(Long borrowId) {
        // 保存借阅记录编号
        this.borrowId = borrowId;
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

    // 获取罚金金额
    public BigDecimal getAmount() {
        // 返回金额
        return amount;
    }

    // 设置罚金金额
    public void setAmount(BigDecimal amount) {
        // 保存金额
        this.amount = amount;
    }

    // 获取罚金原因
    public String getReason() {
        // 返回原因
        return reason;
    }

    // 设置罚金原因
    public void setReason(String reason) {
        // 保存原因
        this.reason = reason;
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

    // 获取缴纳时间
    public LocalDateTime getPayTime() {
        // 返回缴纳时间
        return payTime;
    }

    // 设置缴纳时间
    public void setPayTime(LocalDateTime payTime) {
        // 保存缴纳时间
        this.payTime = payTime;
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

    // 便于日志输出
    @Override
    public String toString() {
        // 返回罚金摘要
        return "Fine{id=" + id + ", borrowId=" + borrowId + ", amount=" + amount + ", status=" + status + "}";
    }
}
