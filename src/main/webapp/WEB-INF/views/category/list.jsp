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
        <c:if test="${empty rows}">
            <%-- 提示 --%>
            <tr>
                <%-- 文字 --%>
                <td colspan="8"><div class="empty"><div class="empty-ico">▦</div>暂无分类数据</div></td>
            </tr>
        </c:if>
        <%-- 遍历分类 --%>
        <c:forEach var="c" items="${rows}" varStatus="st">
            <%-- 表格行 --%>
            <tr>
                <%-- 序号 --%>
                <td>${st.index + 1}</td>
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
</div>
<%-- 页脚 --%>
<%@ include file="../common/footer.jsp" %>
