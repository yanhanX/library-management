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
        <%-- 借书人：由管理员选择读者，读者不能自己借书 --%>
        <div class="mb-3">
            <%-- 标签 --%>
            <label class="form-label">借书人（读者）<span class="required">*</span></label>
            <%-- 读者搜索框 --%>
            <input type="text" class="form-control mb-2" id="readerSearch"
                   placeholder="搜索读者证号或姓名，例如 陈思远 或 R2026" autocomplete="off">
            <%-- 读者下拉，带出档案信息供自动展示 --%>
            <select class="form-select" id="readerId" name="readerId" required>
                <%-- 未选择提示 --%>
                <option value="">请选择读者</option>
                <%-- 遍历正常状态读者 --%>
                <c:forEach var="r" items="${readers}">
                    <%-- 选项：证号 姓名（在借/额度），data 属性供 JS 读取 --%>
                    <option value="${r.id}"
                            data-no="${r.readerNo}"
                            data-name="${r.name}"
                            data-type="${r.readerType == 2 ? '教师' : '学生'}"
                            data-phone="${r.phone}"
                            data-borrowing="${r.borrowingCount}"
                            data-max="${r.maxBorrow}">
                        ${r.readerNo} ${r.name}（在借 ${r.borrowingCount}/${r.maxBorrow}）
                    </option>
                </c:forEach>
            </select>
            <%-- 说明 --%>
            <div class="form-text">挂失读者不出现在列表中；读者自助注册后会自动出现在这里</div>
            <%-- 选中读者后自动显示的档案信息 --%>
            <div id="readerInfo" class="alert alert-info py-2 mt-2 d-none">
                <%-- 档案信息 --%>
                <div class="row g-1" style="font-size:12.5px;">
                    <%-- 证号 --%>
                    <div class="col-md-4">读者证号：<strong id="riNo"></strong></div>
                    <%-- 姓名 --%>
                    <div class="col-md-4">姓名：<strong id="riName"></strong></div>
                    <%-- 类型 --%>
                    <div class="col-md-4">类型：<span id="riType"></span></div>
                    <%-- 手机号 --%>
                    <div class="col-md-4">手机号：<span id="riPhone"></span></div>
                    <%-- 在借与额度 --%>
                    <div class="col-md-4">在借/额度：<span id="riBorrowing"></span></div>
                </div>
            </div>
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
