package com.example.library.dao;

// 导入罚金实体
import com.example.library.entity.Fine;
// 导入金额类型
import java.math.BigDecimal;
// 导入列表接口
import java.util.List;

/**
 * 罚金数据访问接口。
 */
public interface FineDao {

    // 新增罚金记录
    int insert(Fine fine);

    // 按借阅记录查询罚金
    Fine findByBorrowId(Long borrowId);

    // 按罚金主键查询，用于校验归属
    Fine findById(Long id);

    // 分页查询罚金列表；readerId 非空时只查该读者的罚金
    List<Fine> findPage(Integer status, Long readerId, int offset, int limit);

    // 统计罚金记录总数；readerId 非空时只统计该读者的
    long count(Integer status, Long readerId);

    // 标记罚金已缴
    int pay(Long id);

    // 按借阅记录删除关联罚金，删除借阅前清理
    int deleteByBorrowId(Long borrowId);

    // 统计读者未缴罚金合计
    BigDecimal sumUnpaidByReader(Long readerId);

    // 统计未缴罚金总额
    BigDecimal sumUnpaid();


}
