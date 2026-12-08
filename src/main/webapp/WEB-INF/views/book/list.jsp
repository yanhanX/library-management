<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题与新增按钮 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>图书管理</h2>
    <%-- 新增按钮，仅管理员可见 --%>
    <c:if test="${sessionScope.loginUser.role == 0}">
        <%-- 跳转新增表单 --%>
        <a class="btn btn-sm btn-primary" href="${ctx}/book/form">新增图书</a>
    </c:if>
</div>
<%-- 查询条件区 --%>
<form class="filter-bar" action="${ctx}/book/list" method="get">
    <%-- 书名或作者关键词 --%>
    <input type="text" class="form-control form-control-sm" style="width:200px" name="keyword"
           value="${keyword}" placeholder="书名 / 作者">
    <%-- 分类下拉 --%>
    <select class="form-select form-select-sm" style="width:150px" name="categoryId">
        <%-- 全部选项 --%>
        <option value="">全部分类</option>
        <%-- 遍历分类 --%>
        <c:forEach var="c" items="${categories}">
            <%-- 选中当前条件 --%>
            <option value="${c.id}" ${categoryId == c.id ? 'selected' : ''}>${c.name}</option>
        </c:forEach>
    </select>
    <%-- 状态下拉 --%>
    <select class="form-select form-select-sm" style="width:130px" name="status">
        <%-- 全部状态 --%>
        <option value="">全部状态</option>
        <%-- 在架 --%>
        <option value="1" ${status == 1 ? 'selected' : ''}>在架</option>
        <%-- 下架 --%>
        <option value="0" ${status == 0 ? 'selected' : ''}>下架</option>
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
    <%-- 查询按钮 --%>
    <button class="btn btn-sm btn-primary" type="submit">查询</button>
    <%-- 重置按钮 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/book/list">重置</a>
</form>
<%-- 表格容器 --%>
<div class="table-card">
    <%-- 数据表格 --%>
    <table class="table table-hover align-middle mb-0">
        <%-- 表头 --%>
        <thead>
        <%-- 表格行 --%>
        <tr>
            <%-- 序号 --%>
            <th style="width:60px">序号</th>
            <%-- 图书编号 --%>
            <th>图书编号</th>
            <%-- 书名 --%>
            <th>书名</th>
            <%-- 作者 --%>
            <th>作者</th>
            <%-- 分类 --%>
            <th>分类</th>
            <%-- 定价 --%>
            <th>定价</th>
            <%-- 库存 --%>
            <th>可借/馆藏</th>
            <%-- 状态 --%>
            <th>状态</th>
            <%-- 操作 --%>
            <th style="width:150px">操作</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 无数据时显示提示 --%>
        <c:if test="${empty page.rows}">
            <%-- 跨列提示 --%>
            <tr>
                <%-- 提示文字 --%>
                <td colspan="10"><div class="empty"><div class="empty-ico">▤</div>没有符合条件的数据</div></td>
            </tr>
        </c:if>
        <%-- 遍历当前页数据，varStatus 用于计算序号 --%>
        <c:forEach var="b" items="${page.rows}" varStatus="st">
            <%-- 表格行 --%>
            <tr>
                <%-- 序号，跨页连续 --%>
                <td>${page.startIndex + st.index}</td>
                <%-- 图书编号 --%>
                <td>${b.bookNo}</td>
                <%-- 书名 --%>
                <td>${b.title}</td>
                <%-- 作者 --%>
                <td>${b.author}</td>
                <%-- 分类名称 --%>
                <td>${b.categoryName}</td>
                <%-- 定价，保留两位小数 --%>
                <td>￥${b.price}</td>
                <%-- 可借与馆藏 --%>
                <td>${b.availableCount} / ${b.totalCount}</td>
                <%-- 状态标签 --%>
                <td>
                    <%-- 在架显示绿色 --%>
                    <c:choose>
                        <%-- 在架 --%>
                        <c:when test="${b.status == 1}">
                            <%-- 状态徽章 --%>
                            <span class="badge bg-success">在架</span>
                        </c:when>
                        <%-- 下架 --%>
                        <c:otherwise>
                            <%-- 状态徽章 --%>
                            <span class="badge bg-secondary">下架</span>
                        </c:otherwise>
                    </c:choose>
                </td>
                <%-- 操作按钮 --%>
                <td>
                    <%-- 编辑，仅管理员可见 --%>
                    <c:if test="${sessionScope.loginUser.role == 0}">
                        <%-- 编辑链接 --%>
                        <a class="op-link" href="${ctx}/book/form/${b.id}">编辑</a>
                        <%-- 删除表单，POST 提交并二次确认 --%>
                        <form action="${ctx}/book/delete" method="post" class="d-inline"
                              onsubmit="return confirm('确认删除《${b.title}》吗？');">
                            <%-- 主键 --%>
                            <input type="hidden" name="id" value="${b.id}">
                            <%-- 删除按钮 --%>
                            <button type="submit" class="btn btn-link btn-sm text-danger p-0">删除</button>
                        </form>
                    </c:if>
                    <%-- 借书快捷入口 --%>
                    <a class="op-link" href="${ctx}/borrow/form">借书</a>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
    <%-- 分页条 --%>
    <div class="pager">
        <%-- 统计信息 --%>
        <div>共 ${page.total} 条，第 ${page.pageNum}/${page.totalPages} 页</div>
        <%-- 上一页与下一页 --%>
        <div>
            <%-- 上一页链接，第一页时禁用 --%>
            <c:url var="prevUrl" value="/book/list">
                <%-- 保留关键词 --%>
                <c:param name="keyword" value="${keyword}" />
                <%-- 保留分类 --%>
                <c:param name="categoryId" value="${categoryId}" />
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
            <%-- 下一页链接，最后一页时禁用 --%>
            <c:url var="nextUrl" value="/book/list">
                <%-- 保留关键词 --%>
                <c:param name="keyword" value="${keyword}" />
                <%-- 保留分类 --%>
                <c:param name="categoryId" value="${categoryId}" />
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
<%-- 引入公共页脚 --%>
<%@ include file="../common/footer.jsp" %>
