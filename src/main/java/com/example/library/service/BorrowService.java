package com.example.library.service;

// 导入借阅实体
import com.example.library.entity.Borrow;
// 导入罚金实体
import com.example.library.entity.Fine;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入列表接口
import java.util.List;

/**
 * 借阅业务接口：借书、还书、罚金缴纳都属于业务流转，必须在事务中完成。
 */
public interface BorrowService {

    // 分页查询借阅记录；operatorId 为空表示查全部，非空表示只查该账号经办
    PageResult<Borrow> page(String keyword, Integer status, Long operatorId, int pageNum, int pageSize);

    // 借书：新增借阅记录并扣减库存
    void borrow(Long bookId, Long readerId, Long operatorId);

    // 还书：更新记录、增加库存、逾期时生成罚金；非管理员只能归还自己经办的记录
    void giveBack(Long borrowId, Long operatorId, boolean admin);

    // 查询逾期未还列表
    List<Borrow> listOverdue();

    // 分页查询罚金记录；operatorId 非空时只查该账号经办的借阅产生的罚金
    PageResult<Fine> pageFine(Integer status, Long operatorId, int pageNum, int pageSize);

    // 标记罚金已缴；非管理员只能缴纳自己经办的罚金
    void payFine(Long fineId, Long operatorId, boolean admin);
}
