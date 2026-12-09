package com.example.library.dao;

// 导入图书实体
import com.example.library.entity.Book;
// 导入列表接口
import java.util.List;

/**
 * 图书数据访问接口，所有方法只声明契约，SQL 写在实现类中。
 */
public interface BookDao {

    // 分页查询图书，支持书名模糊、分类、状态三个条件
    List<Book> findPage(String keyword, Long categoryId, Integer status, int offset, int limit);

    // 统计满足条件的图书总数，配合分页使用
    long count(String keyword, Long categoryId, Integer status);

    // 按主键查询图书，联表带出分类名称
    Book findById(Long id);

    // 按图书编号查询，用于唯一性校验
    Book findByBookNo(String bookNo);

    // 新增图书，返回影响行数
    int insert(Book book);

    // 修改图书，返回影响行数
    int update(Book book);

    // 删除图书，返回影响行数
    int delete(Long id);

    // 扣减可借册数，借书时调用，返回影响行数
    int decreaseAvailable(Long id);

    // 增加可借册数，还书时调用，返回影响行数
    int increaseAvailable(Long id);

    // 查询所有在架且有可借册数的图书，供借书下拉框使用
    List<Book> findBorrowable();

    // 馆藏浏览分页：borrowState 1 可借、2 已全部借出、3 已下架，空表示全部；sortField 与 sortDir 控制排序
    List<Book> findCatalog(String keyword, Long categoryId, Integer borrowState,
                           String sortField, String sortDir, int offset, int limit);

    // 馆藏浏览计数，条件与 findCatalog 一致
    long countCatalog(String keyword, Long categoryId, Integer borrowState);

    // 统计图书总品种数
    long countAll();

    // 统计可借册数总和
    long sumAvailable();

    // 统计馆藏册数总和
    long sumTotal();
}
