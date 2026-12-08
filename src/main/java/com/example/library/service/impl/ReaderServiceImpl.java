package com.example.library.service.impl;

// 导入读者实体
import com.example.library.entity.Reader;
// 导入用户实体，借书人取自登录账号
import com.example.library.entity.User;
// 导入身份证工具，用于解析性别
import com.example.library.util.IdCardUtil;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入业务异常
import com.example.library.common.ServiceException;
// 导入读者 DAO
import com.example.library.dao.ReaderDao;
// 导入借阅 DAO
import com.example.library.dao.BorrowDao;
// 导入业务接口
import com.example.library.service.ReaderService;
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
 * 读者业务实现：学号/证号唯一、在借校验、默认借阅额度。
 */
@Service
public class ReaderServiceImpl implements ReaderService {

    // 日志对象
    private static final Logger log = LoggerFactory.getLogger(ReaderServiceImpl.class);

    // 注入读者 DAO
    @Autowired
    private ReaderDao readerDao;
    // 注入借阅 DAO，删除前校验关联
    @Autowired
    private BorrowDao borrowDao;

    // 分页查询
    @Override
    public PageResult<Reader> page(String keyword, Integer status, int pageNum, int pageSize) {
        // 页码修正
        int page = pageNum < 1 ? 1 : pageNum;
        // 页大小限定
        int size = pageSize < 5 ? 10 : (pageSize > 50 ? 50 : pageSize);
        // 偏移量
        int offset = (page - 1) * size;
        // 总数
        long total = readerDao.count(keyword, status);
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
        List<Reader> rows = readerDao.findPage(keyword, status, offset, size);
        // 返回分页封装
        return new PageResult<Reader>(page, size, total, rows);
    }

    // 按主键查询
    @Override
    public Reader getById(Long id) {
        // 调用 DAO
        return readerDao.findById(id);
    }

    // 新增或修改
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void save(Reader reader) {
        // 证号去空格
        reader.setReaderNo(reader.getReaderNo() == null ? null : reader.getReaderNo().trim());
        // 姓名去空格
        reader.setName(reader.getName() == null ? null : reader.getName().trim());
        // 状态默认正常
        if (reader.getStatus() == null) {
            // 默认正常
            reader.setStatus(1);
        }
        // 性别默认男
        if (reader.getGender() == null) {
            // 默认男
            reader.setGender(1);
        }
        // 类型默认学生
        if (reader.getReaderType() == null) {
            // 默认学生
            reader.setReaderType(1);
        }
        // 借阅额度：学生 3 本，教师 10 本
        if (reader.getMaxBorrow() == null || reader.getMaxBorrow() < 1) {
            // 按类型给默认额度
            reader.setMaxBorrow(reader.getReaderType() == 2 ? 10 : 3);
        }
        // 按证号查询是否重复
        Reader sameNo = readerDao.findByReaderNo(reader.getReaderNo());
        // 新增流程
        if (reader.getId() == null) {
            // 重复则拒绝
            if (sameNo != null) {
                // 抛出异常
                throw new ServiceException("读者证号已存在：" + reader.getReaderNo());
            }
            // 执行插入
            readerDao.insert(reader);
            // 记录日志
            log.info("新增读者成功: {}", reader.getName());
            // 结束
            return;
        }
        // 修改时先查原记录
        Reader old = readerDao.findById(reader.getId());
        // 不存在则提示
        if (old == null) {
            // 抛出异常
            throw new ServiceException("读者不存在或已被删除");
        }
        // 证号不能与其他读者重复
        if (sameNo != null && !sameNo.getId().equals(reader.getId())) {
            // 抛出异常
            throw new ServiceException("读者证号已被其他读者占用：" + reader.getReaderNo());
        }
        // 执行更新
        readerDao.update(reader);
        // 记录日志
        log.info("修改读者成功: id={}, name={}", reader.getId(), reader.getName());
    }

    // 删除读者
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long id) {
        // 查询读者
        Reader reader = readerDao.findById(id);
        // 不存在则提示
        if (reader == null) {
            // 抛出异常
            throw new ServiceException("读者不存在或已被删除");
        }
        // 在借册数
        long borrowing = readerDao.countBorrowing(id);
        // 有在借则拒绝
        if (borrowing > 0) {
            // 抛出提示
            throw new ServiceException("该读者仍有 " + borrowing + " 册图书未归还，请先办理归还");
        }
        // 历史借阅记录数
        long history = borrowDao.countByReader(id);
        // 有历史记录时提示改为停用，避免外键冲突
        if (history > 0) {
            // 抛出提示
            throw new ServiceException("该读者存在 " + history + " 条历史借阅记录，不能删除，可改为挂失");
        }
        // 执行删除
        readerDao.delete(id);
        // 记录日志
        log.info("删除读者成功: id={}, name={}", id, reader.getName());
    }

    // 查询正常状态读者
    @Override
    public List<Reader> listActive() {
        // 调用 DAO
        return readerDao.findActive();
    }

    // 按登录账号取得读者档案，没有则自动建立
    @Override
    @Transactional(rollbackFor = Exception.class)
    public Reader getOrCreateForUser(User user) {
        // 未登录时直接给出提示
        if (user == null || user.getId() == null) {
            // 抛出业务异常
            throw new ServiceException("登录状态失效，请重新登录后再借书");
        }
        // 手机号不为空时优先按手机号找
        if (user.getPhone() != null && !user.getPhone().trim().isEmpty()) {
            // 查询同手机号读者
            Reader byPhone = readerDao.findByPhone(user.getPhone().trim());
            // 找到直接返回
            if (byPhone != null) {
                // 补上当前在借数量
                byPhone.setBorrowingCount((int) readerDao.countBorrowing(byPhone.getId()));
                // 返回读者档案
                return byPhone;
            }
        }
        // 按账号主键推导的证号再找一次，避免重复建档
        String generatedNo = "R" + String.format("%06d", user.getId());
        // 查询同证号读者
        Reader byNo = readerDao.findByReaderNo(generatedNo);
        // 找到直接返回
        if (byNo != null) {
            // 补上当前在借数量
            byNo.setBorrowingCount((int) readerDao.countBorrowing(byNo.getId()));
            // 返回读者档案
            return byNo;
        }
        // 新建读者档案
        Reader reader = new Reader();
        // 证号按账号主键生成
        reader.setReaderNo(generatedNo);
        // 姓名取账号实名
        reader.setName(user.getRealName() == null ? user.getUsername() : user.getRealName());
        // 性别优先从身份证解析
        reader.setGender("女".equals(IdCardUtil.gender(user.getIdCard())) ? 2 : 1);
        // 手机号为空时生成占位号码，保证读者表非空约束
        reader.setPhone(user.getPhone() == null || user.getPhone().trim().isEmpty()
                ? "130" + String.format("%08d", user.getId())
                : user.getPhone().trim());
        // 邮箱不再采集
        reader.setEmail(null);
        // 默认学生类型
        reader.setReaderType(1);
        // 默认可借 3 册
        reader.setMaxBorrow(3);
        // 状态正常
        reader.setStatus(1);
        // 写入读者表
        readerDao.insert(reader);
        // 记录日志
        log.info("为登录账号补建读者档案: 账号={}, 读者证号={}", user.getUsername(), reader.getReaderNo());
        // 重新查询以拿到完整字段
        Reader saved = readerDao.findByReaderNo(generatedNo);
        // 补上当前在借数量
        if (saved != null) {
            // 新档案在借数为 0
            saved.setBorrowingCount((int) readerDao.countBorrowing(saved.getId()));
        }
        // 返回完整档案
        return saved;
    }
}
