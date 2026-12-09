package com.example.library.dao;

// 导入分类实体
import com.example.library.entity.Category;
// 导入列表接口
import java.util.List;

/**
 * 图书分类数据访问接口。
 */
public interface CategoryDao {

    // 查询全部分类，带图书数量统计
    List<Category> findAll();

    // 分页查询分类，支持编码/名称模糊与状态筛选
    List<Category> findPage(String keyword, Integer status, int offset, int limit);

    // 统计满足条件的分类总数
    long count(String keyword, Integer status);

    // 查询启用状态的分类，供下拉框使用
    List<Category> findEnabled();

    // 按主键查询
    Category findById(Long id);

    // 按名称查询，唯一性校验用
    Category findByName(String name);

    // 新增分类
    int insert(Category category);

    // 修改分类
    int update(Category category);

    // 删除分类
    int delete(Long id);

    // 统计该分类下的图书数量，删除前校验
    long countBooks(Long categoryId);
}
