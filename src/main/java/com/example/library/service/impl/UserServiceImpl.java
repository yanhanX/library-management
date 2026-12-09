package com.example.library.service.impl;

// 导入用户实体
import com.example.library.entity.User;
// 导入注册表单
import com.example.library.entity.RegisterForm;
// 导入读者实体，注册后联动建读者
import com.example.library.entity.Reader;
// 导入读者 DAO，注册时同步写入读者表
import com.example.library.dao.ReaderDao;
// 导入业务异常
import com.example.library.common.ServiceException;
// 导入 DAO 接口
import com.example.library.dao.UserDao;
// 导入业务接口
import com.example.library.service.UserService;
// 导入登录计数接口
import com.example.library.service.LoginAttemptService;
// 导入密码工具
import com.example.library.util.PasswordUtil;
// 导入身份证校验工具
import com.example.library.util.IdCardUtil;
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
// 导入时间
import java.time.LocalDateTime;

/**
 * 用户业务实现：负责密码校验、连续失败锁定与密码修改。
 * 密码算法与 PasswordUtil 保持一致，数据库中只存盐与哈希。
 */
@Service
public class UserServiceImpl implements UserService {

    // 日志对象，记录登录成功与失败，不记录密码
    private static final Logger log = LoggerFactory.getLogger(UserServiceImpl.class);
    // 允许的最大连续失败次数
    private static final int MAX_FAIL = 5;
    // 锁定时长（分钟）
    private static final int LOCK_MINUTES = 10;

    // 注入用户 DAO
    @Autowired
    private UserDao userDao;
    // 注入登录计数服务，独立事务写入失败次数
    @Autowired
    private LoginAttemptService loginAttemptService;
    // 注入读者 DAO，注册账号时同步建立读者档案
    @Autowired
    private ReaderDao readerDao;

    // 登录校验
    @Override
    @Transactional(rollbackFor = Exception.class)
    public User login(String username, String password) {
        // 账号为空直接给出统一提示
        if (username == null || username.trim().isEmpty() || password == null || password.isEmpty()) {
            // 抛出业务异常，提示不区分账号或密码
            throw new ServiceException("账号或密码错误");
        }
        // 按账号查询用户
        User user = userDao.findByUsername(username.trim());
        // 账号不存在时同样提示“账号或密码错误”，防止账号探测
        if (user == null) {
            // 记录日志，仅用于内部排查
            log.info("登录失败，账号不存在: {}", username);
            // 统一提示
            throw new ServiceException("账号或密码错误");
        }
        // 检查账号状态
        if (user.getStatus() == null || user.getStatus() != 1) {
            // 停用账号给出明确提示，由管理员处理
            throw new ServiceException("账号已停用，请联系管理员");
        }
        // 检查是否处于锁定期
        if (user.getLockUntil() != null && user.getLockUntil().isAfter(LocalDateTime.now())) {
            // 提示剩余锁定时间
            throw new ServiceException("连续登录失败次数过多，账号已锁定，请稍后再试");
        }
        // 校验密码
        if (!PasswordUtil.matches(password, user.getSalt(), user.getPassword())) {
            // 累加失败次数
            int failCount = (user.getFailCount() == null ? 0 : user.getFailCount()) + 1;
            // 达到上限则设置锁定时间
            LocalDateTime lockUntil = failCount >= MAX_FAIL ? LocalDateTime.now().plusMinutes(LOCK_MINUTES) : null;
            // 用独立事务写入失败次数，避免随本次登录事务回滚而丢失
            loginAttemptService.recordFail(user.getUsername(), failCount, lockUntil);
            // 记录失败日志
            log.warn("登录失败，密码错误: {}, 连续失败 {} 次", username, failCount);
            // 达到上限时提示锁定
            if (lockUntil != null) {
                // 抛出锁定提示
                throw new ServiceException("连续登录失败 5 次，账号锁定 10 分钟");
            }
            // 统一密码错误提示
            throw new ServiceException("账号或密码错误");
        }
        // 登录成功，清零失败次数（独立事务，避免外层回滚）
        loginAttemptService.reset(user.getUsername());
        // 清空密码与盐，避免写入 Session 后泄露
        user.setPassword(null);
        // 清空盐
        user.setSalt(null);
        // 记录成功日志
        log.info("登录成功: {}, 角色: {}", user.getUsername(), user.getRole());
        // 返回登录用户
        return user;
    }

