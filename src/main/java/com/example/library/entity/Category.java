package com.example.library.entity;

// 导入时间类型
import java.time.LocalDateTime;

/**
 * 图书分类实体类，与表 t_category 对应。
 */
public class Category {

    // 主键
    private Long id;
    // 分类编码，业务唯一
    private String code;
    // 分类名称
    private String name;
    // 分类说明
    private String description;
    // 状态：1 启用，0 停用
    private Integer status;
    // 创建时间
    private LocalDateTime createTime;
    // 修改时间
    private LocalDateTime updateTime;
    // 该分类下的图书数量，联表统计结果，不对应表中列
    private Integer bookCount;

    // 无参构造
    public Category() {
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

    // 获取分类编码
    public String getCode() {
        // 返回编码
        return code;
    }

    // 设置分类编码
    public void setCode(String code) {
        // 保存编码
        this.code = code;
    }

    // 获取分类名称
    public String getName() {
        // 返回名称
        return name;
    }

    // 设置分类名称
    public void setName(String name) {
        // 保存名称
        this.name = name;
    }

    // 获取分类说明
    public String getDescription() {
        // 返回说明
        return description;
    }

    // 设置分类说明
    public void setDescription(String description) {
        // 保存说明
        this.description = description;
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

    // 获取分类下图书数量
    public Integer getBookCount() {
        // 返回图书数量
        return bookCount;
    }

    // 设置分类下图书数量
    public void setBookCount(Integer bookCount) {
        // 保存图书数量
        this.bookCount = bookCount;
    }

    // 便于日志输出
    @Override
    public String toString() {
        // 返回分类摘要
        return "Category{id=" + id + ", code=" + code + ", name=" + name + "}";
    }
}
