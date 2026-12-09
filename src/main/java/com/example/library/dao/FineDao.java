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

    // 按罚金主键查询，用于校验经办人归属
    Fine findById(Long id);

    // 查询罚金对应借阅的经办人，普通账号只能操作自己的记录
    Long findOperatorIdByFineId(Long fineId);

    // 分页查询罚金列表；operatorId 非空时只查该账号经办的借阅产生的罚金
    List<Fine> findPage(Integer status, Long operatorId, int offset, int limit);

    // 统计罚金记录总数；operatorId 非空时只统计自己的
    long count(Integer status, Long operatorId);

    // 标记罚金已缴
    int pay(Long id);

    // 统计读者未缴罚金合计
    BigDecimal sumUnpaidByReader(Long readerId);

    // 统计未缴罚金总额
    BigDecimal sumUnpaid();

    // 统计某账号经办的借阅产生的未缴罚金
    BigDecimal sumUnpaidByOperator(Long operatorId);
}
