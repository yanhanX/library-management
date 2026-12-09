package com.example.library.dao.impl;

// 导入图书实体
import com.example.library.entity.Book;
// 导入 DAO 接口
import com.example.library.dao.BookDao;
// 导入 JdbcTemplate
import org.springframework.jdbc.core.JdbcTemplate;
// 导入行映射接口
import org.springframework.jdbc.core.RowMapper;
// 导入自动注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入组件注解
import org.springframework.stereotype.Repository;
// 导入列表接口
import java.util.ArrayList;
// 导入列表实现
import java.util.List;

/**
 * 图书 DAO 实现：全部使用 PreparedStatement 参数化，动态条件只拼接 SQL 结构，
 * 参数值一律通过 ? 传入，从根上避免 SQL 注入。
 */
@Repository
public class BookDaoImpl implements BookDao {

    // 注入 JdbcTemplate，由 Spring 根据 applicationContext.xml 创建
    @Autowired
    private JdbcTemplate jdbcTemplate;

    // 行映射器：把结果集一行转成 Book 对象
    private static final RowMapper<Book> BOOK_MAPPER = (rs, rowNum) -> {
        // 创建图书对象
        Book book = new Book();
        // 主键
        book.setId(rs.getLong("id"));
        // 图书编号
        book.setBookNo(rs.getString("book_no"));
        // 书名
        book.setTitle(rs.getString("title"));
        // 作者
        book.setAuthor(rs.getString("author"));
        // 出版社
        book.setPublisher(rs.getString("publisher"));
        // 分类编号
        book.setCategoryId(rs.getLong("category_id"));
        // 定价
        book.setPrice(rs.getBigDecimal("price"));
        // 馆藏总册数
        book.setTotalCount(rs.getInt("total_count"));
        // 可借册数
        book.setAvailableCount(rs.getInt("available_count"));
        // 状态
        book.setStatus(rs.getInt("status"));
        // 创建时间，允许为空
        if (rs.getTimestamp("create_time") != null) {
            // 转为 LocalDateTime
            book.setCreateTime(rs.getTimestamp("create_time").toLocalDateTime());
        }
        // 修改时间，允许为空
        if (rs.getTimestamp("update_time") != null) {
            // 转为 LocalDateTime
            book.setUpdateTime(rs.getTimestamp("update_time").toLocalDateTime());
        }
        // 分类名称，联表查询时存在该列
        try {
            // 读取分类名称
            book.setCategoryName(rs.getString("category_name"));
        } catch (Exception ignore) {
            // 单表查询没有该列时忽略，保持对象可用
        }
        // 返回映射结果
        return book;
    };

    // 根据条件拼装 WHERE 子句与参数，供查询与计数复用
    private String buildWhere(String keyword, Long categoryId, Integer status, List<Object> params) {
        // 使用 StringBuilder 只拼接 SQL 结构
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        // 书名或作者模糊匹配
        if (keyword != null && !keyword.trim().isEmpty()) {
            // 追加条件，参数用占位符
            where.append(" AND (b.title LIKE ? OR b.author LIKE ?) ");
            // 拼接模糊匹配参数，值由 ? 传递
            params.add("%" + keyword.trim() + "%");
            // 作者模糊匹配参数
            params.add("%" + keyword.trim() + "%");
        }
        // 分类筛选
        if (categoryId != null && categoryId > 0) {
            // 追加分类条件
            where.append(" AND b.category_id = ? ");
            // 加入分类参数
            params.add(categoryId);
        }
        // 状态筛选
        if (status != null && status >= 0) {
            // 追加状态条件
            where.append(" AND b.status = ? ");
            // 加入状态参数
            params.add(status);
        }
        // 返回条件片段
        return where.toString();
    }

