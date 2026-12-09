package com.example.library.service.impl;

// 导入借阅 DAO
import com.example.library.dao.BorrowDao;
// 导入图书 DAO
import com.example.library.dao.BookDao;
// 导入罚金 DAO
import com.example.library.dao.FineDao;
// 导入读者 DAO
import com.example.library.dao.ReaderDao;
// 导入业务接口
import com.example.library.service.ReportService;
// 导入注入注解
import org.springframework.beans.factory.annotation.Autowired;
// 导入服务注解
import org.springframework.stereotype.Service;
// 导入有序映射
import java.util.LinkedHashMap;
// 导入映射类型
import java.util.Map;

/**
 * 统计报表业务实现：只做数据汇总，不涉及写操作。
 */
@Service
public class ReportServiceImpl implements ReportService {

    // 注入图书 DAO
    @Autowired
    private BookDao bookDao;
    // 注入读者 DAO
    @Autowired
    private ReaderDao readerDao;
    // 注入借阅 DAO
    @Autowired
    private BorrowDao borrowDao;
    // 注入罚金 DAO
    @Autowired
    private FineDao fineDao;

    // 首页看板
    @Override
    public Map<String, Object> dashboard(Long operatorId) {
        // 使用有序 Map 保证页面展示顺序稳定
        Map<String, Object> data = new LinkedHashMap<String, Object>();
        // 是否只统计本人
        boolean mine = operatorId != null;
        // 图书品种数（馆藏为共享数据，始终全馆）
        data.put("bookKinds", bookDao.countAll());
        // 馆藏册数
        data.put("bookTotal", bookDao.sumTotal());
        // 可借册数
        data.put("bookAvailable", bookDao.sumAvailable());
        // 读者总数
        data.put("readerTotal", readerDao.countAll());
        // 借阅总笔数：本人或全馆
        data.put("borrowTotal", mine ? borrowDao.countAllByOperator(operatorId) : borrowDao.countAll());
        // 当前在借笔数：本人或全馆
        data.put("borrowActive", mine ? borrowDao.countBorrowingByOperator(operatorId) : borrowDao.countBorrowing());
        // 逾期笔数：本人或全馆
        data.put("overdueTotal", mine ? borrowDao.countOverdueByOperator(operatorId) : borrowDao.countOverdue());
        // 未缴罚金：本人或全馆
        data.put("unpaidFine", mine ? fineDao.sumUnpaidByOperator(operatorId) : fineDao.sumUnpaid());
        // 标记统计口径，页面据此显示提示
        data.put("scopeMine", mine);
        // 返回汇总
        return data;
    }

    // 报表数据
    @Override
    public Map<String, Object> report() {
        // 刷新逾期标记，保证统计口径一致
        borrowDao.markOverdue();
        // 结果容器
        Map<String, Object> data = new LinkedHashMap<String, Object>();
        // 分类借阅统计
        data.put("categoryStats", borrowDao.statsByCategory());
        // 借阅排行前 10
        data.put("topBooks", borrowDao.statsTopBooks(10));
        // 近 12 个月借阅量
        data.put("monthStats", borrowDao.statsByMonth());
        // 基础指标
        data.putAll(dashboard(null));
        // 返回
        return data;
    }
}
