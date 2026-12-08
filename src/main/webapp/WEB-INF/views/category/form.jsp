<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 新增或修改 --%>
    <h2>${empty category.id ? '新增分类' : '修改分类'}</h2>
    <%-- 返回 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/category/list">返回列表</a>
</div>
<%-- 表单卡片 --%>
<div class="form-card">
    <%-- 提交地址 --%>
    <form action="${ctx}/category/save" method="post">
        <%-- 隐藏主键 --%>
        <input type="hidden" name="id" value="${category.id}">
        <%-- 第一行：编码与名称 --%>
        <div class="row g-3">
            <%-- 编码 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">分类编码<span class="required">*</span></label>
                <%-- 输入框 --%>
                <input type="text" class="form-control" name="code" value="${category.code}"
                       placeholder="例如 C006" required maxlength="20">
            </div>
            <%-- 名称 --%>
            <div class="col-md-8">
                <%-- 标签 --%>
                <label class="form-label">分类名称<span class="required">*</span></label>
                <%-- 输入框 --%>
                <input type="text" class="form-control" name="name" value="${category.name}"
                       placeholder="请输入分类名称" required maxlength="50">
            </div>
        </div>
        <%-- 第二行：说明 --%>
        <div class="row g-3 mt-1">
            <%-- 说明 --%>
            <div class="col-12">
                <%-- 标签 --%>
                <label class="form-label">说明</label>
                <%-- 多行文本 --%>
                <textarea class="form-control" name="description" rows="3" maxlength="200">${category.description}</textarea>
            </div>
        </div>
        <%-- 第三行：状态 --%>
        <div class="row g-3 mt-1">
            <%-- 状态 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">状态</label>
                <%-- 下拉框 --%>
                <select class="form-select" name="status">
                    <%-- 启用 --%>
                    <option value="1" ${category.status == 1 ? 'selected' : ''}>启用</option>
                    <%-- 停用 --%>
                    <option value="0" ${category.status == 0 ? 'selected' : ''}>停用</option>
                </select>
            </div>
        </div>
        <%-- 操作按钮 --%>
        <div class="mt-4">
            <%-- 保存 --%>
            <button type="submit" class="btn btn-primary">保存</button>
            <%-- 取消 --%>
            <a class="btn btn-outline-secondary" href="${ctx}/category/list">取消</a>
        </div>
    </form>
</div>
<%-- 页脚 --%>
<%@ include file="../common/footer.jsp" %>
