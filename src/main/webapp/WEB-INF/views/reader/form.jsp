<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 新增或修改 --%>
    <h2>${empty reader.id ? '新增读者' : '修改读者'}</h2>
    <%-- 返回 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/reader/list">返回列表</a>
</div>
<%-- 表单卡片 --%>
<div class="form-card">
    <%-- 提交地址 --%>
    <form action="${ctx}/reader/save" method="post">
        <%-- 隐藏主键 --%>
        <input type="hidden" name="id" value="${reader.id}">
        <%-- 第一行：证号与姓名 --%>
        <div class="row g-3">
            <%-- 证号 --%>
            <div class="col-md-5">
                <%-- 标签 --%>
                <label class="form-label">读者证号<span class="required">*</span></label>
                <%-- 输入框 --%>
                <input type="text" class="form-control" name="readerNo" value="${reader.readerNo}"
                       placeholder="例如 R0007" required>
                <%-- 格式说明 --%>
                <div class="form-text">格式：R 加至少 4 位数字</div>
            </div>
            <%-- 姓名 --%>
            <div class="col-md-7">
                <%-- 标签 --%>
                <label class="form-label">姓名<span class="required">*</span></label>
                <%-- 输入框 --%>
                <input type="text" class="form-control" name="name" value="${reader.name}"
                       placeholder="请输入姓名" required maxlength="32">
            </div>
        </div>
        <%-- 第二行：性别与手机号 --%>
        <div class="row g-3 mt-1">
            <%-- 性别 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">性别</label>
                <%-- 下拉框 --%>
                <select class="form-select" name="gender">
                    <%-- 男 --%>
                    <option value="1" ${reader.gender == 1 ? 'selected' : ''}>男</option>
                    <%-- 女 --%>
                    <option value="2" ${reader.gender == 2 ? 'selected' : ''}>女</option>
                </select>
            </div>
            <%-- 手机号 --%>
            <div class="col-md-8">
                <%-- 标签 --%>
                <label class="form-label">手机号<span class="required">*</span></label>
                <%-- 输入框 --%>
                <input type="text" class="form-control" name="phone" value="${reader.phone}"
                       placeholder="11 位手机号" required maxlength="20">
            </div>
        </div>
        <%-- 第三行：邮箱与类型 --%>
        <div class="row g-3 mt-1">
            <%-- 邮箱 --%>
            <div class="col-md-7">
                <%-- 标签 --%>
                <label class="form-label">邮箱</label>
                <%-- 输入框 --%>
                <input type="email" class="form-control" name="email" value="${reader.email}"
                       placeholder="选填" maxlength="80">
            </div>
            <%-- 读者类型 --%>
            <div class="col-md-5">
                <%-- 标签 --%>
                <label class="form-label">读者类型</label>
                <%-- 下拉框 --%>
                <select class="form-select" name="readerType">
                    <%-- 学生 --%>
                    <option value="1" ${reader.readerType == 1 ? 'selected' : ''}>学生（默认 3 本）</option>
                    <%-- 教师 --%>
                    <option value="2" ${reader.readerType == 2 ? 'selected' : ''}>教师（默认 10 本）</option>
                </select>
            </div>
        </div>
        <%-- 第四行：额度与状态 --%>
        <div class="row g-3 mt-1">
            <%-- 最大可借 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">最大可借册数</label>
                <%-- 数字输入 --%>
                <input type="number" class="form-control" name="maxBorrow" value="${reader.maxBorrow}"
                       min="1" max="50" placeholder="留空按类型默认">
            </div>
            <%-- 状态 --%>
            <div class="col-md-4">
                <%-- 标签 --%>
                <label class="form-label">状态</label>
                <%-- 下拉框 --%>
                <select class="form-select" name="status">
                    <%-- 正常 --%>
                    <option value="1" ${reader.status == 1 ? 'selected' : ''}>正常</option>
                    <%-- 挂失 --%>
                    <option value="0" ${reader.status == 0 ? 'selected' : ''}>挂失</option>
                </select>
            </div>
        </div>
        <%-- 操作按钮 --%>
        <div class="mt-4">
            <%-- 保存 --%>
            <button type="submit" class="btn btn-primary">保存</button>
            <%-- 取消 --%>
            <a class="btn btn-outline-secondary" href="${ctx}/reader/list">取消</a>
        </div>
    </form>
</div>
<%-- 页脚 --%>
<%@ include file="../common/footer.jsp" %>