    // 馆藏浏览条件：在通用条件上叠加借出状态
    private String buildCatalogWhere(String keyword, Long categoryId, Integer borrowState, List<Object> params) {
        // 先复用通用条件，状态筛选留给借出状态处理
        StringBuilder where = new StringBuilder(buildWhere(keyword, categoryId, null, params));
        // 按借出状态追加条件
        if (borrowState != null && borrowState == 1) {
            // 可借：在架且有可借册数
            where.append(" AND b.status = 1 AND b.available_count > 0 ");
        } else if (borrowState != null && borrowState == 2) {
            // 已全部借出：在架但可借为 0
            where.append(" AND b.status = 1 AND b.available_count = 0 ");
        } else if (borrowState != null && borrowState == 3) {
            // 已下架
            where.append(" AND b.status = 0 ");
        }
        // 返回条件片段
        return where.toString();
    }

    // 排序字段白名单，避免拼接外部字符串造成注入
    private String buildOrderBy(String sortField, String sortDir) {
        // 方向只允许升序或降序
        String dir = "desc".equalsIgnoreCase(sortDir) ? "DESC" : "ASC";
        // 默认按图书编号
        String column = "b.book_no";
        // 逐个匹配允许的字段
        if ("title".equals(sortField)) {
            // 书名，A-Z 或 Z-A
            column = "b.title";
        } else if ("author".equals(sortField)) {
            // 作者，A-Z 或 Z-A
            column = "b.author";
        } else if ("publisher".equals(sortField)) {
            // 出版社，A-Z 或 Z-A
            column = "b.publisher";
        } else if ("category".equals(sortField)) {
            // 分类名称，A-Z 或 Z-A
            column = "c.name";
        } else if ("price".equals(sortField)) {
            // 定价，低到高或高到低
            column = "b.price";
        } else if ("total".equals(sortField)) {
            // 馆藏册数
            column = "b.total_count";
        } else if ("available".equals(sortField)) {
            // 可借册数
            column = "b.available_count";
        } else if ("createTime".equals(sortField)) {
            // 入库时间
            column = "b.create_time";
        } else if ("id".equals(sortField)) {
            // 主键，等同入库先后
            column = "b.id";
        }
        // 在架优先，再按选择字段排序，最后用主键保证顺序稳定
        return " ORDER BY b.status DESC, " + column + " " + dir + ", b.id DESC";
    }

