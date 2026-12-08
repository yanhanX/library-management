<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>逾期清单</h2>
    <%-- 返回借阅列表 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/borrow/list">返回借阅列表</a>
</div>
<%-- 说明提示 --%>
<div class="alert alert-warning py-2" style="font-size:13px;">
    <%-- 计费规则说明 --%>
    逾期罚金按 0.5 元/天计算，归还时自动写入借阅记录并生成罚金单。
</div>
<%-- 表格容器 --%>
<div class="table-card">
    <%-- 表格 --%>
    <table class="table table-hover align-middle mb-0">
        <%-- 表头 --%>
        <thead>
        <%-- 表格行 --%>
        <tr>
            <%-- 序号 --%>
            <th style="width:60px">序号</th>
            <%-- 图书 --%>
            <th>图书</th>
            <%-- 读者 --%>
            <th>读者</th>
            <%-- 联系方式 --%>
            <th>读者证号</th>
            <%-- 应还时间 --%>
            <th>应还时间</th>
            <%-- 逾期天数 --%>
            <th>逾期天数</th>
            <%-- 预估罚金 --%>
            <th>预估罚金</th>
            <%-- 操作 --%>
            <th style="width:90px">操作</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 空数据 --%>
        <c:if test="${empty rows}">
            <%-- 提示 --%>
            <tr>
                <%-- 文字 --%>
                <td colspan="9"><div class="empty"><div class="empty-ico">◷</div>当前没有逾期记录</div></td>
            </tr>
        </c:if>
        <%-- 遍历逾期记录 --%>
        <c:forEach var="b" items="${rows}" varStatus="st">
            <%-- 表格行 --%>
            <tr>
                <%-- 序号 --%>
                <td>${st.index + 1}</td>
                <%-- 书名 --%>
                <td>${b.bookTitle}</td>
                <%-- 读者姓名 --%>
                <td>${b.readerName}</td>
                <%-- 读者证号 --%>
                <td>${b.readerNo}</td>
                <%-- 应还时间 --%>
                <td>${b.dueTimeText}</td>
                <%-- 逾期天数 --%>
                <td><span class="badge bg-danger">${b.overdueDays} 天</span></td>
                <%-- 预估罚金，天数乘 0.5 --%>
                <td>￥${b.overdueDays * 0.5}</td>
                <%-- 操作：直接归还 --%>
                <td>
                    <%-- 归还表单 --%>
                    <form action="${ctx}/borrow/return" method="post" class="d-inline"
                          onsubmit="return confirm('确认办理归还并按规则收取罚金吗？');">
                        <%-- 记录主键 --%>
                        <input type="hidden" name="id" value="${b.id}">
                        <%-- 归还按钮 --%>
                        <button type="submit" class="btn btn-sm btn-outline-primary">归还</button>
                    </form>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
</div>
<%-- 页脚 --%>
<%@ include file="../common/footer.jsp" %>
