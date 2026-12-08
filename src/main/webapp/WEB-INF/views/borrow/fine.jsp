<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>${empty scopeTitle ? '罚金管理' : scopeTitle}</h2>
    <%-- 底部说明 --%>
    <div class="text-muted" style="font-size:13px;">未缴罚金超过 10 元的读者将被暂停借阅</div>
</div>
<%-- 查询条件 --%>
<form class="filter-bar" action="${ctx}/borrow/fine" method="get">
    <%-- 保持当前数据范围：1 只看我的，0 看全部 --%>
    <input type="hidden" name="mine" value="${mine ? 1 : 0}">
    <%-- 状态筛选 --%>
    <select class="form-select form-select-sm" style="width:150px" name="status">
        <%-- 全部 --%>
        <option value="">全部状态</option>
        <%-- 未缴 --%>
        <option value="0" ${status == 0 ? 'selected' : ''}>未缴</option>
        <%-- 已缴 --%>
        <option value="1" ${status == 1 ? 'selected' : ''}>已缴</option>
    </select>
    <%-- 每页条数 --%>
    <select class="form-select form-select-sm" style="width:110px" name="size">
        <%-- 10 条 --%>
        <option value="10" ${page.pageSize == 10 ? 'selected' : ''}>10 条/页</option>
        <%-- 20 条 --%>
        <option value="20" ${page.pageSize == 20 ? 'selected' : ''}>20 条/页</option>
        <%-- 50 条 --%>
        <option value="50" ${page.pageSize == 50 ? 'selected' : ''}>50 条/页</option>
    </select>
    <%-- 查询 --%>
    <button class="btn btn-sm btn-primary" type="submit">查询</button>
    <%-- 重置 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/borrow/fine?mine=${mine ? 1 : 0}">重置</a>
</form>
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
            <%-- 读者 --%>
            <th>读者</th>
            <%-- 图书 --%>
            <th>图书</th>
            <%-- 金额 --%>
            <th>金额</th>
            <%-- 原因 --%>
            <th>原因</th>
            <%-- 状态 --%>
            <th>状态</th>
            <%-- 操作 --%>
            <th style="width:110px">操作</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 空数据 --%>
        <c:if test="${empty page.rows}">
            <%-- 提示 --%>
            <tr>
                <%-- 文字 --%>
                <td colspan="8"><div class="empty"><div class="empty-ico">¥</div>暂无罚金记录</div></td>
            </tr>
        </c:if>
        <%-- 遍历罚金 --%>
        <c:forEach var="f" items="${page.rows}" varStatus="st">
            <%-- 表格行 --%>
            <tr>
                <%-- 序号 --%>
                <td>${page.startIndex + st.index}</td>
                <%-- 读者姓名 --%>
                <td>${f.readerName}</td>
                <%-- 书名 --%>
                <td>${f.bookTitle}</td>
                <%-- 金额 --%>
                <td>￥${f.amount}</td>
                <%-- 原因 --%>
                <td>${f.reason}</td>
                <%-- 状态 --%>
                <td>
                    <%-- 已缴显示绿色 --%>
                    <c:choose>
                        <%-- 已缴 --%>
                        <c:when test="${f.status == 1}">
                            <%-- 状态徽章 --%>
                            <span class="badge bg-success">已缴</span>
                        </c:when>
                        <%-- 未缴 --%>
                        <c:otherwise>
                            <%-- 状态徽章 --%>
                            <span class="badge bg-danger">未缴</span>
                        </c:otherwise>
                    </c:choose>
                </td>
                <%-- 操作 --%>
                <td>
                    <%-- 未缴时提供登记缴纳 --%>
                    <c:if test="${f.status == 0}">
                        <%-- 缴纳表单 --%>
                        <form action="${ctx}/borrow/fine/pay" method="post" class="d-inline"
                              onsubmit="return confirm('确认登记该笔罚金已缴纳吗？');">
                            <%-- 主键 --%>
                            <input type="hidden" name="id" value="${f.id}">
                            <%-- 保持“我的/全部”范围 --%>
                            <input type="hidden" name="mine" value="${mine ? 1 : 0}">
                            <%-- 按钮 --%>
                            <button type="submit" class="btn btn-sm btn-outline-success">登记缴纳</button>
                        </form>
                    </c:if>
                    <%-- 已缴显示横线 --%>
                    <c:if test="${f.status == 1}">
                        <%-- 占位横线 --%>
                        <span class="text-muted">—</span>
                    </c:if>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
    <%-- 分页条 --%>
    <div class="pager">
        <%-- 统计 --%>
        <div>共 ${page.total} 条，第 ${page.pageNum}/${page.totalPages} 页</div>
        <%-- 翻页 --%>
        <div>
            <%-- 上一页地址 --%>
            <c:url var="prevUrl" value="/borrow/fine">
                <%-- 状态 --%>
                <c:param name="mine" value="${mine ? 1 : 0}" />
                <c:param name="status" value="${status}" />
                <%-- 页大小 --%>
                <c:param name="size" value="${page.pageSize}" />
                <%-- 页码 --%>
                <c:param name="page" value="${page.pageNum - 1}" />
            </c:url>
            <%-- 按钮 --%>
            <a class="btn btn-sm btn-outline-secondary ${page.hasPrev ? '' : 'disabled'}"
               href="${page.hasPrev ? prevUrl : '#'}">上一页</a>
            <%-- 下一页地址 --%>
            <c:url var="nextUrl" value="/borrow/fine">
                <%-- 状态 --%>
                <c:param name="mine" value="${mine ? 1 : 0}" />
                <c:param name="status" value="${status}" />
                <%-- 页大小 --%>
                <c:param name="size" value="${page.pageSize}" />
                <%-- 页码 --%>
                <c:param name="page" value="${page.pageNum + 1}" />
            </c:url>
            <%-- 按钮 --%>
            <a class="btn btn-sm btn-outline-secondary ${page.hasNext ? '' : 'disabled'}"
               href="${page.hasNext ? nextUrl : '#'}">下一页</a>
        </div>
    </div>
</div>
<%-- 页脚 --%>
<%@ include file="../common/footer.jsp" %>
