<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入公共页头 --%>
<%@ include file="../common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 标题 --%>
    <h2>办理借书</h2>
    <%-- 返回列表 --%>
    <a class="btn btn-sm btn-outline-secondary" href="${ctx}/borrow/list">返回借阅列表</a>
</div>
<%-- 借书表单卡片 --%>
<div class="form-card">
    <%-- 提交到借书接口 --%>
    <form action="${ctx}/borrow/save" method="post">
        <%-- 借书人：固定为当前登录账号，不允许代他人借书 --%>
        <div class="mb-3">
            <%-- 标签 --%>
            <label class="form-label">借书人（当前登录账号）</label>
            <%-- 只读档案卡片 --%>
            <div class="alert alert-info py-2">
                <%-- 档案信息 --%>
                <div class="row g-1" style="font-size:12.5px;">
                    <%-- 证号 --%>
                    <div class="col-md-4">读者证号：<strong>${reader.readerNo}</strong></div>
                    <%-- 姓名 --%>
                    <div class="col-md-4">姓名：<strong>${reader.name}</strong></div>
                    <%-- 类型 --%>
                    <div class="col-md-4">类型：${reader.readerType == 2 ? '教师' : '学生'}</div>
                    <%-- 手机号 --%>
                    <div class="col-md-4">手机号：${reader.phone}</div>
                    <%-- 在借与额度 --%>
                    <div class="col-md-4">在借/额度：${reader.borrowingCount} / ${reader.maxBorrow}</div>
                </div>
            </div>
            <%-- 规则说明 --%>
            <div class="form-text">借书人自动取当前登录账号，不能代其他读者借书</div>
        </div>
        <%-- 图书选择 --%>
        <div class="mb-3">
            <%-- 标签 --%>
            <label class="form-label">图书<span class="required">*</span></label>
            <%-- 图书搜索框：按书名或编号过滤下拉选项 --%>
            <input type="text" class="form-control mb-2" id="bookSearch"
                   placeholder="搜索书名或图书编号，例如 Java 或 B0001" autocomplete="off">
            <%-- 下拉框，只列出可借图书 --%>
            <select class="form-select" id="bookId" name="bookId" required>
                <%-- 未选择提示 --%>
                <option value="">请选择图书</option>
                <%-- 遍历可借图书 --%>
                <c:forEach var="b" items="${books}">
                    <%-- 选项：编号 书名（可借 n 册） --%>
                    <option value="${b.id}">${b.bookNo} 《${b.title}》（可借 ${b.availableCount} 册）</option>
                </c:forEach>
            </select>
            <%-- 搜索命中数量提示 --%>
            <div class="form-text" id="bookSearchHint">共 ${fn:length(books)} 本可借图书</div>
            <%-- 规则说明 --%>
            <div class="form-text">借完的图书会自动从列表移除，归还后自动恢复</div>
        </div>
        <%-- 借期说明 --%>
        <div class="alert alert-info py-2" style="font-size:13px;">
            <%-- 业务规则说明 --%>
            借期 30 天；同一读者不能重复借同一本未归还的书；未缴罚金超过 10 元时暂停借阅。
        </div>
        <%-- 操作按钮 --%>
        <div class="mt-3">
            <%-- 提交 --%>
            <button type="submit" class="btn btn-primary">确认借出</button>
            <%-- 取消 --%>
            <a class="btn btn-outline-secondary" href="${ctx}/borrow/list">取消</a>
        </div>
    </form>
</div>
<%-- 借书页专用交互脚本 --%>
<script src="${ctx}/static/js/borrow-form.js"></script>
<%-- 页脚 --%>
<%@ include file="../common/footer.jsp" %>
