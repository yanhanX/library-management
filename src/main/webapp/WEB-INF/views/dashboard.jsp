<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入 JSTL 核心标签 --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 引入数字格式化标签 --%>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%-- 引入公共页头 --%>
<%@ include file="common/header.jsp" %>
<%-- 页面标题 --%>
<div class="page-head">
    <%-- 标题与说明 --%>
    <div>
        <%-- 标题 --%>
        <h2>首页看板</h2>
    <%-- 读者只看自己的数据 --%>
    <c:if test="${data.scopeMine}">
        <span class="text-muted" style="font-size:12.5px;">借阅与罚金仅统计本人</span>
    </c:if>
        <%-- 说明 --%>
        <div class="sub">馆藏与借阅的整体运行情况</div>
    </div>
    <%-- 刷新时间提示 --%>
    <div class="text-muted" style="font-size:12.5px;">数据实时统计</div>
</div>
<%-- 欢迎横幅 --%>
<section class="hero">
    <%-- 欢迎语，带当前登录人姓名 --%>
    <h1>你好，${sessionScope.loginUser.realName}</h1>
    <%-- 副说明 --%>
    <p>当前在借 ${data.borrowActive} 笔，逾期 ${data.overdueTotal} 笔，未缴罚金 ￥${data.unpaidFine}。</p>
    <%-- 快捷操作 --%>
    <div class="hero-actions">
        <%-- 快速借书 --%>
        <%-- 办理借书只对管理员开放 --%>
        <c:if test="${sessionScope.loginUser.role == 0}">
            <a class="btn btn-sm" href="${ctx}/borrow/form">办理借书</a>
        </c:if>
        <%-- 办理还书 --%>
        <a class="btn btn-sm" href="${ctx}/borrow/list">借阅列表</a>
        <%-- 逾期处理 --%>
        <%-- 逾期清单只对管理员开放 --%>
        <c:if test="${sessionScope.loginUser.role == 0}">
            <a class="btn btn-sm" href="${ctx}/borrow/overdue">处理逾期</a>
        </c:if>
    </div>
