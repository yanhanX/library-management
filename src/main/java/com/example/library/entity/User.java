package com.example.library.entity;

// 导入时间类型，对应表中的 DATETIME 字段
import java.time.LocalDateTime;

/**
 * 用户实体类，与表 t_user 一一对应。
 * 实体字段名采用驼峰，与下划线列名通过 SQL 别名映射。
 */
public class User {

    // 主键，对应列 id
    private Long id;
    // 登录账号，对应列 username
    private String username;
    // 密码密文，对应列 password，页面与日志中都不输出明文
    private String password;
    // 密码盐，对应列 salt
    private String salt;
    // 真实姓名，对应列 real_name
    private String realName;
    // 身份证号，对应列 id_card，敏感字段不用于日志展示
    private String idCard;
    // 手机号，对应列 phone
    private String phone;
    // 邮箱，对应列 email，可为空
    private String email;
    // 角色：0 管理员，1 读者，对应列 role
    private Integer role;
    // 绑定的读者档案编号，对应列 reader_id，管理员为空
    private Long readerId;
    // 状态：1 启用，0 停用，对应列 status
    private Integer status;
    // 连续失败次数，对应列 fail_count
    private Integer failCount;
    // 锁定截止时间，对应列 lock_until
    private LocalDateTime lockUntil;
    // 创建时间，对应列 create_time
    private LocalDateTime createTime;
    // 修改时间，对应列 update_time
    private LocalDateTime updateTime;

    // 无参构造，供框架反射创建对象
    public User() {
    }

    // 获取主键
    public Long getId() {
        // 返回主键值
        return id;
    }

    // 设置主键
    public void setId(Long id) {
        // 保存主键值
        this.id = id;
    }

    // 获取登录账号
    public String getUsername() {
        // 返回账号
        return username;
    }

    // 设置登录账号
    public void setUsername(String username) {
        // 保存账号
        this.username = username;
    }

    // 获取密码密文
    public String getPassword() {
        // 返回密文
        return password;
    }

    // 设置密码密文
    public void setPassword(String password) {
        // 保存密文
        this.password = password;
    }

    // 获取密码盐
    public String getSalt() {
        // 返回盐值
        return salt;
    }

    // 设置密码盐
    public void setSalt(String salt) {
        // 保存盐值
        this.salt = salt;
    }

    // 获取真实姓名
    public String getRealName() {
        // 返回姓名
        return realName;
    }

    // 设置真实姓名
    public void setRealName(String realName) {
        // 保存姓名
        this.realName = realName;
    }

    // 获取身份证号
    public String getIdCard() {
        // 返回身份证号
        return idCard;
    }

    // 设置身份证号
    public void setIdCard(String idCard) {
        // 保存身份证号
        this.idCard = idCard;
    }

    // 获取手机号
    public String getPhone() {
        // 返回手机号
        return phone;
    }

    // 设置手机号
    public void setPhone(String phone) {
        // 保存手机号
        this.phone = phone;
    }

    // 获取邮箱
    public String getEmail() {
        // 返回邮箱地址
        return email;
    }

    // 设置邮箱
    public void setEmail(String email) {
        // 保存邮箱地址
        this.email = email;
    }

    // 获取角色
    public Integer getRole() {
        // 返回角色值
        return role;
    }

    // 设置角色
    public void setRole(Integer role) {
        // 保存角色值
        this.role = role;
    }

    // 获取绑定的读者档案编号
    public Long getReaderId() {
        // 返回读者档案编号
        return readerId;
    }

    // 设置绑定的读者档案编号
    public void setReaderId(Long readerId) {
        // 保存读者档案编号
        this.readerId = readerId;
    }

    // 获取状态
    public Integer getStatus() {
        // 返回状态值
        return status;
    }

    // 设置状态
    public void setStatus(Integer status) {
        // 保存状态值
        this.status = status;
    }

    // 获取连续失败次数
    public Integer getFailCount() {
        // 返回失败次数
        return failCount;
    }

    // 设置连续失败次数
    public void setFailCount(Integer failCount) {
        // 保存失败次数
        this.failCount = failCount;
    }

    // 获取锁定截止时间
    public LocalDateTime getLockUntil() {
        // 返回锁定时间
        return lockUntil;
    }

    // 设置锁定截止时间
    public void setLockUntil(LocalDateTime lockUntil) {
        // 保存锁定时间
        this.lockUntil = lockUntil;
    }

    // 获取创建时间
    public LocalDateTime getCreateTime() {
        // 返回创建时间
        return createTime;
    }

    // 设置创建时间
    public void setCreateTime(LocalDateTime createTime) {
        // 保存创建时间
        this.createTime = createTime;
    }

    // 获取修改时间
    public LocalDateTime getUpdateTime() {
        // 返回修改时间
        return updateTime;
    }

    // 设置修改时间
    public void setUpdateTime(LocalDateTime updateTime) {
        // 保存修改时间
        this.updateTime = updateTime;
    }

    // 判断是否为管理员，供 JSP 与拦截器复用
    public boolean isAdmin() {
        // 角色为 0 时返回 true
        return role != null && role == 0;
    }

    // 判断是否为读者，供 JSP 与控制器复用
    public boolean isReader() {
        // 角色非 0 即读者
        return role != null && role != 0;
    }

    // 便于日志输出，不包含密码与盐
    @Override
    public String toString() {
        // 只拼接非敏感字段
        return "User{id=" + id + ", username=" + username + ", realName=" + realName + ", role=" + role
                + ", readerId=" + readerId + "}";
    }
}
