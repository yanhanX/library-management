<%-- 页面指令：UTF-8 编码与大缓冲 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头，包含侧栏与顶栏 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题与说明，版式与图书管理一致，不提供增删改 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>所有图书</h2>
    <%-- 说明文字 --%>
    <span class="text-muted" style="font-size:12.5px;">馆藏全量清单，可排序查看，标注每本书是否借出</span>
</div>
<%-- 查询条件区：关键词、分类、借出状态、排序字段、排序方向、每页条数 --%>
<form class="filter-bar" action="${ctx}/catalog/list" method="get">
    <%-- 书名、作者或编号关键词 --%>
    <input type="text" class="form-control form-control-sm" style="width:200px" name="keyword"
           value="${keyword}" placeholder="书名 / 作者 / 编号">
    <%-- 分类下拉 --%>
    <select class="form-select form-select-sm" style="width:140px" name="categoryId">
        <%-- 全部选项 --%>
        <option value="">全部分类</option>
        <%-- 遍历分类 --%>
        <c:forEach var="c" items="${categories}">
            <%-- 选中当前条件 --%>
            <option value="${c.id}" ${categoryId == c.id ? 'selected' : ''}>${c.name}</option>
        </c:forEach>
    </select>
    <%-- 借出状态下拉 --%>
    <select class="form-select form-select-sm" style="width:130px" name="borrowState">
        <%-- 全部状态 --%>
        <option value="">全部状态</option>
        <%-- 可借 --%>
        <option value="1" ${borrowState == 1 ? 'selected' : ''}>可借</option>
        <%-- 已借出 --%>
        <option value="2" ${borrowState == 2 ? 'selected' : ''}>已借出</option>
        <%-- 已下架 --%>
        <option value="3" ${borrowState == 3 ? 'selected' : ''}>已下架</option>
    </select>
    <%-- 排序下拉：字段与方向组合，选项自带可读说明 --%>
    <select class="form-select form-select-sm" style="width:190px" name="sort">
        <%-- 编号升序 --%>
        <option value="bookNo:asc" ${sort == 'bookNo:asc' ? 'selected' : ''}>编号 小→大</option>
        <%-- 编号降序 --%>
        <option value="bookNo:desc" ${sort == 'bookNo:desc' ? 'selected' : ''}>编号 大→小</option>
        <%-- 书名 A-Z --%>
        <option value="title:asc" ${sort == 'title:asc' ? 'selected' : ''}>书名 A→Z</option>
        <%-- 书名 Z-A --%>
        <option value="title:desc" ${sort == 'title:desc' ? 'selected' : ''}>书名 Z→A</option>
        <%-- 作者 A-Z --%>
        <option value="author:asc" ${sort == 'author:asc' ? 'selected' : ''}>作者 A→Z</option>
        <%-- 作者 Z-A --%>
        <option value="author:desc" ${sort == 'author:desc' ? 'selected' : ''}>作者 Z→A</option>
        <%-- 出版社 A-Z --%>
        <option value="publisher:asc" ${sort == 'publisher:asc' ? 'selected' : ''}>出版社 A→Z</option>
        <%-- 出版社 Z-A --%>
        <option value="publisher:desc" ${sort == 'publisher:desc' ? 'selected' : ''}>出版社 Z→A</option>
        <%-- 分类 A-Z --%>
        <option value="category:asc" ${sort == 'category:asc' ? 'selected' : ''}>分类 A→Z</option>
        <%-- 分类 Z-A --%>
        <option value="category:desc" ${sort == 'category:desc' ? 'selected' : ''}>分类 Z→A</option>
        <%-- 定价从低到高 --%>
        <option value="price:asc" ${sort == 'price:asc' ? 'selected' : ''}>定价 低→高</option>
        <%-- 定价从高到低 --%>
        <option value="price:desc" ${sort == 'price:desc' ? 'selected' : ''}>定价 高→低</option>
        <%-- 可借册数从少到多，能先看到借完的书 --%>
        <option value="available:asc" ${sort == 'available:asc' ? 'selected' : ''}>可借 少→多</option>
        <%-- 可借册数从多到少 --%>
        <option value="available:desc" ${sort == 'available:desc' ? 'selected' : ''}>可借 多→少</option>
        <%-- 馆藏册数从少到多 --%>
        <option value="total:asc" ${sort == 'total:asc' ? 'selected' : ''}>馆藏 少→多</option>
        <%-- 馆藏册数从多到少 --%>
        <option value="total:desc" ${sort == 'total:desc' ? 'selected' : ''}>馆藏 多→少</option>
        <%-- 入库时间从早到晚 --%>
        <option value="createTime:asc" ${sort == 'createTime:asc' ? 'selected' : ''}>入库 早→晚</option>
        <%-- 入库时间从晚到早 --%>
        <option value="createTime:desc" ${sort == 'createTime:desc' ? 'selected' : ''}>入库 晚→早</option>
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
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/catalog/list">重置</a>
</form>
<%-- 表格容器，版式与图书管理保持一致 --%>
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
            <%-- 在架状态 --%>
            <th>状态</th>
            <%-- 借出状态，新增列，替代原来的操作列 --%>
            <th style="width:130px">借出状态</th>
        </tr>
        </thead>
        <%-- 表体 --%>
        <tbody>
        <%-- 无数据时显示提示 --%>
        <c:if test="${empty page.rows}">
            <%-- 跨列提示 --%>
            <tr>
                <%-- 提示文字，列数为 10 --%>
                <td colspan="10"><div class="empty"><div class="empty-ico">▥</div>没有符合条件的数据</div></td>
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
                <%-- 在架状态标签 --%>
                <td>
                    <%-- 在架显示绿色，下架显示灰色 --%>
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
                <%-- 借出状态：下架优先，其次可借为 0 视为已借出 --%>
                <td>
                    <%-- 三种情况分支 --%>
                    <c:choose>
                        <%-- 下架图书 --%>
                        <c:when test="${b.status == 0}">
                            <%-- 灰色徽章 --%>
                            <span class="badge bg-secondary">已下架</span>
                        </c:when>
                        <%-- 可借为 0 说明全部借出 --%>
                        <c:when test="${b.availableCount == 0}">
                            <%-- 红色徽章 --%>
                            <span class="badge bg-danger">已借出</span>
                        </c:when>
                        <%-- 其余为可借 --%>
                        <c:otherwise>
                            <%-- 绿色徽章 --%>
                            <span class="badge bg-success">可借</span>
                        </c:otherwise>
                    </c:choose>
                    <%-- 在借册数说明 --%>
                    <div class="text-muted" style="font-size:11.5px;margin-top:2px;">
                        <%-- 在借 = 馆藏 - 可借 --%>
                        在借 ${b.totalCount - b.availableCount} 册
                    </div>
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
            <%-- 上一页链接，保留全部查询与排序条件 --%>
            <c:url var="prevUrl" value="/catalog/list">
                <%-- 保留关键词 --%>
                <c:param name="keyword" value="${keyword}" />
                <%-- 保留分类 --%>
                <c:param name="categoryId" value="${categoryId}" />
                <%-- 保留借出状态 --%>
                <c:param name="borrowState" value="${borrowState}" />
                <%-- 保留排序组合 --%>
                <c:param name="sort" value="${sort}" />
                <%-- 保留页大小 --%>
                <c:param name="size" value="${page.pageSize}" />
                <%-- 页码减一 --%>
                <c:param name="page" value="${page.pageNum - 1}" />
            </c:url>
            <%-- 按钮 --%>
            <a class="btn btn-sm btn-outline-secondary ${page.hasPrev ? '' : 'disabled'}"
               href="${page.hasPrev ? prevUrl : '#'}">上一页</a>
            <%-- 下一页链接，保留全部查询与排序条件 --%>
            <c:url var="nextUrl" value="/catalog/list">
                <%-- 保留关键词 --%>
                <c:param name="keyword" value="${keyword}" />
                <%-- 保留分类 --%>
                <c:param name="categoryId" value="${categoryId}" />
                <%-- 保留借出状态 --%>
                <c:param name="borrowState" value="${borrowState}" />
                <%-- 保留排序组合 --%>
                <c:param name="sort" value="${sort}" />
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