    // 馆藏浏览分页
    @Override
    public List<Book> findCatalog(String keyword, Long categoryId, Integer borrowState,
                                  String sortField, String sortDir, int offset, int limit) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 构造条件
        String where = buildCatalogWhere(keyword, categoryId, borrowState, params);
        // 完整语句，排序由白名单方法生成
        String sql = "SELECT b.*, c.name AS category_name FROM t_book b "
                + "LEFT JOIN t_category c ON b.category_id = c.id " + where
                + buildOrderBy(sortField, sortDir) + " LIMIT ?, ?";
        // 分页参数
        params.add(offset);
        // 每页条数
        params.add(limit);
        // 执行查询
        return jdbcTemplate.query(sql, BOOK_MAPPER, params.toArray());
    }

    // 馆藏浏览计数
    @Override
    public long countCatalog(String keyword, Long categoryId, Integer borrowState) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 构造条件
        String where = buildCatalogWhere(keyword, categoryId, borrowState, params);
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_book b " + where;
        // 执行查询
        Long total = jdbcTemplate.queryForObject(sql, Long.class, params.toArray());
        // 空值保护
        return total == null ? 0L : total;
    }

    // 分页查询实现
    @Override
    public List<Book> findPage(String keyword, Long categoryId, Integer status, int offset, int limit) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 构造条件
        String where = buildWhere(keyword, categoryId, status, params);
        // 拼接完整查询语句，分类名称通过左连接取得
        String sql = "SELECT b.*, c.name AS category_name FROM t_book b "
                + "LEFT JOIN t_category c ON b.category_id = c.id " + where
                + " ORDER BY b.id DESC LIMIT ?, ?";
        // 追加分页参数
        params.add(offset);
        // 追加每页条数
        params.add(limit);
        // 执行查询并返回列表
        return jdbcTemplate.query(sql, BOOK_MAPPER, params.toArray());
    }

    // 计数实现
    @Override
    public long count(String keyword, Long categoryId, Integer status) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 构造条件
        String where = buildWhere(keyword, categoryId, status, params);
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_book b " + where;
        // 查询单个数字
        Long total = jdbcTemplate.queryForObject(sql, Long.class, params.toArray());
        // 空值保护
        return total == null ? 0L : total;
    }

    // 按主键查询
    @Override
    public Book findById(Long id) {
        // 联表查询，带出分类名称
        String sql = "SELECT b.*, c.name AS category_name FROM t_book b "
                + "LEFT JOIN t_category c ON b.category_id = c.id WHERE b.id = ?";
        // 查询列表，避免空结果抛异常
        List<Book> list = jdbcTemplate.query(sql, BOOK_MAPPER, id);
        // 有结果返回第一条
        return list.isEmpty() ? null : list.get(0);
    }

    // 按编号查询，用于唯一性校验
    @Override
    public Book findByBookNo(String bookNo) {
        // 单表查询
        String sql = "SELECT b.*, c.name AS category_name FROM t_book b "
                + "LEFT JOIN t_category c ON b.category_id = c.id WHERE b.book_no = ?";
        // 执行查询
        List<Book> list = jdbcTemplate.query(sql, BOOK_MAPPER, bookNo);
        // 返回结果或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 新增图书
    @Override
    public int insert(Book book) {
        // 插入语句，列与值顺序一致
        String sql = "INSERT INTO t_book (book_no, title, author, publisher, category_id, price, "
                + "total_count, available_count, status, create_time) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())";
        // 执行更新
        return jdbcTemplate.update(sql, book.getBookNo(), book.getTitle(), book.getAuthor(),
                book.getPublisher(), book.getCategoryId(), book.getPrice(), book.getTotalCount(),
                book.getAvailableCount(), book.getStatus());
    }

    // 修改图书，只更新可编辑字段
    @Override
    public int update(Book book) {
        // 更新语句
        String sql = "UPDATE t_book SET book_no = ?, title = ?, author = ?, publisher = ?, "
                + "category_id = ?, price = ?, total_count = ?, status = ?, update_time = NOW() WHERE id = ?";
        // 执行更新
        return jdbcTemplate.update(sql, book.getBookNo(), book.getTitle(), book.getAuthor(),
                book.getPublisher(), book.getCategoryId(), book.getPrice(), book.getTotalCount(),
                book.getStatus(), book.getId());
    }

    // 删除图书
    @Override
    public int delete(Long id) {
        // 删除语句，外键约束会阻止删除仍在借阅中的图书
        String sql = "DELETE FROM t_book WHERE id = ?";
        // 执行删除
        return jdbcTemplate.update(sql, id);
    }

    // 扣减可借册数，条件中带 available_count > 0 防止超借
    @Override
    public int decreaseAvailable(Long id) {
        // 带条件的更新语句，并发下保证不会减成负数
        String sql = "UPDATE t_book SET available_count = available_count - 1, update_time = NOW() "
                + "WHERE id = ? AND available_count > 0";
        // 执行更新，返回 0 表示没有可借册数
        return jdbcTemplate.update(sql, id);
    }

    // 增加可借册数，不能超过馆藏总数
    @Override
    public int increaseAvailable(Long id) {
        // 带条件的更新语句
        String sql = "UPDATE t_book SET available_count = available_count + 1, update_time = NOW() "
                + "WHERE id = ? AND available_count < total_count";
        // 执行更新
        return jdbcTemplate.update(sql, id);
    }

    // 查询可借图书列表
    @Override
    public List<Book> findBorrowable() {
        // 在架且可借册数大于 0
        String sql = "SELECT b.*, c.name AS category_name FROM t_book b "
                + "LEFT JOIN t_category c ON b.category_id = c.id "
                + "WHERE b.status = 1 AND b.available_count > 0 ORDER BY b.book_no";
        // 执行查询
        return jdbcTemplate.query(sql, BOOK_MAPPER);
    }

    // 统计图书品种数
    @Override
    public long countAll() {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_book";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 统计可借册数
    @Override
    public long sumAvailable() {
        // 求和语句
        String sql = "SELECT COALESCE(SUM(available_count), 0) FROM t_book";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 统计馆藏册数
    @Override
    public long sumTotal() {
        // 求和语句
        String sql = "SELECT COALESCE(SUM(total_count), 0) FROM t_book";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }
}