</section>
<%-- 指标卡片区 --%>
<div class="row g-3 mt-4">
    <%-- 图书品种 --%>
    <div class="col-6 col-xl-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 图标与标签 --%>
            <div class="stat-top"><span class="stat-ico">▤</span><span class="stat-label">图书品种</span></div>
            <%-- 数值 --%>
            <div class="stat-value">${data.bookKinds}<small>种</small></div>
            <%-- 说明 --%>
            <div class="stat-foot">在册可管理的图书种类</div>
        </div>
    </div>
    <%-- 馆藏册数 --%>
    <div class="col-6 col-xl-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 图标与标签 --%>
            <div class="stat-top"><span class="stat-ico ok">▦</span><span class="stat-label">馆藏册数</span></div>
            <%-- 数值 --%>
            <div class="stat-value">${data.bookTotal}<small>册</small></div>
            <%-- 说明 --%>
            <div class="stat-foot">全部图书实物总量</div>
        </div>
    </div>
    <%-- 可借册数 --%>
    <div class="col-6 col-xl-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 图标与标签 --%>
            <div class="stat-top"><span class="stat-ico">◍</span><span class="stat-label">可借册数</span></div>
            <%-- 数值 --%>
            <div class="stat-value">${data.bookAvailable}<small>册</small></div>
            <%-- 说明 --%>
            <div class="stat-foot">当前在架上可外借的数量</div>
        </div>
    </div>
    <%-- 在册读者 --%>
    <div class="col-6 col-xl-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 图标与标签 --%>
            <div class="stat-top"><span class="stat-ico warn">◉</span><span class="stat-label">在册读者</span></div>
            <%-- 数值 --%>
            <div class="stat-value">${data.readerTotal}<small>人</small></div>
            <%-- 说明 --%>
            <div class="stat-foot">已登记借阅证的读者</div>
        </div>
    </div>
    <%-- 累计借阅 --%>
    <div class="col-6 col-xl-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 图标与标签 --%>
            <div class="stat-top"><span class="stat-ico">⇄</span><span class="stat-label">累计借阅</span></div>
            <%-- 数值 --%>
            <div class="stat-value">${data.borrowTotal}<small>笔</small></div>
            <%-- 说明 --%>
            <div class="stat-foot">${data.scopeMine ? '本人借阅记录' : '历史全部借阅记录'}</div>
        </div>
    </div>
    <%-- 当前在借 --%>
    <div class="col-6 col-xl-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 图标与标签 --%>
            <div class="stat-top"><span class="stat-ico">◎</span><span class="stat-label">当前在借</span></div>
            <%-- 数值 --%>
            <div class="stat-value">${data.borrowActive}<small>笔</small></div>
            <%-- 说明 --%>
            <div class="stat-foot">${data.scopeMine ? '本人尚未归还' : '尚未归还的借阅记录'}</div>
        </div>
    </div>
    <%-- 逾期未还 --%>
    <div class="col-6 col-xl-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 图标与标签 --%>
            <div class="stat-top"><span class="stat-ico danger">◷</span><span class="stat-label">逾期未还</span></div>
            <%-- 数值 --%>
            <div class="stat-value text-danger">${data.overdueTotal}<small>笔</small></div>
            <%-- 说明 --%>
            <div class="stat-foot">${data.scopeMine ? '本人已逾期' : '已超过应还日期的记录'}</div>
        </div>
    </div>
    <%-- 未缴罚金 --%>
    <div class="col-6 col-xl-3">
        <%-- 卡片 --%>
        <div class="stat-card">
            <%-- 图标与标签 --%>
            <div class="stat-top"><span class="stat-ico danger">¥</span><span class="stat-label">未缴罚金</span></div>
            <%-- 数值 --%>
            <div class="stat-value">￥${data.unpaidFine}</div>
            <%-- 说明 --%>
            <div class="stat-foot">${data.scopeMine ? '本人未缴罚金' : '待读者缴纳的金额合计'}</div>
        </div>
    </div>
