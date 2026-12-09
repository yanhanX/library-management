<%-- 页面指令：UTF-8 编码与大缓冲 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>修改借阅记录</h2>
    <%-- 返回列表 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/borrow/list">返回借阅列表</a>
</div>
<%-- 表单卡片 --%>
<div class="form-card">
    <%-- 只读摘要 --%>
    <div class="alert alert-info py-2 mb-3" style="font-size:13px;">
        <%-- 读者与图书 --%>
        <div>读者：<strong>${borrow.readerName}</strong>　图书：<strong>《${borrow.bookTitle}》</strong></div>
        <%-- 借出时间与状态 --%>
        <div class="mt-1">借出时间：${borrow.borrowTime}　当前状态：
            <c:choose>
                <%-- 已归还 --%>
                <c:when test="${borrow.status == 1}">已归还</c:when>
                <%-- 逾期 --%>
                <c:when test="${borrow.status == 2}">逾期未还</c:when>
                <%-- 借出中 --%>
                <c:otherwise>借出中</c:otherwise>
            </c:choose>
        </div>
    </div>
    <%-- 修改表单 --%>
    <form action="${ctx}/borrow/update" method="post">
        <%-- 记录主键 --%>
        <input type="hidden" name="id" value="${borrow.id}">
        <%-- 应还日期 --%>
        <div class="mb-3">
            <%-- 标签 --%>
            <label class="form-label">应还日期<span class="required">*</span></label>
            <%-- datetime-local 控件，值由控制器格式化 --%>
            <input type="datetime-local" class="form-control" name="dueTime" value="${dueTimeText}" required>
            <%-- 说明 --%>
            <div class="form-text">只能调整应还日期，借出时间与库存变动不允许在此修改</div>
        </div>
        <%-- 操作按钮 --%>
        <div class="mt-3">
            <%-- 保存 --%>
            <button type="submit" class="btn btn-primary">保存</button>
            <%-- 取消 --%>
            <a class="btn btn-outline-secondary" href="${ctx}/borrow/list">取消</a>
        </div>
    </form>
</div>
<%-- 公共页脚 --%>
<%@ include file="../common/footer.jsp" %>
