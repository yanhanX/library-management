package com.example.library.dao.impl;

// 导入借阅实体
import com.example.library.entity.Borrow;
// 导入 DAO 接口
import com.example.library.dao.BorrowDao;
// 导入 JdbcTemplate
import org.springframework.jdbc.core.JdbcTemplate;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入行映射接口
import org.springframework.jdbc.core.RowMapper;
// 导入仓储注解
import org.springframework.stereotype.Repository;
// 导入金额类型
import java.math.BigDecimal;
// 导入 SQL 时间类型
import java.sql.Timestamp;
// 导入时间类型
import java.time.LocalDateTime;
// 导入列表实现
import java.util.ArrayList;
// 导入列表接口
import java.util.List;
// 导入映射接口
import java.util.Map;

/**
 * 借阅记录 DAO 实现，包含统计与逾期处理。
 */
@Repository
public class BorrowDaoImpl implements BorrowDao {

    // 注入 JdbcTemplate
    @Autowired
    private JdbcTemplate jdbcTemplate;

    // 行映射器：联表带出图书与读者信息
    private static final RowMapper<Borrow> BORROW_MAPPER = (rs, rowNum) -> {
        // 创建借阅对象
        Borrow borrow = new Borrow();
        // 主键
        borrow.setId(rs.getLong("id"));
        // 图书编号
        borrow.setBookId(rs.getLong("book_id"));
        // 读者编号
        borrow.setReaderId(rs.getLong("reader_id"));
        // 借出时间
        borrow.setBorrowTime(rs.getTimestamp("borrow_time").toLocalDateTime());
        // 应还时间
        borrow.setDueTime(rs.getTimestamp("due_time").toLocalDateTime());
        // 归还时间，可为空
        if (rs.getTimestamp("return_time") != null) {
            // 转为 LocalDateTime
            borrow.setReturnTime(rs.getTimestamp("return_time").toLocalDateTime());
        }
        // 状态
        borrow.setStatus(rs.getInt("status"));
        // 罚金
        borrow.setFineAmount(rs.getBigDecimal("fine_amount"));
        // 经办人
        long operatorId = rs.getLong("operator_id");
        // 判断经办人是否为空
        borrow.setOperatorId(rs.wasNull() ? null : operatorId);
        // 图书编号字符串
        borrow.setBookNo(rs.getString("book_no"));
        // 书名
        borrow.setBookTitle(rs.getString("book_title"));
        // 读者证号
        borrow.setReaderNo(rs.getString("reader_no"));
        // 读者姓名
        borrow.setReaderName(rs.getString("reader_name"));
        // 经办人姓名
        borrow.setOperatorName(rs.getString("operator_name"));
        // 逾期天数
        borrow.setOverdueDays(rs.getInt("overdue_days"));
        // 返回对象
        return borrow;
    };

    // 联表查询的基础字段，供分页与详情复用
    private static final String BASE_SELECT =
            "SELECT b.*, bk.book_no, bk.title AS book_title, r.reader_no, r.name AS reader_name, "
            + "u.real_name AS operator_name, "
            + "GREATEST(DATEDIFF(NOW(), b.due_time), 0) AS overdue_days "
            + "FROM t_borrow b "
            + "LEFT JOIN t_book bk ON b.book_id = bk.id "
            + "LEFT JOIN t_reader r ON b.reader_id = r.id "
            + "LEFT JOIN t_user u ON b.operator_id = u.id ";

