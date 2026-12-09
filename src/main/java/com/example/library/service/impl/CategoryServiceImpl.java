package com.example.library.service.impl;

// 导入分类实体
import com.example.library.entity.Category;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入业务异常
import com.example.library.common.ServiceException;
// 导入分类 DAO
import com.example.library.dao.CategoryDao;
// 导入业务接口
import com.example.library.service.CategoryService;
// 导入日志门面
import org.slf4j.Logger;
// 导入日志工厂
import org.slf4j.LoggerFactory;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入服务注解
import org.springframework.stereotype.Service;
// 导入事务注解
import org.springframework.transaction.annotation.Transactional;
// 导入列表接口
import java.util.List;

/**
 * 分类业务实现。
 */
@Service
public class CategoryServiceImpl implements CategoryService {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(CategoryServiceImpl.class);

    // 注入分类 DAO
    @Autowired
    private CategoryDao categoryDao;

    // 查询全部分类
    @Override
    public List<Category> listAll() {
        // 调用 DAO
        return categoryDao.findAll();
    }

    // 分页查询分类
    @Override
    public PageResult<Category> page(String keyword, Integer status, int pageNum, int pageSize) {
        // 页码修正
        int page = pageNum < 1 ? 1 : pageNum;
        // 页大小限定
        int size = pageSize < 5 ? 10 : (pageSize > 50 ? 50 : pageSize);
        // 偏移量
        int offset = (page - 1) * size;
        // 总数
        long total = categoryDao.count(keyword, status);
        // 总页数
        int totalPages = total == 0 ? 1 : (int) ((total + size - 1) / size);
        // 越界回退
        if (page > totalPages) {
            // 修正页码
            page = totalPages;
            // 重算偏移
            offset = (page - 1) * size;
        }
        // 查询数据
        List<Category> rows = categoryDao.findPage(keyword, status, offset, size);
        // 返回分页封装
        return new PageResult<Category>(page, size, total, rows);
    }

    // 查询启用分类
    @Override
    public List<Category> listEnabled() {
        // 调用 DAO
        return categoryDao.findEnabled();
    }

    // 按主键查询
    @Override
    public Category getById(Long id) {
        // 调用 DAO
        return categoryDao.findById(id);
    }

    // 新增或修改
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void save(Category category) {
        // 编码去空格
        category.setCode(category.getCode() == null ? null : category.getCode().trim());
        // 名称去空格
        category.setName(category.getName() == null ? null : category.getName().trim());
        // 编码与名称必填
        if (category.getCode() == null || category.getCode().isEmpty()) {
            // 抛出异常
            throw new ServiceException("分类编码不能为空");
        }
        // 名称必填
        if (category.getName() == null || category.getName().isEmpty()) {
            // 抛出异常
            throw new ServiceException("分类名称不能为空");
        }
        // 状态默认启用
        if (category.getStatus() == null) {
            // 默认启用
            category.setStatus(1);
        }
        // 名称重复校验
        Category sameName = categoryDao.findByName(category.getName());
        // 新增
        if (category.getId() == null) {
            // 名称重复直接拒绝
            if (sameName != null) {
                // 抛出异常
                throw new ServiceException("分类名称已存在：" + category.getName());
            }
            // 执行插入
            categoryDao.insert(category);
            // 记录日志
            log.info("新增分类成功: {}", category.getName());
            // 结束
            return;
        }
        // 修改时校验名称是否被其他分类占用
        if (sameName != null && !sameName.getId().equals(category.getId())) {
            // 抛出异常
            throw new ServiceException("分类名称已被其他分类占用：" + category.getName());
        }
        // 执行更新
        categoryDao.update(category);
        // 记录日志
        log.info("修改分类成功: id={}, name={}", category.getId(), category.getName());
    }

    // 删除分类
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long id) {
        // 查询分类
        Category category = categoryDao.findById(id);
        // 不存在时提示
        if (category == null) {
            // 抛出异常
            throw new ServiceException("分类不存在或已被删除");
        }
        // 统计分类下图书数量
        long books = categoryDao.countBooks(id);
        // 有图书时拒绝删除
        if (books > 0) {
            // 抛出提示
            throw new ServiceException("该分类下仍有 " + books + " 种图书，请先调整图书分类");
        }
        // 执行删除
        categoryDao.delete(id);
        // 记录日志
        log.info("删除分类成功: id={}, name={}", id, category.getName());
    }
}
