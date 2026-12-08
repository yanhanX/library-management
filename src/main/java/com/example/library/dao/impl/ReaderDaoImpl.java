package com.example.library.dao.impl;

// 导入读者实体
import com.example.library.entity.Reader;
// 导入 DAO 接口
import com.example.library.dao.ReaderDao;
// 导入 JdbcTemplate
import org.springframework.jdbc.core.JdbcTemplate;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入行映射接口
import org.springframework.jdbc.core.RowMapper;
// 导入仓储注解
import org.springframework.stereotype.Repository;
// 导入列表实现
import java.util.ArrayList;
// 导入列表接口
import java.util.List;

/**
 * 读者 DAO 实现。
 */
@Repository
public class ReaderDaoImpl implements ReaderDao {

    // 注入 JdbcTemplate
    @Autowired
    private JdbcTemplate jdbcTemplate;

    // 行映射器
    private static final RowMapper<Reader> READER_MAPPER = (rs, rowNum) -> {
        // 创建读者对象
        Reader reader = new Reader();
        // 主键
        reader.setId(rs.getLong("id"));
        // 证号
        reader.setReaderNo(rs.getString("reader_no"));
        // 姓名
        reader.setName(rs.getString("name"));
        // 性别
        reader.setGender(rs.getInt("gender"));
        // 手机号
        reader.setPhone(rs.getString("phone"));
        // 邮箱
        reader.setEmail(rs.getString("email"));
        // 类型
        reader.setReaderType(rs.getInt("reader_type"));
        // 最大可借册数
        reader.setMaxBorrow(rs.getInt("max_borrow"));
        // 状态
        reader.setStatus(rs.getInt("status"));
        // 在借册数，联表统计列
        try {
            // 读取统计列
            reader.setBorrowingCount(rs.getInt("borrowing_count"));
        } catch (Exception ignore) {
            // 无统计列时忽略
        }
        // 返回对象
        return reader;
    };

    // 构造查询条件，参数走占位符
    private String buildWhere(String keyword, Integer status, List<Object> params) {
        // 条件容器
        StringBuilder where = new StringBuilder(" WHERE 1 = 1 ");
        // 姓名或证号模糊匹配
        if (keyword != null && !keyword.trim().isEmpty()) {
            // 追加条件
            where.append(" AND (r.name LIKE ? OR r.reader_no LIKE ?) ");
            // 参数一
            params.add("%" + keyword.trim() + "%");
            // 参数二
            params.add("%" + keyword.trim() + "%");
        }
        // 状态筛选
        if (status != null && status >= 0) {
            // 追加条件
            where.append(" AND r.status = ? ");
            // 参数
            params.add(status);
        }
        // 返回条件
        return where.toString();
    }

    // 分页查询
    @Override
    public List<Reader> findPage(String keyword, Integer status, int offset, int limit) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 条件片段
        String where = buildWhere(keyword, status, params);
        // 查询语句：子查询统计在借册数
        String sql = "SELECT r.*, (SELECT COUNT(*) FROM t_borrow b WHERE b.reader_id = r.id AND b.status IN (0,2)) "
                + "AS borrowing_count FROM t_reader r " + where + " ORDER BY r.id DESC LIMIT ?, ?";
        // 分页参数
        params.add(offset);
        // 每页条数
        params.add(limit);
        // 执行查询
        return jdbcTemplate.query(sql, READER_MAPPER, params.toArray());
    }

    // 计数
    @Override
    public long count(String keyword, Integer status) {
        // 参数容器
        List<Object> params = new ArrayList<Object>();
        // 条件片段
        String where = buildWhere(keyword, status, params);
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_reader r " + where;
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, params.toArray());
        // 空值保护
        return n == null ? 0L : n;
    }

    // 按主键查询
    @Override
    public Reader findById(Long id) {
        // 查询语句
        String sql = "SELECT r.*, (SELECT COUNT(*) FROM t_borrow b WHERE b.reader_id = r.id AND b.status IN (0,2)) "
                + "AS borrowing_count FROM t_reader r WHERE r.id = ?";
        // 执行查询
        List<Reader> list = jdbcTemplate.query(sql, READER_MAPPER, id);
        // 返回结果
        return list.isEmpty() ? null : list.get(0);
    }

    // 按证号查询
    @Override
    public Reader findByReaderNo(String readerNo) {
        // 查询语句
        String sql = "SELECT * FROM t_reader WHERE reader_no = ?";
        // 执行查询
        List<Reader> list = jdbcTemplate.query(sql, READER_MAPPER, readerNo);
        // 返回结果
        return list.isEmpty() ? null : list.get(0);
    }

    // 按手机号查询
    @Override
    public Reader findByPhone(String phone) {
        // 手机号为空时直接返回空
        if (phone == null || phone.trim().isEmpty()) {
            // 返回空
            return null;
        }
        // 参数化查询
        String sql = "SELECT * FROM t_reader WHERE phone = ? LIMIT 1";
        // 执行查询
        List<Reader> list = jdbcTemplate.query(sql, READER_MAPPER, phone.trim());
        // 返回第一条或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 新增读者
    @Override
    public int insert(Reader reader) {
        // 插入语句
        String sql = "INSERT INTO t_reader (reader_no, name, gender, phone, email, reader_type, "
                + "max_borrow, status, create_time) VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW())";
        // 执行插入
        return jdbcTemplate.update(sql, reader.getReaderNo(), reader.getName(), reader.getGender(),
                reader.getPhone(), reader.getEmail(), reader.getReaderType(), reader.getMaxBorrow(),
                reader.getStatus());
    }

    // 修改读者
    @Override
    public int update(Reader reader) {
        // 更新语句
        String sql = "UPDATE t_reader SET reader_no = ?, name = ?, gender = ?, phone = ?, email = ?, "
                + "reader_type = ?, max_borrow = ?, status = ?, update_time = NOW() WHERE id = ?";
        // 执行更新
        return jdbcTemplate.update(sql, reader.getReaderNo(), reader.getName(), reader.getGender(),
                reader.getPhone(), reader.getEmail(), reader.getReaderType(), reader.getMaxBorrow(),
                reader.getStatus(), reader.getId());
    }

    // 删除读者
    @Override
    public int delete(Long id) {
        // 删除语句，外键约束阻止删除有借阅记录的读者
        String sql = "DELETE FROM t_reader WHERE id = ?";
        // 执行删除
        return jdbcTemplate.update(sql, id);
    }

    // 统计在借册数
    @Override
    public long countBorrowing(Long readerId) {
        // 借出中与逾期的记录都算在借
        String sql = "SELECT COUNT(*) FROM t_borrow WHERE reader_id = ? AND status IN (0, 2)";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class, readerId);
        // 空值保护
        return n == null ? 0L : n;
    }

    // 查询正常状态读者
    @Override
    public List<Reader> findActive() {
        // 只取状态正常
        String sql = "SELECT r.*, (SELECT COUNT(*) FROM t_borrow b WHERE b.reader_id = r.id AND b.status IN (0,2)) "
                + "AS borrowing_count FROM t_reader r WHERE r.status = 1 ORDER BY r.reader_no";
        // 执行查询
        return jdbcTemplate.query(sql, READER_MAPPER);
    }

    // 统计读者总数
    @Override
    public long countAll() {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_reader";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }
}