    // 构造条件；readerId 非空表示只看该读者的记录
    private String buildWhere(String keyword, Integer status, Long readerId, List<Object> params) {
        // 条件容器
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        // 书名、读者姓名或证号模糊匹配
        if (keyword != null && !keyword.trim().isEmpty()) {
            // 追加条件
            where.append(" AND (bk.title LIKE ? OR r.name LIKE ? OR r.reader_no LIKE ?) ");
            // 书名参数
            params.add("%" + keyword.trim() + "%");
            // 读者姓名参数
            params.add("%" + keyword.trim() + "%");
            // 读者证号参数
            params.add("%" + keyword.trim() + "%");
        }
        // 状态筛选
        if (status != null && status >= 0) {
            // 追加条件
            where.append(" AND b.status = ? ");
            // 状态参数
            params.add(status);
        }
        // 读者筛选：读者登录后只能看自己的记录
        if (readerId != null) {
            // 追加读者条件
            where.append(" AND b.reader_id = ? ");
            // 读者参数
            params.add(readerId);
        }
        // 返回条件
        return where.toString();
    }

    // 分页查询
    @Override
    public List<Borrow> findPage(String keyword, Integer status, Long readerId, int offset, int limit) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 条件片段
        String where = buildWhere(keyword, status, readerId, params);
        // 完整语句，按借出时间倒序
        String sql = BASE_SELECT + where + " ORDER BY b.borrow_time DESC, b.id DESC LIMIT ?, ?";
        // 分页参数
        params.add(offset);
        // 每页条数
        params.add(limit);
        // 执行查询
        return jdbcTemplate.query(sql, BORROW_MAPPER, params.toArray());
    }

    // 计数
    @Override
    public long count(String keyword, Integer status, Long readerId) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 条件片段
        String where = buildWhere(keyword, status, readerId, params);
        // 计数语句，需要联表才能按书名筛选
        String sql = "SELECT COUNT(*) FROM t_borrow b LEFT JOIN t_book bk ON b.book_id = bk.id "
                + "LEFT JOIN t_reader r ON b.reader_id = r.id " + where;
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, params.toArray());
        // 空值保护
        return n == null ? 0L : n;
    }

    // 按主键查询
    @Override
    public Borrow findById(Long id) {
        // 语句
        String sql = BASE_SELECT + " WHERE b.id = ?";
        // 执行查询
        List<Borrow> list = jdbcTemplate.query(sql, BORROW_MAPPER, id);
        // 返回结果
        return list.isEmpty() ? null : list.get(0);
    }

    // 新增借阅记录
    @Override
    public int insert(Borrow borrow) {
        // 插入语句
        String sql = "INSERT INTO t_borrow (book_id, reader_id, borrow_time, due_time, status, fine_amount, "
                + "operator_id, create_time) VALUES (?, ?, ?, ?, ?, ?, ?, NOW())";
        // 执行插入
        return jdbcTemplate.update(sql, borrow.getBookId(), borrow.getReaderId(),
                Timestamp.valueOf(borrow.getBorrowTime()), Timestamp.valueOf(borrow.getDueTime()),
                borrow.getStatus(), borrow.getFineAmount(), borrow.getOperatorId());
    }

    // 修改应还日期
    @Override
    public int updateDueTime(Long id, java.time.LocalDateTime dueTime) {
        // 更新语句
        String sql = "UPDATE t_borrow SET due_time = ? WHERE id = ?";
        // 执行更新
        return jdbcTemplate.update(sql, Timestamp.valueOf(dueTime), id);
    }

    // 删除借阅记录
    @Override
    public int deleteById(Long id) {
        // 删除语句
        String sql = "DELETE FROM t_borrow WHERE id = ?";
        // 执行删除
        return jdbcTemplate.update(sql, id);
    }

    // 归还更新
    @Override
    public int updateReturn(Long id, LocalDateTime returnTime, BigDecimal fineAmount) {
        // 更新语句：写入归还时间、状态改为已还、记录罚金
        String sql = "UPDATE t_borrow SET return_time = ?, status = 1, fine_amount = ?, "
                + "update_time = NOW() WHERE id = ? AND status IN (0, 2)";
        // 执行更新，返回 0 表示该记录已归还
        return jdbcTemplate.update(sql, Timestamp.valueOf(returnTime), fineAmount, id);
    }

    // 统计读者在借册数
    @Override
    public long countActiveByReader(Long readerId) {
        // 借出与逾期都算在借
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE reader_id = ? AND status IN (0, 2)";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, readerId);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 判断同一本书是否已被同一读者借走未还
    @Override
    public long countActiveByBookAndReader(Long bookId, Long readerId) {
        // 查询在借记录
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE book_id = ? AND reader_id = ? AND status IN (0, 2)";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, bookId, readerId);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 标记逾期
    @Override
    public int markOverdue() {
        // 借出状态且已过应还时间改为逾期
        String sql = "UPDATE t_borrow SET status = 2, update_time = NOW() "
                + "WHERE status = 0 AND due_time < NOW()";
        // 执行更新
        return jdbcTemplate.update(sql);
    }

    // 查询逾期未还记录
    @Override
    public List<Borrow> findOverdue() {
        // 逾期且未归还
        String sql = BASE_SELECT + " WHERE b.status = 2 AND b.return_time IS NULL ORDER BY b.due_time";
        // 执行查询
        return jdbcTemplate.query(sql, BORROW_MAPPER);
    }

    // 统计某本图书的借阅记录数
    @Override
    public long countByBook(Long bookId) {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE book_id = ?";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, bookId);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 统计某读者的借阅记录数
    @Override
    public long countByReader(Long readerId) {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE reader_id = ?";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, readerId);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 借阅总笔数
    @Override
    public long countAll() {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 在借笔数
    @Override
    public long countBorrowing() {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE status IN (0, 2)";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 逾期笔数
    @Override
    public long countOverdue() {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE status = 2";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 某读者的借阅总笔数
    @Override
    public long countAllByReader(Long readerId) {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE reader_id = ?";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, readerId);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 某读者的在借笔数
    @Override
    public long countBorrowingByReader(Long readerId) {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE status IN (0, 2) AND reader_id = ?";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, readerId);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 某读者的逾期笔数
    @Override
    public long countOverdueByReader(Long readerId) {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE status = 2 AND reader_id = ?";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, readerId);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 已还笔数
    @Override
    public long countReturned() {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE status = 1";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 罚金总额
    @Override
    public BigDecimal sumFine() {
        // 求和语句
        String sql = "SELECT COALESCE(SUM(fine_amount), 0) FROM t_borrow";
        // 查询结果
        BigDecimal n = jdbcTemplate.queryForObject(sql, BigDecimal.class);
        // 空值保护
        return n == null ? BigDecimal.ZERO : n;
    }

    // 按分类统计借阅次数
    @Override
    public List<Map<String, Object>> statsByCategory() {
        // 分类左连接借阅记录并计数
        String sql = "SELECT c.name AS name, COUNT(b.id) AS total FROM t_category c "
                + "LEFT JOIN t_book k ON k.category_id = c.id "
                + "LEFT JOIN t_borrow b ON b.book_id = k.id GROUP BY c.id ORDER BY total DESC";
        // 执行查询，返回 Map 列表
        return jdbcTemplate.queryForList(sql);
    }

    // 借阅排行
    @Override
    public List<Map<String, Object>> statsTopBooks(int limit) {
        // 按借阅次数倒序取前 N 本
        String sql = "SELECT k.title AS title, COUNT(b.id) AS total FROM t_borrow b "
                + "INNER JOIN t_book k ON b.book_id = k.id GROUP BY k.id ORDER BY total DESC LIMIT ?";
        // 执行查询
        return jdbcTemplate.queryForList(sql, limit);
    }

    // 按月统计借阅量
    @Override
    public List<Map<String, Object>> statsByMonth() {
        // 按年月分组统计
        String sql = "SELECT DATE_FORMAT(borrow_time, '%Y-%m') AS month, COUNT(*) AS total "
                + "FROM t_borrow GROUP BY month ORDER BY month DESC LIMIT 12";
        // 执行查询
        return jdbcTemplate.queryForList(sql);
    }
}
