package com.example.library.dao.impl;

// 导入罚金实体
import com.example.library.entity.Fine;
// 导入 DAO 接口
import com.example.library.dao.FineDao;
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
// 导入时间类型
import java.time.LocalDateTime;
// 导入列表实现
import java.util.ArrayList;
// 导入列表接口
import java.util.List;

/**
 * 罚金 DAO 实现。
 */
@Repository
public class FineDaoImpl implements FineDao {

    // 注入 JdbcTemplate
    @Autowired
    private JdbcTemplate jdbcTemplate;

    // 行映射器
    private static final RowMapper<Fine> FINE_MAPPER = (rs, rowNum) -> {
        // 创建罚金对象
        Fine fine = new Fine();
        // 主键
        fine.setId(rs.getLong("id"));
        // 借阅记录
        fine.setBorrowId(rs.getLong("borrow_id"));
        // 读者
        fine.setReaderId(rs.getLong("reader_id"));
        // 金额
        fine.setAmount(rs.getBigDecimal("amount"));
        // 原因
        fine.setReason(rs.getString("reason"));
        // 状态
        fine.setStatus(rs.getInt("status"));
        // 缴纳时间，可为空
        if (rs.getTimestamp("pay_time") != null) {
            // 转换时间
            fine.setPayTime(rs.getTimestamp("pay_time").toLocalDateTime());
        }
        // 读者姓名，联表列
        try {
            // 读取姓名
            fine.setReaderName(rs.getString("reader_name"));
        } catch (Exception ignore) {
            // 忽略缺列
        }
        // 书名，联表列
        try {
            // 读取书名
            fine.setBookTitle(rs.getString("book_title"));
        } catch (Exception ignore) {
            // 忽略缺列
        }
        // 返回对象
        return fine;
    };

    // 新增罚金
    @Override
    public int insert(Fine fine) {
        // 插入语句
        String sql = "INSERT INTO t_fine (borrow_id, reader_id, amount, reason, status, create_time) "
                + "VALUES (?, ?, ?, ?, ?, NOW())";
        // 执行插入
        return jdbcTemplate.update(sql, fine.getBorrowId(), fine.getReaderId(), fine.getAmount(),
                fine.getReason(), fine.getStatus());
    }

    // 按借阅记录查询
    @Override
    public Fine findByBorrowId(Long borrowId) {
        // 查询语句
        String sql = "SELECT * FROM t_fine WHERE borrow_id = ? ORDER BY id DESC LIMIT 1";
        // 执行查询
        List<Fine> list = jdbcTemplate.query(sql, FINE_MAPPER, borrowId);
        // 返回结果
        return list.isEmpty() ? null : list.get(0);
    }

    // 按主键查询
    @Override
    public Fine findById(Long id) {
        // 参数为空直接返回
        if (id == null) {
            // 空结果
            return null;
        }
        // 查询语句
        String sql = "SELECT * FROM t_fine WHERE id = ?";
        // 执行查询
        List<Fine> list = jdbcTemplate.query(sql, FINE_MAPPER, id);
        // 返回第一条或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 查询罚金对应借阅的经办人
    @Override
    public Long findOperatorIdByFineId(Long fineId) {
        // 参数为空直接返回
        if (fineId == null) {
            // 空结果
            return null;
        }
        // 通过借阅表关联经办人
        String sql = "SELECT b.operator_id FROM t_fine f LEFT JOIN t_borrow b ON f.borrow_id = b.id WHERE f.id = ?";
        // 执行查询
        List<Long> list = jdbcTemplate.queryForList(sql, Long.class, fineId);
        // 返回第一条或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 分页查询
    @Override
    public List<Fine> findPage(Integer status, Long operatorId, int offset, int limit) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 基础语句，联表带出读者与图书
        StringBuilder sql = new StringBuilder("SELECT f.*, r.name AS reader_name, k.title AS book_title "
                + "FROM t_fine f LEFT JOIN t_reader r ON f.reader_id = r.id "
                + "LEFT JOIN t_borrow b ON f.borrow_id = b.id "
                + "LEFT JOIN t_book k ON b.book_id = k.id WHERE 1 = 1 ");
        // 状态条件
        if (status != null && status >= 0) {
            // 追加条件
            sql.append(" AND f.status = ? ");
            // 追加参数
            params.add(status);
        }
        // 经办人条件：只显示自己经办的借阅产生的罚金
        if (operatorId != null) {
            // 通过借阅表关联经办人
            sql.append(" AND b.operator_id = ? ");
            // 追加经办人参数
            params.add(operatorId);
        }
        // 排序与分页
        sql.append(" ORDER BY f.id DESC LIMIT ?, ?");
        // 分页参数
        params.add(offset);
        // 每页条数
        params.add(limit);
        // 执行查询
        return jdbcTemplate.query(sql.toString(), FINE_MAPPER, params.toArray());
    }

    // 计数
    @Override
    public long count(Integer status, Long operatorId) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 基础语句，需要借阅表才能按经办人筛选
        StringBuilder sql = new StringBuilder("SELECT COUNT(*) FROM t_fine f "
                + "LEFT JOIN t_borrow b ON f.borrow_id = b.id WHERE 1 = 1 ");
        // 状态条件
        if (status != null && status >= 0) {
            // 追加条件
            sql.append(" AND f.status = ? ");
            // 追加参数
            params.add(status);
        }
        // 经办人条件
        if (operatorId != null) {
            // 只统计自己经办的罚金
            sql.append(" AND b.operator_id = ? ");
            // 追加参数
            params.add(operatorId);
        }
        // 执行查询
        Long n = jdbcTemplate.queryForObject(sql.toString(), Long.class, params.toArray());
        // 空值保护
        return n == null ? 0L : n;
    }

    // 标记已缴
    @Override
    public int pay(Long id) {
        // 更新语句
        String sql = "UPDATE t_fine SET status = 1, pay_time = ?, update_time = NOW() WHERE id = ? AND status = 0";
        // 执行更新
        return jdbcTemplate.update(sql, java.sql.Timestamp.valueOf(LocalDateTime.now()), id);
    }

    // 读者未缴合计
    @Override
    public BigDecimal sumUnpaidByReader(Long readerId) {
        // 求和语句
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM t_fine WHERE reader_id = ? AND status = 0";
        // 查询结果
        BigDecimal n = jdbcTemplate.queryForObject(sql, BigDecimal.class, readerId);
        // 空值保护
        return n == null ? BigDecimal.ZERO : n;
    }

    // 未缴总额
    @Override
    public BigDecimal sumUnpaid() {
        // 求和语句
        String sql = "SELECT COALESCE(SUM(amount), 0) FROM t_fine WHERE status = 0";
        // 查询结果
        BigDecimal n = jdbcTemplate.queryForObject(sql, BigDecimal.class);
        // 空值保护
        return n == null ? BigDecimal.ZERO : n;
    }

    // 某账号经办的未缴罚金
    @Override
    public BigDecimal sumUnpaidByOperator(Long operatorId) {
        // 通过借阅表关联经办人
        String sql = "SELECT COALESCE(SUM(f.amount), 0) FROM t_fine f "
                + "LEFT JOIN t_borrow b ON f.borrow_id = b.id WHERE f.status = 0 AND b.operator_id = ?";
        // 查询结果
        BigDecimal n = jdbcTemplate.queryForObject(sql, BigDecimal.class, operatorId);
        // 空值保护
        return n == null ? BigDecimal.ZERO : n;
    }
}
