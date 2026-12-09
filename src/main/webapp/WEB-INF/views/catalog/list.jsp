<%-- 页面指令：UTF-8 编码与大缓冲 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头，包含侧栏与顶栏 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题与说明 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>所有图书</h2>
    <%-- 说明文字 --%>
    <span class="text-muted" style="font-size:12.5px;">馆藏全量清单，标注每本书当前是否可借</span>
</div>
<%-- 查询条件：关键词、分类、借出状态 --%>
<form class="filter-bar" action="${ctx}/catalog/list" method="get">
    <%-- 关键词：书名、作者或编号 --%>
    <input type="text" class="form-control form-control-sm" style="width:240px" name="keyword"
           value="${keyword}" placeholder="书名 / 作者 / 图书编号">
    <%-- 分类下拉 --%>
    <select class="form-select form-select-sm" style="width:150px" name="categoryId">
        <%-- 全部分类 --%>
        <option value="">全部分类</option>
        <%-- 遍历分类 --%>
        <c:forEach var="c" items="${categories}">
            <%-- 选项，回填已选分类 --%>
            <option value="${c.id}" ${categoryId == c.id ? 'selected' : ''}>${c.name}</option>
        </c:forEach>
    </select>
    <%-- 借出状态筛选 --%>
    <select class="form-select form-select-sm" style="width:150px" name="borrowState">
        <%-- 全部状态 --%>
        <option value="">全部状态</option>
        <%-- 可借 --%>
        <option value="1" ${borrowState == 1 ? 'selected' : ''}>可借</option>
        <%-- 已全部借出 --%>
        <option value="2" ${borrowState == 2 ? 'selected' : ''}>已借出</option>
        <%-- 已下架 --%>
        <option value="3" ${borrowState == 3 ? 'selected' : ''}>已下架</option>
    </select>
    <%-- 每页条数 --%>
    <select class="form-select form-select-sm" style="width:110px" name="size">
        <%-- 12 条 --%>
        <option value="12" ${page.pageSize == 12 ? 'selected' : ''}>12 条/页</option>
        <%-- 24 条 --%>
        <option value="24" ${page.pageSize == 24 ? 'selected' : ''}>24 条/页</option>
        <%-- 48 条 --%>
        <option value="48" ${page.pageSize == 48 ? 'selected' : ''}>48 条/页</option>
    </select>
    <%-- 查询按钮 --%>
    <button class="btn btn-sm btn-primary" type="submit">查询</button>
    <%-- 重置按钮 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/catalog/list">重置</a>
</form>
<%-- 结果统计 --%>
<div class="text-muted mb-2" style="font-size:12.5px;">
    <%-- 总数与分页信息 --%>
    共 ${page.total} 本图书，第 ${page.pageNum} / ${page.totalPages} 页
</div>
<%-- 馆藏表格 --%>
<div class="table-card">
    <%-- 表格 --%>
    <table class="table align-middle">
        <%-- 表头 --%>
        <thead>
        <tr>
            <%-- 编号 --%>
            <th style="width:110px">编号</th>
            <%-- 书名与作者 --%>
            <th>书名 / 作者</th>
            <%-- 分类 --%>
            <th style="width:100px">分类</th>
            <%-- 馆藏与可借 --%>
            <th style="width:150px">馆藏 / 可借</th>
            <%-- 借出状态 --%>
            <th style="width:130px">借出状态</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 无数据提示 --%>
        <c:if test="${empty page.rows}">
            <tr>
                <%-- 占满整行的空态 --%>
                <td colspan="5" class="text-center text-muted py-4">没有符合条件的图书</td>
            </tr>
        </c:if>
        <%-- 遍历图书 --%>
        <c:forEach var="b" items="${page.rows}">
            <tr>
                <%-- 图书编号 --%>
                <td><span class="chip">${b.bookNo}</span></td>
                <%-- 书名与作者 --%>
                <td>
                    <%-- 书名 --%>
                    <div style="font-weight:600;">《${b.title}》</div>
                    <%-- 作者 --%>
                    <div class="text-muted" style="font-size:12px;">${b.author}</div>
                </td>
                <%-- 分类名称 --%>
                <td>${b.categoryName}</td>
                <%-- 馆藏与可借册数 --%>
                <td>
                    <%-- 总册数与可借册数 --%>
                    <span>${b.totalCount} 册 / 可借 ${b.availableCount}</span>
                </td>
                <%-- 借出状态标签 --%>
                <td>
                    <%-- 已下架优先展示 --%>
                    <c:choose>
                        <%-- 下架图书 --%>
                        <c:when test="${b.status == 0}">
                            <%-- 灰色标签 --%>
                            <span class="chip" style="background:rgba(120,130,150,.18);color:#5b6478;">已下架</span>
                        </c:when>
                        <%-- 可借为 0 说明全部借出 --%>
                        <c:when test="${b.availableCount == 0}">
                            <%-- 红色标签 --%>
                            <span class="chip" style="background:rgba(220,53,69,.16);color:#b02a37;">已借出</span>
                        </c:when>
                        <%-- 其余为可借 --%>
                        <c:otherwise>
                            <%-- 绿色标签 --%>
                            <span class="chip" style="background:rgba(25,135,84,.16);color:#146c43;">可借</span>
                        </c:otherwise>
                    </c:choose>
                    <%-- 已借出册数说明 --%>
                    <div class="text-muted" style="font-size:11.5px;margin-top:2px;">
                        <%-- 在借 = 总册数 - 可借册数 --%>
                        在借 ${b.totalCount - b.availableCount} 册
                    </div>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
</div>
<%-- 分页导航 --%>
<c:if test="${page.totalPages > 1}">
    <nav class="mt-3">
        <%-- 分页条 --%>
        <ul class="pagination pagination-sm">
            <%-- 上一页 --%>
            <li class="page-item ${page.pageNum <= 1 ? 'disabled' : ''}">
                <%-- 链接保留查询条件 --%>
                <a class="page-link" href="${ctx}/catalog/list?page=${page.pageNum - 1}&size=${page.pageSize}&keyword=${keyword}&categoryId=${categoryId}&borrowState=${borrowState}">上一页</a>
            </li>
            <%-- 当前页说明 --%>
            <li class="page-item disabled">
                <%-- 页码文字 --%>
                <span class="page-link">${page.pageNum} / ${page.totalPages}</span>
            </li>
            <%-- 下一页 --%>
            <li class="page-item ${page.pageNum >= page.totalPages ? 'disabled' : ''}">
                <%-- 链接保留查询条件 --%>
                <a class="page-link" href="${ctx}/catalog/list?page=${page.pageNum + 1}&size=${page.pageSize}&keyword=${keyword}&categoryId=${categoryId}&borrowState=${borrowState}">下一页</a>
            </li>
        </ul>
    </nav>
</c:if>
<%-- 引入公共页脚 --%>
<%@ include file="../common/footer.jsp" %>
