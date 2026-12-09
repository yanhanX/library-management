package com.example.library.dao;

// 导入借阅实体
import com.example.library.entity.Borrow;
// 导入金额类型
import java.math.BigDecimal;
// 导入列表接口
import java.util.List;
// 导入映射类型
import java.util.Map;

/**
 * 借阅记录数据访问接口，包含业务流转与统计查询。
 */
public interface BorrowDao {

    // 分页查询借阅记录；operatorId 非空时只查该账号经办的记录
    List<Borrow> findPage(String keyword, Integer status, Long operatorId, int offset, int limit);

    // 统计借阅记录总数；operatorId 非空时只统计该账号经办的记录
    long count(String keyword, Integer status, Long operatorId);

    // 按主键查询
    Borrow findById(Long id);

    // 新增借阅记录，返回影响行数
    int insert(Borrow borrow);

    // 归还更新：写归还时间、状态与罚金
    int updateReturn(Long id, java.time.LocalDateTime returnTime, BigDecimal fineAmount);

    // 统计读者在借册数
    long countActiveByReader(Long readerId);

    // 判断同一读者是否已借同一本书且未归还
    long countActiveByBookAndReader(Long bookId, Long readerId);

    // 把到期未还的记录标记为逾期，并返回逾期天数信息
    int markOverdue();

    // 逾期记录列表，用于罚金生成
    List<Borrow> findOverdue();

    // 统计某本图书的借阅记录数，删除图书前校验
    long countByBook(Long bookId);

    // 统计某读者的借阅记录数，删除读者前校验
    long countByReader(Long readerId);

    // 统计借阅总笔数
    long countAll();

    // 统计当前在借笔数
    long countBorrowing();

    // 统计逾期笔数
    long countOverdue();

    // 统计已还笔数
    long countReturned();

    // 统计某账号经办的借阅总笔数
    long countAllByOperator(Long operatorId);

    // 统计某账号经办的在借笔数
    long countBorrowingByOperator(Long operatorId);

    // 统计某账号经办的逾期笔数
    long countOverdueByOperator(Long operatorId);

    // 统计罚金总额
    BigDecimal sumFine();

    // 按分类统计借阅次数，报表用
    List<Map<String, Object>> statsByCategory();

    // 借阅排行前 N 的图书，报表用
    List<Map<String, Object>> statsTopBooks(int limit);

    // 按月统计借阅量，报表用
    List<Map<String, Object>> statsByMonth();
}
