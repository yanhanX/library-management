package com.example.library.service;

// 导入映射类型
import java.util.Map;

/**
 * 统计报表业务接口，只在首页看板与报表页使用。
 */
public interface ReportService {

    // 首页看板数据：图书、读者、借阅、罚金的汇总指标
    // 看板数据；operatorId 为空表示全馆，非空表示只统计该账号经办
    Map<String, Object> dashboard(Long operatorId);

    // 报表页数据：分类统计、借阅排行、月度趋势
    Map<String, Object> report();
}