</div>
<%-- 两栏：馆藏健康 + 待处理 --%>
<div class="row g-3 mt-1">
    <%-- 左：馆藏健康度 --%>
    <div class="col-lg-7">
        <%-- 面板 --%>
        <div class="panel">
            <%-- 标题 --%>
            <div class="panel-head"><h3>馆藏健康度</h3><span class="hint">按当前数据实时计算</span></div>
            <%-- 可借率 --%>
            <div class="mb-3">
                <%-- 标签与百分比 --%>
                <div class="d-flex justify-content-between mb-1" style="font-size:12.5px;color:var(--muted);">
                    <%-- 标签 --%>
                    <span>可借率</span>
                    <%-- 百分比，总数大于 0 才计算 --%>
                    <span>
                        <%-- 按条件分支展示 --%>
                        <c:choose>
                            <%-- 有数据 --%>
                            <c:when test="${data.bookTotal > 0}">
                                <%-- 百分比格式化输出 --%>
                                <fmt:formatNumber value="${data.bookAvailable * 100 / data.bookTotal}" maxFractionDigits="0"/>%
                            </c:when>
                            <%-- 无数据 --%>
                            <c:otherwise>0%</c:otherwise>
                        </c:choose>
                    </span>
                </div>
                <%-- 进度条 --%>
                <div class="meter">
                    <%-- 宽度按比例 --%>
                    <span style="width:${data.bookTotal > 0 ? data.bookAvailable * 100 / data.bookTotal : 0}%;"></span>
                </div>
            </div>
            <%-- 逾期占比 --%>
            <div class="mb-3">
                <%-- 标签与数值 --%>
                <div class="d-flex justify-content-between mb-1" style="font-size:12.5px;color:var(--muted);">
                    <%-- 标签 --%>
                    <span>在借中逾期占比</span>
                    <%-- 数值 --%>
                    <span>${data.overdueTotal} / ${data.borrowActive}</span>
                </div>
                <%-- 进度条 --%>
                <div class="meter is-danger">
                    <%-- 宽度按逾期占比 --%>
                    <span style="width:${data.borrowActive > 0 ? data.overdueTotal * 100 / data.borrowActive : 0}%;"></span>
                </div>
            </div>
            <%-- 罚金回收 --%>
            <div>
                <%-- 标签与金额 --%>
                <div class="d-flex justify-content-between mb-1" style="font-size:12.5px;color:var(--muted);">
                    <%-- 标签 --%>
                    <span>未缴罚金金额</span>
                    <%-- 金额 --%>
                    <span>￥${data.unpaidFine}</span>
                </div>
                <%-- 进度条按 100 元上限示意 --%>
                <div class="meter is-warn">
                    <%-- 宽度 --%>
                    <span style="width:${data.unpaidFine > 100 ? 100 : data.unpaidFine}%;"></span>
                </div>
            </div>
        </div>
    </div>
    <%-- 右：待处理事项 --%>
    <div class="col-lg-5">
        <%-- 面板 --%>
        <div class="panel">
            <%-- 标题 --%>
            <div class="panel-head"><h3>待处理事项</h3><span class="hint">按优先级排列</span></div>
            <%-- 逾期事项 --%>
            <div class="d-flex align-items-start gap-2 mb-3">
                <%-- 图标 --%>
                <span class="stat-ico danger">!</span>
                <%-- 文字 --%>
                <div>
                    <%-- 标题 --%>
                    <div style="font-weight:600;font-size:13px;">逾期未还 ${data.overdueTotal} 笔</div>
                    <%-- 说明 --%>
                    <div style="font-size:12px;color:var(--muted);">建议电话提醒读者，归还时自动计罚金</div>
                </div>
            </div>
            <%-- 罚金事项 --%>
            <div class="d-flex align-items-start gap-2 mb-3">
                <%-- 图标 --%>
                <span class="stat-ico warn">¥</span>
                <%-- 文字 --%>
                <div>
                    <%-- 标题 --%>
                    <div style="font-weight:600;font-size:13px;">未缴罚金 ￥${data.unpaidFine}</div>
                    <%-- 说明 --%>
                    <div style="font-size:12px;color:var(--muted);">超过 10 元将暂停该读者借阅</div>
                </div>
            </div>
            <%-- 库存事项 --%>
            <div class="d-flex align-items-start gap-2">
                <%-- 图标 --%>
                <span class="stat-ico ok">✓</span>
                <%-- 文字 --%>
                <div>
                    <%-- 标题 --%>
                    <div style="font-weight:600;font-size:13px;">可借 ${data.bookAvailable} 册</div>
                    <%-- 说明 --%>
                    <div style="font-size:12px;color:var(--muted);">库存不足时在图书管理中补录</div>
                </div>
            </div>
        </div>
    </div>
</div>
<%-- 业务说明 --%>
<div class="panel mt-3">
    <%-- 标题 --%>
    <div class="panel-head"><h3>系统说明</h3></div>
    <%-- 说明列表 --%>
    <ul style="margin:0;padding-left:18px;font-size:13px;line-height:2;color:var(--ink-2);">
        <%-- 借书流程 --%>
        <li>借书：借阅管理 → 办理借书，同一事务内扣减库存并新增记录，失败整体回滚。</li>
        <%-- 还书流程 --%>
        <li>还书：借阅列表 → 归还，回写库存与状态；逾期按 0.5 元/天自动生成罚金。</li>
        <%-- 权限说明 --%>
        <li>权限：普通馆员可办理借还与查询；删除、分类维护、统计报表仅管理员可用。</li>
        <%-- 安全说明 --%>
        <li>安全：密码 SHA-256 加盐迭代 1024 次存储；连续 5 次失败锁定 10 分钟。</li>
    </ul>
</div>
<%-- 页脚 --%>
<%@ include file="common/footer.jsp" %>
