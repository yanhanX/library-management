<%-- 页面指令与说明 --%>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" buffer="128kb" language="java" %>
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
    <%-- 标题 --%>
    <title>403 无权限</title>
    <%-- 本地样式 --%>
    <%-- 主题预加载：默认浅色，读取上次选择 --%>
    <script>
        // 首帧前应用主题
        (function () {
            // 默认浅色
            var t = 'light';
            // 读取上次选择
            try {
                // 仅接受 dark
                if (window.localStorage.getItem('library-theme') === 'dark') {
                    // 使用深色
                    t = 'dark';
                }
            } catch (e) {
                // 忽略存储异常
            }
            // 写到根元素
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
    <%-- 本地 Bootstrap 样式 --%>
    <link rel="stylesheet" href="${ctx}/static/css/bootstrap.min.css">
    <%-- 项目样式 --%>
    <link rel="stylesheet" href="${ctx}/static/css/app.css">
</head>
<%-- 页面主体 --%>
<body>
<%-- 错误页容器 --%>
<div class="error-page">
    <%-- 错误码 --%>
    <div class="error-code">403</div>
    <%-- 提示标题 --%>
    <h4 class="mb-2">没有操作权限</h4>
    <%-- 具体提示，来自拦截器 --%>
    <p class="text-muted">${empty message ? '当前账号无权访问该功能，请联系管理员。' : message}</p>
    <%-- 返回首页 --%>
    <a class="btn btn-primary btn-sm" href="${ctx}/dashboard">返回首页</a>
    <%-- 返回上一页 --%>
    <a class="btn btn-outline-secondary btn-sm" href="javascript:history.back();">返回上一页</a>
</div>
</body>
</html>
