package com.example.library.dao;

// 导入读者实体
import com.example.library.entity.Reader;
// 导入列表接口
import java.util.List;

/**
 * 读者数据访问接口。
 */
public interface ReaderDao {

    // 分页查询，支持姓名/证号模糊与状态筛选
    List<Reader> findPage(String keyword, Integer status, int offset, int limit);

    // 统计满足条件的读者总数
    long count(String keyword, Integer status);

    // 按主键查询
    Reader findById(Long id);

    // 按证号查询，唯一性校验
    Reader findByReaderNo(String readerNo);

    // 按手机号查询，注册账号联动建读者时用于防重
    Reader findByPhone(String phone);

    // 新增读者
    int insert(Reader reader);

    // 修改读者
    int update(Reader reader);

    // 删除读者
    int delete(Long id);

    // 统计读者当前在借册数
    long countBorrowing(Long readerId);

    // 查询状态正常的读者，供借书下拉使用
    List<Reader> findActive();

    // 统计读者总数
    long countAll();
}
