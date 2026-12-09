<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" %>
<%-- 引入 JSTL 核心标签 --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 引入 EL 函数标签，用于菜单高亮与姓名首字 --%>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%-- 计算上下文路径 --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- 当前请求地址，用于菜单高亮 --%>
<c:set var="uri" value="${pageContext.request.requestURI}" />
<%-- 当前查询串，用于区分“我的”和“全部” --%>
<c:set var="qs" value="${pageContext.request.queryString}" />
<%-- 是否处于“只看我的”范围 --%>
<c:set var="isMine" value="${fn:contains(qs, 'mine=1')}" />
<!DOCTYPE html>
<%-- 页面根元素与语言 --%>
<html lang="zh-CN">
<%-- 页面头部：字符集、样式与主题预加载 --%>
<head>
    <%-- 页面字符集 --%>
    <meta charset="UTF-8">
    <%-- 移动端适配 --%>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%-- 页面标题 --%>
    <title>${empty pageTitle ? '图书管理系统' : pageTitle}</title>
    <%-- 主题预加载：在首帧渲染前应用已保存的主题，避免闪白 --%>
    <script>
        // 立即执行，此时样式表尚未生效
        (function () {
            // 默认浅色
            var t = 'light';
            // 读取用户上次的选择
            try {
                var saved = window.localStorage.getItem('library-theme');
                // 只有明确存了 dark 才用深色
                if (saved === 'dark') {
                    t = 'dark';
                }
            } catch (e) {
                // 隐私模式下读取失败，保持默认浅色
            }
            // 写到根元素，CSS 变量立即按主题取值
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
    <%-- 本地 Bootstrap 基础样式 --%>
    <link rel="stylesheet" href="${ctx}/static/css/bootstrap.min.css">
    <%-- 项目视觉样式 --%>
    <link rel="stylesheet" href="${ctx}/static/css/app.css">
</head>
<%-- 页面主体 --%>
<body class="app-body">
<%-- 顶栏：品牌、角色、当前用户、退出 --%>
<header class="topbar">
    <%-- 左侧品牌 --%>
    <a class="brand" href="${ctx}/dashboard">
        <%-- 品牌方块 --%>
        <span class="brand-mark">书</span>
        <%-- 品牌文字 --%>
        <span class="brand-text">图书管理系统<small>Library Console</small></span>
    </a>
    <%-- 右侧用户区 --%>
    <div class="topbar-right">
        <%-- 主题切换开关：浅色 / 深色 --%>
        <button type="button" class="theme-switch" role="switch" aria-checked="false"
                aria-label="切换到深色模式" title="切换到深色模式">
            <%-- 滑动圆钮，内含太阳与月亮 --%>
            <span class="ts-knob">
                <%-- 浅色模式显示太阳 --%>
                <i class="ts-ico ts-sun">☀</i>
                <%-- 深色模式显示月亮 --%>
                <i class="ts-ico ts-moon">☾</i>
            </span>
        </button>
        <%-- 角色标签：管理员红色，普通馆员中性色 --%>
        <span class="role-chip ${sessionScope.loginUser.role == 0 ? '' : 'is-staff'}">
            <%-- 角色文字 --%>
            <c:choose>
                <%-- 管理员 --%>
                <c:when test="${sessionScope.loginUser.role == 0}">管理员</c:when>
                <%-- 普通馆员 --%>
                <c:otherwise>普通馆员</c:otherwise>
            </c:choose>
        </span>
        <%-- 用户信息 --%>
        <div class="user-chip">
            <%-- 头像显示姓名首字 --%>
            <span class="avatar">${fn:substring(sessionScope.loginUser.realName, 0, 1)}</span>
            <%-- 姓名与账号 --%>
            <span class="user-meta">
                <%-- 用户姓名 --%>
                <strong>${sessionScope.loginUser.realName}</strong>
                <%-- 用户账号 --%>
                <small>@${sessionScope.loginUser.username}</small>
            </span>
        </div>
        <%-- 退出登录 --%>
        <a class="logout-btn" href="${ctx}/logout">退出</a>
    </div>
</header>
<%-- 主体：左侧菜单 + 右侧内容 --%>
<div class="layout">
    <%-- 侧栏 --%>
    <aside class="sidebar">
        <%-- 第一组：概览 --%>
        <div class="menu-group">
            <%-- 分组标题 --%>
            <div class="menu-title">概览</div>
            <%-- 首页看板 --%>
            <a class="menu-item ${fn:contains(uri, '/dashboard') ? 'active' : ''}" href="${ctx}/dashboard">
                <%-- 图标底板 --%>
                <i class="menu-icon">◈</i>
                <%-- 菜单文字 --%>
                <span class="menu-text">首页看板</span>
            </a>
        </div>
        <%-- 馆藏分组：所有登录账号都能浏览全部图书与借出状态 --%>
        <div class="menu-group">
            <%-- 分组标题 --%>
            <div class="menu-title">馆藏</div>
            <%-- 所有图书：只读清单，标注是否借出 --%>
            <a class="menu-item ${fn:contains(uri, '/catalog/') ? 'active' : ''}" href="${ctx}/catalog/list">
                <%-- 图标 --%>
                <i class="menu-icon">▥</i>
                <%-- 文字 --%>
                <span class="menu-text">所有图书</span>
            </a>
        </div>
        <%-- 第二组：我的，仅读者可见，整组撑开铺满 --%>
        <c:if test="${sessionScope.loginUser.role != 0}">
        <div class="menu-group menu-group-fill">
            <%-- 分组标题 --%>
            <div class="menu-title">我的</div>
            <%-- 我的借阅：读者按 reader_id 过滤，管理员点进来也是全部 --%>
            <a class="menu-item ${fn:contains(uri, '/borrow/list') ? 'active' : ''}" href="${ctx}/borrow/list">
                <%-- 图标 --%>
                <i class="menu-icon">⇄</i>
                <%-- 文字 --%>
                <span class="menu-text">我的借阅</span>
            </a>
            <%-- 我的罚金：读者只看自己的罚金 --%>
            <a class="menu-item ${fn:contains(uri, '/borrow/fine') ? 'active' : ''}" href="${ctx}/borrow/fine">
                <%-- 图标 --%>
                <i class="menu-icon">¥</i>
                <%-- 文字 --%>
                <span class="menu-text">我的罚金</span>
            </a>
        </div>
        </c:if>
        <%-- 第三组：管理员专区，仅管理员可见 --%>
        <c:if test="${sessionScope.loginUser.role == 0}">
            <%-- 分组容器，整组撑开并等距铺满 --%>
            <div class="menu-group menu-group-fill">
                <%-- 分组标题 --%>
                <div class="menu-title">管理员专区</div>
                <%-- 办理借书：管理员代读者借书 --%>
                <a class="menu-item ${fn:contains(uri, '/borrow/form') ? 'active' : ''}" href="${ctx}/borrow/form">
                    <%-- 图标 --%>
                    <i class="menu-icon">＋</i>
                    <%-- 文字 --%>
                    <span class="menu-text">办理借书</span>
                </a>
                <%-- 借阅管理：全部借阅记录 --%>
                <a class="menu-item ${fn:contains(uri, '/borrow/list') ? 'active' : ''}" href="${ctx}/borrow/list">
                    <%-- 图标 --%>
                    <i class="menu-icon">≡</i>
                    <%-- 文字 --%>
                    <span class="menu-text">借阅管理</span>
                </a>
                <%-- 罚金管理：全部罚金记录与缴纳登记 --%>
                <a class="menu-item ${fn:contains(uri, '/borrow/fine') ? 'active' : ''}" href="${ctx}/borrow/fine">
                    <%-- 图标 --%>
                    <i class="menu-icon">￥</i>
                    <%-- 文字 --%>
                    <span class="menu-text">罚金管理</span>
                </a>
                <%-- 逾期清单 --%>
                <a class="menu-item ${fn:contains(uri, '/borrow/overdue') ? 'active' : ''}" href="${ctx}/borrow/overdue">
                    <%-- 图标 --%>
                    <i class="menu-icon">◷</i>
                    <%-- 文字 --%>
                    <span class="menu-text">逾期清单</span>
                </a>
                <%-- 读者管理：查看自助注册的读者并维护档案 --%>
                <a class="menu-item ${fn:contains(uri, '/reader/') ? 'active' : ''}" href="${ctx}/reader/list">
                    <%-- 图标 --%>
                    <i class="menu-icon">◍</i>
                    <%-- 文字 --%>
                    <span class="menu-text">读者管理</span>
                </a>
                <%-- 图书管理 --%>
                <a class="menu-item ${fn:contains(uri, '/book/') ? 'active' : ''}" href="${ctx}/book/list">
                    <%-- 图标 --%>
                    <i class="menu-icon">▤</i>
                    <%-- 文字 --%>
                    <span class="menu-text">图书管理</span>
                </a>
                <%-- 图书分类 --%>
                <a class="menu-item ${fn:contains(uri, '/category/') ? 'active' : ''}" href="${ctx}/category/list">
                    <%-- 图标 --%>
                    <i class="menu-icon">▦</i>
                    <%-- 文字 --%>
                    <span class="menu-text">图书分类</span>
                </a>
                <%-- 统计报表 --%>
                <a class="menu-item ${fn:contains(uri, '/report/') ? 'active' : ''}" href="${ctx}/report/index">
                    <%-- 图标 --%>
                    <i class="menu-icon">◔</i>
                    <%-- 文字 --%>
                    <span class="menu-text">统计报表</span>
                </a>
            </div>
        </c:if>
        <%-- 侧栏底部版本 --%>
        <div class="sidebar-foot">v1.0 · Java Web 实训项目</div>
    </aside>
    <%-- 右侧内容 --%>
    <main class="content">
        <%-- 操作成功提示 --%>
        <c:if test="${not empty msg}">
            <%-- 成功条 --%>
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <%-- 提示内容 --%>
                ${msg}
                <%-- 关闭按钮 --%>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="关闭"></button>
            </div>
        </c:if>
        <%-- 操作失败提示 --%>
        <c:if test="${not empty err}">
            <%-- 失败条 --%>
            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                <%-- 提示内容 --%>
                ${err}
                <%-- 关闭按钮 --%>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="关闭"></button>
            </div>
        </c:if>
