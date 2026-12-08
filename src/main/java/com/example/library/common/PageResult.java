package com.example.library.common;

// 导入集合类型
import java.util.ArrayList;
// 导入列表接口
import java.util.List;

/**
 * 分页结果封装类，业务层返回给控制器，控制器再交给 JSP 渲染。
 * 泛型 T 表示当前页的数据类型。
 */
public class PageResult<T> {

    // 当前页码，从 1 开始
    private int pageNum;
    // 每页条数
    private int pageSize;
    // 总记录数
    private long total;
    // 当前页数据
    private List<T> rows;

    // 无参构造，提供空分页对象
    public PageResult() {
        // 默认第一页
        this.pageNum = 1;
        // 默认每页 10 条
        this.pageSize = 10;
        // 默认空列表，避免页面出现 null
        this.rows = new ArrayList<T>();
        // 默认总数为 0
        this.total = 0L;
    }

    // 带参构造，用于业务层组装结果
    public PageResult(int pageNum, int pageSize, long total, List<T> rows) {
        // 保存页码
        this.pageNum = pageNum;
        // 保存每页条数
        this.pageSize = pageSize;
        // 保存总数
        this.total = total;
        // 保存数据，空值转为空列表
        this.rows = rows == null ? new ArrayList<T>() : rows;
    }

    // 获取页码
    public int getPageNum() {
        // 返回页码
        return pageNum;
    }

    // 设置页码
    public void setPageNum(int pageNum) {
        // 保存页码
        this.pageNum = pageNum;
    }

    // 获取每页条数
    public int getPageSize() {
        // 返回每页条数
        return pageSize;
    }

    // 设置每页条数
    public void setPageSize(int pageSize) {
        // 保存每页条数
        this.pageSize = pageSize;
    }

    // 获取总记录数
    public long getTotal() {
        // 返回总数
        return total;
    }

    // 设置总记录数
    public void setTotal(long total) {
        // 保存总数
        this.total = total;
    }

    // 获取当前页数据
    public List<T> getRows() {
        // 返回列表
        return rows;
    }

    // 设置当前页数据
    public void setRows(List<T> rows) {
        // 保存列表
        this.rows = rows;
    }

    // 计算总页数，供页面分页条使用
    public int getTotalPages() {
        // 每页条数非法时返回 1，避免除零
        if (pageSize <= 0) {
            // 返回最小页数
            return 1;
        }
        // 向上取整得到总页数
        int pages = (int) ((total + pageSize - 1) / pageSize);
        // 至少返回 1 页，空数据也显示第一页
        return pages <= 0 ? 1 : pages;
    }

    // 判断是否有上一页
    public boolean isHasPrev() {
        // 页码大于 1 才有上一页
        return pageNum > 1;
    }

    // 判断是否有下一页
    public boolean isHasNext() {
        // 页码小于总页数才有下一页
        return pageNum < getTotalPages();
    }

    // 计算当前页第一条记录的序号，页面显示序号用
    public int getStartIndex() {
        // 序号从 (页码-1)*每页条数+1 开始
        return (pageNum - 1) * pageSize + 1;
    }
}
