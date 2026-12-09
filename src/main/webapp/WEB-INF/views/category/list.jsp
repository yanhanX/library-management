<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题与新增 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>图书分类</h2>
    <%-- 新增按钮 --%>
    <a class="btn btn-sm btn-primary" href="${ctx}/category/form">新增分类</a>
</div>
<%-- 查询条件：编码/名称关键词 + 状态 + 每页条数 --%>
<form class="filter-bar" action="${ctx}/category/list" method="get">
    <%-- 关键词 --%>
    <input type="text" class="form-control form-control-sm" style="width:220px" name="keyword"
           value="${keyword}" placeholder="分类编码 / 分类名称">
    <%-- 状态筛选 --%>
    <select class="form-select form-select-sm" style="width:130px" name="status">
        <%-- 全部状态 --%>
        <option value="">全部状态</option>
        <%-- 启用 --%>
        <option value="1" ${status == 1 ? 'selected' : ''}>启用</option>
        <%-- 停用 --%>
        <option value="0" ${status == 0 ? 'selected' : ''}>停用</option>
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
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/category/list">重置</a>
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
            <%-- 编码 --%>
            <th>分类编码</th>
            <%-- 名称 --%>
            <th>分类名称</th>
            <%-- 说明 --%>
            <th>说明</th>
            <%-- 图书数量 --%>
            <th>图书数量</th>
            <%-- 状态 --%>
            <th>状态</th>
            <%-- 操作 --%>
            <th style="width:140px">操作</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 空数据 --%>
        <c:if test="${empty page.rows}">
            <%-- 提示 --%>
            <tr>
                <%-- 文字 --%>
                <td colspan="8"><div class="empty"><div class="empty-ico">▦</div>暂无分类数据</div></td>
            </tr>
        </c:if>
        <%-- 遍历分类 --%>
        <c:forEach var="c" items="${page.rows}" varStatus="st">
            <%-- 表格行 --%>
            <tr>
                <%-- 序号 --%>
                <td>${page.startIndex + st.index}</td>
                <%-- 编码 --%>
                <td>${c.code}</td>
                <%-- 名称 --%>
                <td>${c.name}</td>
                <%-- 说明 --%>
                <td>${c.description}</td>
                <%-- 图书数量 --%>
                <td>${c.bookCount}</td>
                <%-- 状态 --%>
                <td>
                    <%-- 启用 --%>
                    <c:choose>
                        <%-- 启用 --%>
                        <c:when test="${c.status == 1}">
                            <%-- 状态徽章 --%>
                            <span class="badge bg-success">启用</span>
                        </c:when>
                        <%-- 停用 --%>
                        <c:otherwise>
                            <%-- 状态徽章 --%>
                            <span class="badge bg-secondary">停用</span>
                        </c:otherwise>
                    </c:choose>
                </td>
                <%-- 操作 --%>
                <td>
                    <%-- 编辑 --%>
                    <a class="op-link" href="${ctx}/category/form/${c.id}">编辑</a>
                    <%-- 删除 --%>
                    <form action="${ctx}/category/delete" method="post" class="d-inline"
                          onsubmit="return confirm('确认删除分类 ${c.name} 吗？');">
                        <%-- 主键 --%>
                        <input type="hidden" name="id" value="${c.id}">
                        <%-- 删除按钮 --%>
                        <button type="submit" class="btn btn-link btn-sm text-danger p-0">删除</button>
                    </form>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
    <%-- 分页条 --%>
    <div class="pager">
        <%-- 统计 --%>
        <div>共 ${page.total} 条，第 ${page.pageNum}/${page.totalPages} 页</div>
        <%-- 上一页/下一页 --%>
        <div>
            <%-- 上一页链接 --%>
            <c:url var="prevUrl" value="/category/list">
                <%-- 保留关键词 --%>
                <c:param name="keyword" value="${keyword}" />
                <%-- 保留状态 --%>
                <c:param name="status" value="${status}" />
                <%-- 保留页大小 --%>
                <c:param name="size" value="${page.pageSize}" />
                <%-- 页码减一 --%>
                <c:param name="page" value="${page.pageNum - 1}" />
            </c:url>
            <%-- 按钮 --%>
            <a class="btn btn-sm btn-outline-secondary ${page.hasPrev ? '' : 'disabled'}"
               href="${page.hasPrev ? prevUrl : '#'}">上一页</a>
            <%-- 下一页链接 --%>
            <c:url var="nextUrl" value="/category/list">
                <%-- 保留关键词 --%>
                <c:param name="keyword" value="${keyword}" />
                <%-- 保留状态 --%>
                <c:param name="status" value="${status}" />
                <%-- 保留页大小 --%>
                <c:param name="size" value="${page.pageSize}" />
                <%-- 页码加一 --%>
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
