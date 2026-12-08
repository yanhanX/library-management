<%-- 页面指令与说明 --%>
<%@ page pageEncoding="UTF-8" buffer="128kb" contentType="text/html;charset=UTF-8" %>
<%-- 引入 JSTL 核心标签 --%>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%-- 计算上下文路径 --%>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<%-- 页面根元素与语言 --%>
<html lang="zh-CN">
<%-- 页面头部：字符集、样式与主题预加载 --%>
<head>
    <%-- 字符集 --%>
    <meta charset="UTF-8">
    <%-- 移动端适配 --%>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%-- 标题 --%>
    <title>登录 · 图书管理系统</title>
    <%-- 主题预加载：首帧前应用上次选择，默认浅色 --%>
    <script>
        // 在 CSS 加载前应用主题，防止页面闪色
        (function () {
            // 默认浅色
            var t = 'light';
            // 尝试读取上次选择
            try {
                // 只接受 dark 值
                if (window.localStorage.getItem('library-theme') === 'dark') {
                    // 使用深色
                    t = 'dark';
                }
            } catch (e) {
                // 隐私模式下保持浅色默认
            }
            // 写到 html 根元素
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
    <%-- 本地 Bootstrap --%>
    <link rel="stylesheet" href="${ctx}/static/css/bootstrap.min.css">
    <%-- 项目样式 --%>
    <link rel="stylesheet" href="${ctx}/static/css/app.css">
</head>
<%-- 页面主体 --%>
<body class="login-page">
<%-- 登录外壳：左侧品牌 + 右侧表单 --%>
<div class="login-shell">
    <%-- 左侧品牌区 --%>
    <section class="login-side login-side-plain">
        <%-- 结构说明 --%>
        <div>
            <%-- 主题切换开关：放在系统名正上方 --%>
            <button type="button" class="theme-switch login-head-switch" role="switch" aria-checked="false"
                    aria-label="切换到深色模式" title="切换到深色模式">
                <%-- 滑动圆钮 --%>
                <span class="ts-knob">
                    <%-- 浅色图标 --%>
                    <i class="ts-ico ts-sun">☀</i>
                    <%-- 深色图标 --%>
                    <i class="ts-ico ts-moon">☾</i>
                </span>
            </button>
            <%-- 系统名 --%>
            <h1>图书管理系统</h1>
            <%-- 简介 --%>
            <p>面向院校与社区图书馆的借阅管理系统。<br>馆藏、读者、借还、罚金与统计，一条链路走通。</p>
            <%-- 特性列表 --%>
            <div class="login-feats">
                <%-- 特性一 --%>
                <div><span class="dot">✓</span>借还业务全程事务，库存与记录一致</div>
                <%-- 特性二 --%>
                <div><span class="dot">✓</span>分角色权限，敏感操作留痕</div>
                <%-- 特性三 --%>
                <div><span class="dot">✓</span>密码加盐哈希，失败锁定防护</div>
            </div>
        </div>
        <%-- 版权 --%>
        <div class="login-foot">Java Web 实训项目 · Spring MVC + JDBC + JSP</div>
    </section>
    <%-- 右侧表单区 --%>
    <section class="login-main">
        <%-- 表单标题 --%>
        <h2>登录控制台</h2>
        <%-- 副标题 --%>
        <div class="hint">请输入账号与密码进入系统</div>
        <%-- 会话失效提示 --%>
        <c:if test="${not empty msg}">
            <%-- 警告条 --%>
            <div class="alert alert-warning py-2">${msg}</div>
        </c:if>
        <%-- 注册成功提示 --%>
        <c:if test="${not empty ok}">
            <%-- 成功条 --%>
            <div class="alert alert-success py-2">${ok}</div>
        </c:if>
        <%-- 登录失败提示 --%>
        <c:if test="${not empty err}">
            <%-- 错误条 --%>
            <div class="alert alert-danger py-2">${err}</div>
        </c:if>
        <%-- 登录表单，服务端校验 --%>
        <form action="${ctx}/doLogin" method="post" autocomplete="off">
            <%-- 账号 --%>
            <div class="mb-3">
                <%-- 标签 --%>
                <label for="username" class="form-label">账号</label>
                <%-- 输入框，回显上次账号 --%>
                <input type="text" class="form-control" id="username" name="username"
                       value="${username}" placeholder="请输入账号" required maxlength="32">
            </div>
            <%-- 密码 --%>
            <div class="mb-3">
                <%-- 标签 --%>
                <label for="password" class="form-label">密码</label>
                <%-- 密码框 --%>
                <input type="password" class="form-control" id="password" name="password"
                       placeholder="请输入密码" required maxlength="20">
            </div>
            <%-- 提交 --%>
            <button type="submit" class="btn btn-primary w-100 mt-2">登 录</button>
        </form>
        <%-- 注册入口 --%>
        <div class="register-login-link">还没有账号？<a href="${ctx}/register">立即注册</a></div>
    </section>
</div>
<%-- 本地 Bootstrap 脚本 --%>
<script src="${ctx}/static/js/bootstrap.bundle.min.js"></script>
<%-- 液态玻璃高光跟随 --%>
<script src="${ctx}/static/js/liquid.js"></script>
<%-- 主题切换脚本 --%>
<script src="${ctx}/static/js/theme.js"></script>
</body>
</html>
