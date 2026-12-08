<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题与新增按钮 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>读者管理</h2>
    <%-- 新增按钮 --%>
    <a class="btn btn-sm btn-primary" href="${ctx}/reader/form">新增读者</a>
</div>
<%-- 查询条件区 --%>
<form class="filter-bar" action="${ctx}/reader/list" method="get">
    <%-- 姓名或证号 --%>
    <input type="text" class="form-control form-control-sm" style="width:220px" name="keyword"
           value="${keyword}" placeholder="姓名 / 读者证号">
    <%-- 状态 --%>
    <select class="form-select form-select-sm" style="width:130px" name="status">
        <%-- 全部 --%>
        <option value="">全部状态</option>
        <%-- 正常 --%>
        <option value="1" ${status == 1 ? 'selected' : ''}>正常</option>
        <%-- 挂失 --%>
        <option value="0" ${status == 0 ? 'selected' : ''}>挂失</option>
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
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/reader/list">重置</a>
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
            <%-- 证号 --%>
            <th>读者证号</th>
            <%-- 姓名 --%>
            <th>姓名</th>
            <%-- 性别 --%>
            <th>性别</th>
            <%-- 手机号 --%>
            <th>手机号</th>
            <%-- 类型 --%>
            <th>类型</th>
            <%-- 可借/已借 --%>
            <th>额度/在借</th>
            <%-- 状态 --%>
            <th>状态</th>
            <%-- 操作 --%>
            <th style="width:140px">操作</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 空数据提示 --%>
        <c:if test="${empty page.rows}">
            <%-- 提示行 --%>
            <tr>
                <%-- 文字 --%>
                <td colspan="10"><div class="empty"><div class="empty-ico">◍</div>没有符合条件的读者</div></td>
            </tr>
        </c:if>
        <%-- 遍历 --%>
        <c:forEach var="r" items="${page.rows}" varStatus="st">
            <%-- 表格行 --%>
            <tr>
                <%-- 序号 --%>
                <td>${page.startIndex + st.index}</td>
                <%-- 证号 --%>
                <td>${r.readerNo}</td>
                <%-- 姓名 --%>
                <td>${r.name}</td>
                <%-- 性别 --%>
                <td>${r.gender == 2 ? '女' : '男'}</td>
                <%-- 手机号 --%>
                <td>${r.phone}</td>
                <%-- 类型 --%>
                <td>${r.readerType == 2 ? '教师' : '学生'}</td>
                <%-- 额度与在借 --%>
                <td>${r.maxBorrow} / ${r.borrowingCount}</td>
                <%-- 状态 --%>
                <td>
                    <%-- 正常 --%>
                    <c:choose>
                        <%-- 正常 --%>
                        <c:when test="${r.status == 1}">
                            <%-- 状态徽章 --%>
                            <span class="badge bg-success">正常</span>
                        </c:when>
                        <%-- 挂失 --%>
                        <c:otherwise>
                            <%-- 状态徽章 --%>
                            <span class="badge bg-secondary">挂失</span>
                        </c:otherwise>
                    </c:choose>
                </td>
                <%-- 操作 --%>
                <td>
                    <%-- 编辑 --%>
                    <a class="op-link" href="${ctx}/reader/form/${r.id}">编辑</a>
                    <%-- 删除仅管理员 --%>
                    <c:if test="${sessionScope.loginUser.role == 0}">
                        <%-- 删除表单 --%>
                        <form action="${ctx}/reader/delete" method="post" class="d-inline"
                              onsubmit="return confirm('确认删除读者 ${r.name} 吗？');">
                            <%-- 主键 --%>
                            <input type="hidden" name="id" value="${r.id}">
                            <%-- 删除按钮 --%>
                            <button type="submit" class="btn btn-link btn-sm text-danger p-0">删除</button>
                        </form>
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
            <c:url var="prevUrl" value="/reader/list">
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
            <c:url var="nextUrl" value="/reader/list">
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
