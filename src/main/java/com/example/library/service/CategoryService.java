package com.example.library.service;

// 导入分类实体
import com.example.library.entity.Category;
// 导入列表接口
import java.util.List;
// 导入分页结果
import com.example.library.common.PageResult;

/**
 * 分类业务接口。
 */
public interface CategoryService {

    // 查询全部分类（含图书数量）
    List<Category> listAll();

    // 分页查询分类，支持关键词与状态筛选
    PageResult<Category> page(String keyword, Integer status, int pageNum, int pageSize);

    // 查询启用分类，供下拉框
    List<Category> listEnabled();

    // 按主键查询
    Category getById(Long id);

    // 新增或修改分类
    void save(Category category);

    // 删除分类，分类下有图书时拒绝
    void delete(Long id);
}
