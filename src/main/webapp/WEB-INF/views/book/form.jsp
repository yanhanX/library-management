<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 根据 id 判断新增或修改 --%>
    <h2>${empty book.id ? '新增图书' : '修改图书'}</h2>
    <%-- 返回列表 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/book/list">返回列表</a>
</div>
<%-- 表单卡片 --%>
<div class="form-card">
    <%-- 提交到保存接口，使用 POST --%>
    <form action="${ctx}/book/save" method="post">
        <%-- 隐藏主键，修改时回传 --%>
        <input type="hidden" name="id" value="${book.id}">
        <%-- 第一行：编号与书名 --%>
        <div class="row g-3">
            <%-- 图书编号 --%>
            <div class="col-md-5">
                <%-- 标签，带必填标识 --%>
                <label class="form-label">图书编号<span class="required">*</span></label>
                <%-- 输入框，校验失败时回显并标红 --%>
                <input type="text" class="form-control" name="bookNo" value="${book.bookNo}"
                       placeholder="例如 B0013" required>
                <%-- 说明文字 --%>
                <div class="form-text">格式：B 加至少 4 位数字</div>
            </div>
            <%-- 书名 --%>
            <div class="col-md-7">
                <%-- 标签 --%>
                <label class="form-label">书名<span class="required">*</span></label>
                <%-- 输入框 --%>
                <input type="text" class="form-control" name="title" value="${book.title}"
                       placeholder="请输入书名" required maxlength="100">
            </div>
        </div>
        <%-- 第二行：作者与出版社 --%>
        <div class="row g-3 mt-1">
            <%-- 作者 --%>
            <div class="col-md-6">
                <%-- 标签 --%>
                <label class="form-label">作者<span class="required">*</span></label>
                <%-- 输入框 --%>
                <input type="text" class="form-control" name="author" value="${book.author}"
                       placeholder="请输入作者" required maxlength="50">
            </div>
            <%-- 出版社 --%>
            <div class="col-md-6">
                <%-- 标签 --%>
                <label class="form-label">出版社</label>
                <%-- 输入框 --%>
                <input type="text" class="form-control" name="publisher" value="${book.publisher}"
                       placeholder="请输入出版社" maxlength="100">
            </div>
        </div>
        <%-- 第三行：分类、定价、馆藏 --%>
        <div class="row g-3 mt-1">
            <%-- 分类下拉 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">分类<span class="required">*</span></label>
                <%-- 下拉框 --%>
                <select class="form-select" name="categoryId" required>
                    <%-- 未选择提示 --%>
                    <option value="">请选择分类</option>
                    <%-- 遍历分类 --%>
                    <c:forEach var="c" items="${categories}">
                        <%-- 选中当前值 --%>
                        <option value="${c.id}" ${book.categoryId == c.id ? 'selected' : ''}>${c.name}</option>
                    </c:forEach>
                </select>
            </div>
            <%-- 定价 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">定价（元）<span class="required">*</span></label>
                <%-- 数字输入，步长 0.01 --%>
                <input type="number" class="form-control" name="price" value="${book.price}"
                       step="0.01" min="0" required>
            </div>
            <%-- 馆藏册数 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">馆藏总册数<span class="required">*</span></label>
                <%-- 数字输入 --%>
                <input type="number" class="form-control" name="totalCount" value="${book.totalCount}"
                       min="1" required>
                <%-- 说明：修改时已借册数不能超过馆藏 --%>
                <div class="form-text">修改时不能小于已借出册数</div>
            </div>
        </div>
        <%-- 第四行：状态 --%>
        <div class="row g-3 mt-1">
            <%-- 状态 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">状态</label>
                <%-- 下拉框 --%>
                <select class="form-select" name="status">
                    <%-- 在架 --%>
                    <option value="1" ${book.status == 1 ? 'selected' : ''}>在架</option>
                    <%-- 下架 --%>
                    <option value="0" ${book.status == 0 ? 'selected' : ''}>下架</option>
                </select>
            </div>
        </div>
        <%-- 操作按钮 --%>
        <div class="mt-4">
            <%-- 保存 --%>
            <button type="submit" class="btn btn-primary">保存</button>
            <%-- 取消 --%>
            <a class="btn btn-outline-secondary" href="${ctx}/book/list">取消</a>
        </div>
    </form>
</div>
<%-- 引入公共页脚 --%>
<%@ include file="../common/footer.jsp" %>
