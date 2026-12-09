package com.example.library.dao.impl;

// 导入分类实体
import com.example.library.entity.Category;
// 导入 DAO 接口
import com.example.library.dao.CategoryDao;
// 导入 JdbcTemplate
import org.springframework.jdbc.core.JdbcTemplate;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入行映射接口
import org.springframework.jdbc.core.RowMapper;
// 导入仓储注解
import org.springframework.stereotype.Repository;
// 导入列表接口
import java.util.List;
// 导入可变列表
import java.util.ArrayList;

/**
 * 分类 DAO 实现。
 */
@Repository
public class CategoryDaoImpl implements CategoryDao {

    // 注入 JdbcTemplate
    @Autowired
    private JdbcTemplate jdbcTemplate;

    // 行映射器
    private static final RowMapper<Category> CATEGORY_MAPPER = (rs, rowNum) -> {
        // 创建分类对象
        Category category = new Category();
        // 主键
        category.setId(rs.getLong("id"));
        // 编码
        category.setCode(rs.getString("code"));
        // 名称
        category.setName(rs.getString("name"));
        // 说明
        category.setDescription(rs.getString("description"));
        // 状态
        category.setStatus(rs.getInt("status"));
        // 图书数量，联表统计列
        try {
            // 读取统计列
            category.setBookCount(rs.getInt("book_count"));
        } catch (Exception ignore) {
            // 无统计列时忽略
        }
        // 返回对象
        return category;
    };

    // 查询全部分类
    @Override
    public List<Category> findAll() {
        // 左连接统计每个分类下的图书数量
        String sql = "SELECT c.*, COUNT(b.id) AS book_count FROM t_category c "
                + "LEFT JOIN t_book b ON b.category_id = c.id GROUP BY c.id ORDER BY c.code";
        // 执行查询
        return jdbcTemplate.query(sql, CATEGORY_MAPPER);
    }

    // 分类查询条件，供分页与计数复用
    private String buildWhere(String keyword, Integer status, List<Object> params) {
        // 基础条件
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        // 编码或名称模糊匹配
        if (keyword != null && !keyword.trim().isEmpty()) {
            // 追加条件
            where.append(" AND (c.code LIKE ? OR c.name LIKE ?) ");
            // 编码参数
            params.add("%" + keyword.trim() + "%");
            // 名称参数
            params.add("%" + keyword.trim() + "%");
        }
        // 状态筛选
        if (status != null && status >= 0) {
            // 追加状态条件
            where.append(" AND c.status = ? ");
            // 状态参数
            params.add(status);
        }
        // 返回条件
        return where.toString();
    }

    // 分页查询分类
    @Override
    public List<Category> findPage(String keyword, Integer status, int offset, int limit) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 条件片段
        String where = buildWhere(keyword, status, params);
        // 子查询统计图书数量，避免分组影响分页
        String sql = "SELECT c.*, (SELECT COUNT(*) FROM t_book b WHERE b.category_id = c.id) AS book_count "
                + "FROM t_category c " + where + " ORDER BY c.code LIMIT ?, ?";
        // 分页参数
        params.add(offset);
        // 每页条数
        params.add(limit);
        // 执行查询
        return jdbcTemplate.query(sql, CATEGORY_MAPPER, params.toArray());
    }

    // 统计分类总数
    @Override
    public long count(String keyword, Integer status) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 条件片段
        String where = buildWhere(keyword, status, params);
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_category c " + where;
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, params.toArray());
        // 空值保护
        return n == null ? 0L : n;
    }

    // 查询启用分类
    @Override
    public List<Category> findEnabled() {
        // 只取状态为 1 的分类
        String sql = "SELECT * FROM t_category WHERE status = 1 ORDER BY code";
        // 执行查询
        return jdbcTemplate.query(sql, CATEGORY_MAPPER);
    }

    // 按主键查询
    @Override
    public Category findById(Long id) {
        // 参数化查询
        String sql = "SELECT * FROM t_category WHERE id = ?";
        // 执行查询
        List<Category> list = jdbcTemplate.query(sql, CATEGORY_MAPPER, id);
        // 返回结果或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 按名称查询
    @Override
    public Category findByName(String name) {
        // 参数化查询
        String sql = "SELECT * FROM t_category WHERE name = ?";
        // 执行查询
        List<Category> list = jdbcTemplate.query(sql, CATEGORY_MAPPER, name);
        // 返回结果或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 新增分类
    @Override
    public int insert(Category category) {
        // 插入语句
        String sql = "INSERT INTO t_category (code, name, description, status, create_time) VALUES (?, ?, ?, ?, NOW())";
        // 执行插入
        return jdbcTemplate.update(sql, category.getCode(), category.getName(),
                category.getDescription(), category.getStatus());
    }

    // 修改分类
    @Override
    public int update(Category category) {
        // 更新语句
        String sql = "UPDATE t_category SET code = ?, name = ?, description = ?, status = ?, "
                + "update_time = NOW() WHERE id = ?";
        // 执行更新
        return jdbcTemplate.update(sql, category.getCode(), category.getName(),
                category.getDescription(), category.getStatus(), category.getId());
    }

    // 删除分类
    @Override
    public int delete(Long id) {
        // 删除语句，外键约束防止删除有图书的分类
        String sql = "DELETE FROM t_category WHERE id = ?";
        // 执行删除
        return jdbcTemplate.update(sql, id);
    }

    // 统计分类下图书数量
    @Override
    public long countBooks(Long categoryId) {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_book WHERE category_id = ?";
        // 执行查询
        Long n = jdbcTemplate.queryForObject(sql, Long.class, categoryId);
        // 空值保护
        return n == null ? 0L : n;
    }
}