    // 自助注册
    @Override
    @Transactional(rollbackFor = Exception.class)
    public User register(RegisterForm form) {
        // 表单为空直接拒绝
        if (form == null) {
            // 抛出业务异常
            throw new ServiceException("注册信息不能为空");
        }
        // 账号去空格
        String username = form.getUsername() == null ? "" : form.getUsername().trim();
        // 姓名去空格
        String realName = form.getRealName() == null ? "" : form.getRealName().trim();
        // 身份证号规范化，去掉空格并把小写 x 转大写
        String idCard = IdCardUtil.normalize(form.getIdCard());
        // 手机号去空格
        String phone = form.getPhone() == null ? "" : form.getPhone().trim();
        // 密码原样取用，不去空格，避免用户设置的空格被悄悄改动
        String password = form.getPassword() == null ? "" : form.getPassword();
        // 确认密码
        String confirm = form.getConfirmPassword() == null ? "" : form.getConfirmPassword();

        // 账号非空
        if (username.isEmpty()) {
            // 抛出提示
            throw new ServiceException("账号不能为空");
        }
        // 账号格式二次校验，防止绕过前端
        if (!username.matches("^[A-Za-z][A-Za-z0-9_]{3,19}$")) {
            // 抛出提示
            throw new ServiceException("账号需为 4-20 位，以英文字母开头，可含字母、数字、下划线");
        }
        // 姓名必须是中文，长度 2-16，允许少数民族姓名中的间隔号
        if (!realName.matches("^[\\u4e00-\\u9fa5·]{2,16}$")) {
            // 抛出提示
            throw new ServiceException("姓名需填写 2-16 个中文字符，可包含间隔号“·”");
        }
        // 身份证号非空
        if (idCard.isEmpty()) {
            // 抛出提示
            throw new ServiceException("身份证号不能为空");
        }
        // 身份证号结构、出生日期与末位校验码复核
        if (!IdCardUtil.isValid(idCard)) {
            // 抛出提示
            throw new ServiceException("身份证号无效，请核对 18 位号码与最后一位校验码");
        }
        // 手机号必填
        if (phone.isEmpty()) {
            // 抛出提示
            throw new ServiceException("手机号不能为空");
        }
        // 手机号格式二次校验
        if (!phone.matches("^1[3-9]\\d{9}$")) {
            // 抛出提示
            throw new ServiceException("手机号格式不正确，需为 11 位中国大陆手机号");
        }
        // 密码长度
        if (password.length() < 6 || password.length() > 20) {
            // 抛出提示
            throw new ServiceException("密码长度需为 6-20 位");
        }
        // 密码复杂度：至少包含一个字母和一个数字
        if (!password.matches(".*[A-Za-z].*") || !password.matches(".*\\d.*")) {
            // 抛出提示
            throw new ServiceException("密码需同时包含字母和数字");
        }
        // 两次密码必须一致
        if (!password.equals(confirm)) {
            // 抛出提示
            throw new ServiceException("两次输入的密码不一致");
        }
        // 账号唯一性校验，提示比数据库报错友好
        if (userDao.findByUsername(username) != null) {
            // 抛出提示
            throw new ServiceException("该账号已被注册，请更换账号名");
        }
        // 手机号唯一性校验
        if (userDao.findByPhone(phone) != null) {
            // 抛出提示
            throw new ServiceException("该手机号已被注册，请更换手机号或直接登录");
        }
        // 身份证号唯一性校验，一证一号
        if (userDao.findByIdCard(idCard) != null) {
            // 抛出提示，不回显已有账号信息
            throw new ServiceException("该身份证号已完成实名注册，请直接登录或联系管理员");
        }
        // 生成随机盐
        String salt = PasswordUtil.randomSalt();
        // 计算加盐哈希
        String hash = PasswordUtil.hash(password, salt);
        // 组装用户对象
        User user = new User();
        // 登录账号
        user.setUsername(username);
        // 密码密文
        user.setPassword(hash);
        // 盐
        user.setSalt(salt);
        // 姓名
        user.setRealName(realName);
        // 身份证号，已通过校验位验证
        user.setIdCard(idCard);
        // 手机号，注册必填且唯一
        user.setPhone(phone);
        // 邮箱字段保留兼容，注册不再采集
        user.setEmail(null);
        // 自助注册一律为读者，管理员只能由初始化脚本产生
        user.setRole(1);
        // 状态启用
        user.setStatus(1);
        // 写入数据库，此时还没有读者档案
        userDao.insert(user);
        // 取出刚写入的账号，主键用于生成读者证号
        User saved = userDao.findByUsername(username);
        // 有主键才继续建立读者档案
        if (saved != null) {
            // 组装读者对象
            Reader reader = new Reader();
            // 读者证号用账号主键生成，保证唯一且可追溯
            reader.setReaderNo("R" + String.format("%06d", saved.getId()));
            // 姓名与账号实名一致
            reader.setName(realName);
            // 性别从身份证第 17 位解析
            reader.setGender("女".equals(IdCardUtil.gender(idCard)) ? 2 : 1);
            // 联系方式用注册手机号
            reader.setPhone(phone);
            // 邮箱注册不再采集，留空
            reader.setEmail(null);
            // 默认学生类型
            reader.setReaderType(1);
            // 默认可借 3 册
            reader.setMaxBorrow(3);
            // 状态正常
            reader.setStatus(1);
            // 写入读者表
            readerDao.insert(reader);
            // 取回读者主键，用于回写账号绑定
            Reader created = readerDao.findByPhone(phone);
            // 绑定到账号，读者登录后只能看自己的记录
            if (created != null) {
                // 回写 reader_id
                userDao.updateReaderId(saved.getId(), created.getId());
                // 记录联动结果
                log.info("注册联动建立读者档案: 账号={}, 读者证号={}", username, created.getReaderNo());
            }
        }
        // 记录日志，姓名保留便于核对，身份证号做掩码，不输出完整号码
        log.info("新用户注册成功: {}, 姓名: {}, 证件: {}", username, realName, IdCardUtil.mask(idCard));
        // 返回时清空敏感字段
        user.setPassword(null);
        // 清空盐
        user.setSalt(null);
        // 返回新用户
        return user;
    }

