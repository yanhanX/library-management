package com.example.library.entity;

// 导入 Spring 参数校验注解：非空
import javax.validation.constraints.DecimalMin;
// 导入长度约束注解
import javax.validation.constraints.NotBlank;
// 导入最小值约束注解
import javax.validation.constraints.NotNull;
// 导入正则约束注解
import javax.validation.constraints.Pattern;
// 导入大小范围约束注解
import javax.validation.constraints.Size;
// 导入金额类型
import java.math.BigDecimal;
// 导入时间类型
import java.time.LocalDateTime;

/**
 * 图书实体类，与表 t_book 对应，同时作为新增/修改表单的校验对象。
 */
public class Book {

    // 主键
    private Long id;
    // 图书编号，业务主键
    @NotBlank(message = "图书编号不能为空")
    @Pattern(regexp = "^B\\d{4,}$", message = "图书编号格式为 B 加至少 4 位数字，例如 B0001")
    private String bookNo;
    // 书名
    @NotBlank(message = "书名不能为空")
    @Size(max = 100, message = "书名长度不能超过 100")
    private String title;
    // 作者
    @NotBlank(message = "作者不能为空")
    @Size(max = 50, message = "作者长度不能超过 50")
    private String author;
    // 出版社
    @Size(max = 100, message = "出版社长度不能超过 100")
    private String publisher;
    // 分类编号
    @NotNull(message = "请选择分类")
    private Long categoryId;
    // 定价
    @NotNull(message = "定价不能为空")
    @DecimalMin(value = "0.00", message = "定价不能为负数")
    private BigDecimal price;
    // 馆藏总册数
    @NotNull(message = "馆藏总册数不能为空")
    private Integer totalCount;
    // 可借册数
    private Integer availableCount;
    // 状态：1 在架，0 下架
    private Integer status;
    // 创建时间
    private LocalDateTime createTime;
    // 修改时间
    private LocalDateTime updateTime;
    // 分类名称，联表查询结果，不对应表中列，供列表展示
    private String categoryName;

    // 无参构造
    public Book() {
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
    public String getBookNo() {
        // 返回编号
        return bookNo;
    }

    // 设置图书编号
    public void setBookNo(String bookNo) {
        // 保存编号
        this.bookNo = bookNo;
    }

    // 获取书名
    public String getTitle() {
        // 返回书名
        return title;
    }

    // 设置书名
    public void setTitle(String title) {
        // 保存书名
        this.title = title;
    }

    // 获取作者
    public String getAuthor() {
        // 返回作者
        return author;
    }

    // 设置作者
    public void setAuthor(String author) {
        // 保存作者
        this.author = author;
    }

    // 获取出版社
    public String getPublisher() {
        // 返回出版社
        return publisher;
    }

    // 设置出版社
    public void setPublisher(String publisher) {
        // 保存出版社
        this.publisher = publisher;
    }

    // 获取分类编号
    public Long getCategoryId() {
        // 返回分类编号
        return categoryId;
    }

    // 设置分类编号
    public void setCategoryId(Long categoryId) {
        // 保存分类编号
        this.categoryId = categoryId;
    }

    // 获取定价
    public BigDecimal getPrice() {
        // 返回定价
        return price;
    }

    // 设置定价
    public void setPrice(BigDecimal price) {
        // 保存定价
        this.price = price;
    }

    // 获取馆藏总册数
    public Integer getTotalCount() {
        // 返回总册数
        return totalCount;
    }

    // 设置馆藏总册数
    public void setTotalCount(Integer totalCount) {
        // 保存总册数
        this.totalCount = totalCount;
    }

    // 获取可借册数
    public Integer getAvailableCount() {
        // 返回可借册数
        return availableCount;
    }

    // 设置可借册数
    public void setAvailableCount(Integer availableCount) {
        // 保存可借册数
        this.availableCount = availableCount;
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

    // 获取分类名称
    public String getCategoryName() {
        // 返回分类名称
        return categoryName;
    }

    // 设置分类名称
    public void setCategoryName(String categoryName) {
        // 保存分类名称
        this.categoryName = categoryName;
    }

    // 便于日志输出
    @Override
    public String toString() {
        // 返回图书摘要
        return "Book{id=" + id + ", bookNo=" + bookNo + ", title=" + title + "}";
    }
}
