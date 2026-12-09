package com.example.library.service;

// 导入图书实体
import com.example.library.entity.Book;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入列表接口
import java.util.List;

/**
 * 图书业务接口：分页检索、增删改查、可借列表。
 */
public interface BookService {

    // 分页查询，页码与页大小由控制器传入并在此处做边界修正
    PageResult<Book> page(String keyword, Long categoryId, Integer status, int pageNum, int pageSize);

    // 按主键查询图书
    Book getById(Long id);

    // 新增或修改图书：id 为空表示新增
    void save(Book book);

    // 删除图书，存在借阅记录时抛出业务异常
    void delete(Long id);

    // 查询可借图书，供借书下拉框
    List<Book> listBorrowable();

    // 馆藏浏览：只读查看全部图书及借出状态，borrowState 1 可借、2 已借完、3 已下架
    PageResult<Book> catalog(String keyword, Long categoryId, Integer borrowState,
                             String sortField, String sortDir, int pageNum, int pageSize);
}
