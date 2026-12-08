<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>统计报表</h2>
    <%-- 说明 --%>
    <div class="text-muted" style="font-size:13px;">数据实时统计，刷新即可更新</div>
</div>
<%-- 汇总指标 --%>
<div class="row g-3">
    <%-- 累计借阅 --%>
    <div class="col-6 col-lg-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 数值 --%>
            <div class="stat-value">${data.borrowTotal}</div>
            <%-- 标签 --%>
            <div class="stat-label">累计借阅笔数</div>
        </div>
    </div>
    <%-- 在借 --%>
    <div class="col-6 col-lg-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 数值 --%>
            <div class="stat-value">${data.borrowActive}</div>
            <%-- 标签 --%>
            <div class="stat-label">当前在借</div>
        </div>
    </div>
    <%-- 逾期 --%>
    <div class="col-6 col-lg-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 数值 --%>
            <div class="stat-value text-danger">${data.overdueTotal}</div>
            <%-- 标签 --%>
            <div class="stat-label">逾期未还</div>
        </div>
    </div>
    <%-- 未缴罚金 --%>
    <div class="col-6 col-lg-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 数值 --%>
            <div class="stat-value">￥${data.unpaidFine}</div>
            <%-- 标签 --%>
            <div class="stat-label">未缴罚金</div>
        </div>
    </div>
</div>
<%-- 两列布局：分类统计与借阅排行 --%>
<div class="row g-3 mt-1">
    <%-- 左侧：分类借阅统计 --%>
    <div class="col-lg-6">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 小标题 --%>
            <h6 class="mb-3">各分类借阅量</h6>
            <%-- 表格 --%>
            <table class="table table-sm mb-0">
                <%-- 表头 --%>
                <thead>
                <%-- 表格行 --%>
                <tr>
                    <%-- 分类 --%>
                    <th>分类</th>
                    <%-- 借阅次数 --%>
                    <th style="width:90px">借阅次数</th>
                    <%-- 占比条 --%>
                    <th style="width:160px">占比</th>
                </tr>
                </thead>
                <%-- 表体 --%>
                <tbody>
                <%-- 遍历分类统计 --%>
                <c:forEach var="row" items="${data.categoryStats}">
                    <%-- 表格行 --%>
                    <tr>
                        <%-- 分类名 --%>
                        <td>${row.name}</td>
                        <%-- 借阅次数 --%>
                        <td>${row.total}</td>
                        <%-- 进度条，宽度按次数比例（最大按 10 估算） --%>
                        <td>
                            <%-- 进度条容器 --%>
                            <div class="progress" style="height:8px;">
                                <%-- 进度条宽度 --%>
                                <div class="progress-bar" role="progressbar"
                                     style="width:${row.total * 10}%;"></div>
                            </div>
                        </td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
    <%-- 右侧：借阅排行 --%>
    <div class="col-lg-6">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 小标题 --%>
            <h6 class="mb-3">图书借阅排行（前 10）</h6>
            <%-- 表格 --%>
            <table class="table table-sm mb-0">
                <%-- 表头 --%>
                <thead>
                <%-- 表格行 --%>
                <tr>
                    <%-- 排名 --%>
                    <th style="width:60px">排名</th>
                    <%-- 书名 --%>
                    <th>书名</th>
                    <%-- 次数 --%>
                    <th style="width:90px">借阅次数</th>
                </tr>
                </thead>
                <%-- 表体 --%>
                <tbody>
                <%-- 空数据提示 --%>
                <c:if test="${empty data.topBooks}">
                    <%-- 提示行 --%>
                    <tr>
                        <%-- 文字 --%>
                        <td colspan="3" class="text-center text-muted py-3">暂无借阅数据</td>
                    </tr>
                </c:if>
                <%-- 遍历排行 --%>
                <c:forEach var="row" items="${data.topBooks}" varStatus="st">
                    <%-- 表格行 --%>
                    <tr>
                        <%-- 排名 --%>
                        <td>${st.index + 1}</td>
                        <%-- 书名 --%>
                        <td>${row.title}</td>
                        <%-- 次数 --%>
                        <td>${row.total}</td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </div>
</div>
<%-- 月度趋势 --%>
<div class="table-card mt-3">
    <%-- 小标题 --%>
    <h6 class="pt-2 pb-2">近 12 个月借阅量</h6>
    <%-- 表格 --%>
    <table class="table table-sm mb-0">
        <%-- 表头 --%>
        <thead>
        <%-- 表格行 --%>
        <tr>
            <%-- 月份 --%>
            <th style="width:140px">月份</th>
            <%-- 借阅量 --%>
            <th style="width:90px">借阅量</th>
            <%-- 趋势条 --%>
            <th>趋势</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 空数据 --%>
        <c:if test="${empty data.monthStats}">
            <%-- 提示行 --%>
            <tr>
                <%-- 文字 --%>
                <td colspan="3" class="text-center text-muted py-3">暂无月度数据</td>
            </tr>
        </c:if>
        <%-- 遍历月度统计 --%>
        <c:forEach var="row" items="${data.monthStats}">
            <%-- 表格行 --%>
            <tr>
                <%-- 月份 --%>
                <td>${row.month}</td>
                <%-- 借阅量 --%>
                <td>${row.total}</td>
                <%-- 趋势条 --%>
                <td>
                    <%-- 进度条容器 --%>
                    <div class="progress" style="height:8px;">
                        <%-- 进度条 --%>
                        <div class="progress-bar bg-info" role="progressbar"
                             style="width:${row.total * 10}%;"></div>
                    </div>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
</div>
<%-- 页脚 --%>
<%@ include file="../common/footer.jsp" %>
