package com.example.library.dao.impl;

// 导入用户实体
import com.example.library.entity.User;
// 导入 DAO 接口
import com.example.library.dao.UserDao;
// 导入 JdbcTemplate
import org.springframework.jdbc.core.JdbcTemplate;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入行映射接口
import org.springframework.jdbc.core.RowMapper;
// 导入仓储注解
import org.springframework.stereotype.Repository;
// 导入 SQL 时间类型
import java.sql.Timestamp;
// 导入时间类型
import java.time.LocalDateTime;
// 导入列表接口
import java.util.List;

/**
 * 用户 DAO 实现，使用参数化 SQL 查询与更新。
 */
@Repository
public class UserDaoImpl implements UserDao {

    // 注入 JdbcTemplate
    @Autowired
    private JdbcTemplate jdbcTemplate;

    // 行映射器：结果集转 User
    private static final RowMapper<User> USER_MAPPER = (rs, rowNum) -> {
        // 创建用户对象
        User user = new User();
        // 主键
        user.setId(rs.getLong("id"));
        // 登录账号
        user.setUsername(rs.getString("username"));
        // 密码密文
        user.setPassword(rs.getString("password"));
        // 密码盐
        user.setSalt(rs.getString("salt"));
        // 真实姓名
        user.setRealName(rs.getString("real_name"));
        // 身份证号，可为空
        user.setIdCard(rs.getString("id_card"));
        // 手机号，可为空
        user.setPhone(rs.getString("phone"));
        // 邮箱，可为空
        user.setEmail(rs.getString("email"));
        // 角色
        user.setRole(rs.getInt("role"));
        // 绑定的读者档案编号，管理员为空
        long readerId = rs.getLong("reader_id");
        // 非 0 说明有绑定
        if (!rs.wasNull()) {
            // 写入编号
            user.setReaderId(readerId);
        }
        // 状态
        user.setStatus(rs.getInt("status"));
        // 失败次数
        user.setFailCount(rs.getInt("fail_count"));
        // 锁定时间，可为空
        Timestamp lock = rs.getTimestamp("lock_until");
        // 非空时转换
        if (lock != null) {
            // 转为 LocalDateTime
            user.setLockUntil(lock.toLocalDateTime());
        }
        // 返回对象
        return user;
    };

    // 按账号查询
    @Override
    public User findByUsername(String username) {
        // 参数化查询语句
        String sql = "SELECT * FROM t_user WHERE username = ?";
        // 执行查询
        List<User> list = jdbcTemplate.query(sql, USER_MAPPER, username);
        // 返回第一条或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 按主键查询
    @Override
    public User findById(Long id) {
        // 参数化查询语句
        String sql = "SELECT * FROM t_user WHERE id = ?";
        // 执行查询
        List<User> list = jdbcTemplate.query(sql, USER_MAPPER, id);
        // 返回第一条或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 更新失败次数
    @Override
    public int updateFail(String username, int failCount, LocalDateTime lockUntil) {
        // 更新语句，锁定时间为空时写入 NULL
        String sql = "UPDATE t_user SET fail_count = ?, lock_until = ?, update_time = NOW() WHERE username = ?";
        // 时间转 Timestamp，允许 null
        Timestamp ts = lockUntil == null ? null : Timestamp.valueOf(lockUntil);
        // 执行更新
        return jdbcTemplate.update(sql, failCount, ts, username);
    }

    // 登录成功后清零
    @Override
    public int resetFail(String username) {
        // 更新语句
        String sql = "UPDATE t_user SET fail_count = 0, lock_until = NULL, update_time = NOW() WHERE username = ?";
        // 执行更新
        return jdbcTemplate.update(sql, username);
    }

    // 更新密码与盐
    @Override
    public int updatePassword(Long id, String password, String salt) {
        // 更新语句
        String sql = "UPDATE t_user SET password = ?, salt = ?, update_time = NOW() WHERE id = ?";
        // 执行更新
        return jdbcTemplate.update(sql, password, salt, id);
    }

    // 按邮箱查询
    @Override
    public User findByEmail(String email) {
        // 邮箱为空时直接返回 null，避免 null 参与等值比较
        if (email == null || email.trim().isEmpty()) {
            // 直接返回
            return null;
        }
        // 参数化查询，只查非空邮箱
        String sql = "SELECT * FROM t_user WHERE email = ? AND email IS NOT NULL LIMIT 1";
        // 执行查询
        List<User> list = jdbcTemplate.query(sql, USER_MAPPER, email.trim());
        // 返回第一条或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 按身份证号查询
    @Override
    public User findByIdCard(String idCard) {
        // 号码为空时直接返回 null
        if (idCard == null || idCard.trim().isEmpty()) {
            // 直接返回
            return null;
        }
        // 参数化查询
        String sql = "SELECT * FROM t_user WHERE id_card = ? AND id_card IS NOT NULL LIMIT 1";
        // 执行查询
        List<User> list = jdbcTemplate.query(sql, USER_MAPPER, idCard.trim().toUpperCase());
        // 返回第一条或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 按手机号查询
    @Override
    public User findByPhone(String phone) {
        // 手机号为空时不执行查询
        if (phone == null || phone.trim().isEmpty()) {
            // 返回空
            return null;
        }
        // 参数化查询
        String sql = "SELECT * FROM t_user WHERE phone = ? AND phone IS NOT NULL LIMIT 1";
        // 执行查询
        List<User> list = jdbcTemplate.query(sql, USER_MAPPER, phone.trim());
        // 返回第一条或空
        return list.isEmpty() ? null : list.get(0);
    }

    // 新增用户
    @Override
    public int insert(User user) {
        // 插入语句：密码字段只写入密文与盐，注册手机号唯一
        String sql = "INSERT INTO t_user (username, password, salt, real_name, id_card, phone, email, role, reader_id, "
                + "status, fail_count, create_time) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, NOW())";
        // 执行插入，注册的旧 email 字段保持为空，读者编号由后续步骤回写
        return jdbcTemplate.update(sql, user.getUsername(), user.getPassword(), user.getSalt(),
                user.getRealName(), user.getIdCard(), user.getPhone(), user.getEmail(), user.getRole(),
                user.getReaderId(), user.getStatus());
    }

    // 绑定读者档案
    @Override
    public int updateReaderId(Long userId, Long readerId) {
        // 更新语句
        String sql = "UPDATE t_user SET reader_id = ?, update_time = NOW() WHERE id = ?";
        // 执行更新
        return jdbcTemplate.update(sql, readerId, userId);
    }

    // 统计用户总数
    @Override
    public long countAll() {
        // 计数语句
        String sql = "SELECT COUNT(*) FROM t_user";
        // 查询结果
        Long n = jdbcTemplate.queryForObject(sql, Long.class);
        // 空值保护
        return n == null ? 0L : n;
    }
}
