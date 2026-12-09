<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题与借书按钮 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>${empty scopeTitle ? '借阅管理' : scopeTitle}</h2>
    <%-- 借书入口 --%>
    <%-- 办理借书只对管理员开放 --%>
    <c:if test="${sessionScope.loginUser.role == 0}">
        <a class="btn btn-sm btn-primary" href="${ctx}/borrow/form">办理借书</a>
    </c:if>
</div>
<%-- 查询条件 --%>
<form class="filter-bar" action="${ctx}/borrow/list" method="get">
    <%-- 关键词：书名/读者姓名/证号 --%>
    <input type="text" class="form-control form-control-sm" style="width:240px" name="keyword"
           value="${keyword}" placeholder="书名 / 读者姓名 / 证号">
    <%-- 状态筛选 --%>
    <select class="form-select form-select-sm" style="width:150px" name="status">
        <%-- 全部 --%>
        <option value="">全部状态</option>
        <%-- 借出中 --%>
        <option value="0" ${status == 0 ? 'selected' : ''}>借出中</option>
        <%-- 已归还 --%>
        <option value="1" ${status == 1 ? 'selected' : ''}>已归还</option>
        <%-- 逾期 --%>
        <option value="2" ${status == 2 ? 'selected' : ''}>逾期未还</option>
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
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/borrow/list">重置</a>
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
            <%-- 图书 --%>
            <th>图书</th>
            <%-- 读者 --%>
            <th>读者</th>
            <%-- 借出时间 --%>
            <th>借出时间</th>
            <%-- 应还时间 --%>
            <th>应还时间</th>
            <%-- 归还时间 --%>
            <th>归还时间</th>
            <%-- 状态 --%>
            <th>状态</th>
            <%-- 罚金 --%>
            <th>罚金</th>
            <%-- 操作 --%>
            <th style="width:90px">操作</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 空数据 --%>
        <c:if test="${empty page.rows}">
            <%-- 提示 --%>
            <tr>
                <%-- 文字 --%>
                <td colspan="11"><div class="empty"><div class="empty-ico">⇄</div>没有符合条件的借阅记录</div></td>
            </tr>
        </c:if>
        <%-- 遍历记录 --%>
        <c:forEach var="b" items="${page.rows}" varStatus="st">
            <%-- 表格行 --%>
            <tr>
                <%-- 序号 --%>
                <td>${page.startIndex + st.index}</td>
                <%-- 书名与编号 --%>
                <td>${b.bookTitle}<span class="td-sub">${b.bookNo}</span></td>
                <%-- 读者姓名与证号 --%>
                <td>${b.readerName}<span class="td-sub">${b.readerNo}</span></td>
                <%-- 借出时间，实体已格式化为字符串 --%>
                <td>${b.borrowTimeText}</td>
                <%-- 应还时间 --%>
                <td>${b.dueTimeText}</td>
                <%-- 归还时间，可能为空 --%>
                <td>${b.returnTimeText}</td>
                <%-- 状态标签 --%>
                <td>
                    <%-- 按状态码显示不同颜色 --%>
                    <c:choose>
                        <%-- 借出中 --%>
                        <c:when test="${b.status == 0}">
                            <%-- 状态徽章 --%>
                            <span class="badge bg-primary">借出中</span>
                        </c:when>
                        <%-- 已归还 --%>
                        <c:when test="${b.status == 1}">
                            <%-- 状态徽章 --%>
                            <span class="badge bg-success">已归还</span>
                        </c:when>
                        <%-- 逾期 --%>
                        <c:otherwise>
                            <%-- 状态徽章 --%>
                            <span class="badge bg-danger">逾期 ${b.overdueDays} 天</span>
                        </c:otherwise>
                    </c:choose>
                </td>
                <%-- 罚金金额 --%>
                <td>${b.fineAmount}</td>
                <%-- 操作：管理员可归还、编辑应还日期、删除记录 --%>
                <td>
                    <%-- 管理员专属操作 --%>
                    <c:if test="${sessionScope.loginUser.role == 0}">
                        <%-- 未归还时可办理归还 --%>
                        <c:if test="${b.status != 1}">
                            <%-- 归还表单 --%>
                            <form action="${ctx}/borrow/return" method="post" class="d-inline"
                                  onsubmit="return confirm('确认办理归还吗？');">
                                <%-- 记录主键 --%>
                                <input type="hidden" name="id" value="${b.id}">
                                <%-- 归还按钮 --%>
                                <button type="submit" class="btn btn-sm btn-outline-primary">归还</button>
                            </form>
                        </c:if>
                        <%-- 编辑应还日期 --%>
                        <a class="op-link" href="${ctx}/borrow/edit?id=${b.id}">编辑</a>
                        <%-- 删除记录 --%>
                        <form action="${ctx}/borrow/delete" method="post" class="d-inline"
                              onsubmit="return confirm('确认删除这条借阅记录吗？未归还会自动回滚库存，罚金记录一并删除。');">
                            <%-- 记录主键 --%>
                            <input type="hidden" name="id" value="${b.id}">
                            <%-- 删除按钮 --%>
                            <button type="submit" class="btn btn-link btn-sm text-danger p-0">删除</button>
                        </form>
                    </c:if>
                    <%-- 读者只能查看，无操作 --%>
                    <c:if test="${sessionScope.loginUser.role != 0}">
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
            <c:url var="prevUrl" value="/borrow/list">
                <%-- 关键词 --%>
                <c:param name="keyword" value="${keyword}" />
                <%-- 状态 --%>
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
            <c:url var="nextUrl" value="/borrow/list">
                <%-- 关键词 --%>
                <c:param name="keyword" value="${keyword}" />
                <%-- 状态 --%>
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
