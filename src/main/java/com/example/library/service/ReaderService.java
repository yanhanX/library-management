package com.example.library.service;

// 导入读者实体
import com.example.library.entity.Reader;
// 导入分页结果
import com.example.library.common.PageResult;
// 导入列表接口
import java.util.List;

/**
 * 读者业务接口。
 */
public interface ReaderService {

    // 分页查询读者
    PageResult<Reader> page(String keyword, Integer status, int pageNum, int pageSize);

    // 按主键查询
    Reader getById(Long id);

    // 新增或修改读者
    void save(Reader reader);

    // 删除读者，存在借阅记录时拒绝
    void delete(Long id);

    // 查询正常状态读者，供管理端查看
    List<Reader> listActive();

    // 按登录账号取得读者档案；没有则自动建立，保证借书人就是当前账号
    Reader getOrCreateForUser(com.example.library.entity.User user);
}