    // 统计账号数
    @Override
    public long countUsers() {
        // 调用 DAO
        return userDao.countAll();
    }

    // 按主键查询
    @Override
    public User getById(Long id) {
        // 查询并返回
        return userDao.findById(id);
    }

    // 修改密码
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void changePassword(Long userId, String oldPassword, String newPassword) {
        // 查询用户
        User user = userDao.findById(userId);
        // 用户不存在时提示
        if (user == null) {
            // 抛出异常
            throw new ServiceException("用户不存在");
        }
        // 校验原密码
        if (!PasswordUtil.matches(oldPassword, user.getSalt(), user.getPassword())) {
            // 提示原密码错误
            throw new ServiceException("原密码不正确");
        }
        // 校验新密码长度
        if (newPassword == null || newPassword.length() < 6 || newPassword.length() > 20) {
            // 提示长度要求
            throw new ServiceException("新密码长度需为 6 到 20 位");
        }
        // 生成新盐
        String salt = PasswordUtil.randomSalt();
        // 生成新哈希
        String hash = PasswordUtil.hash(newPassword, salt);
        // 更新数据库中的密码与盐
        userDao.updatePassword(userId, hash, salt);
        // 记录日志，不输出密码内容
        log.info("用户修改密码成功: {}", user.getUsername());
    }
}
