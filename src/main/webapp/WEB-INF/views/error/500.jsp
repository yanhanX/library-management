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
    <title>系统异常</title>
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
    <div class="error-code">500</div>
    <%-- 提示标题 --%>
    <h4 class="mb-2">系统处理出现异常</h4>
    <%-- 提示信息，不输出堆栈 --%>
    <p class="text-muted">${empty message ? '服务器内部错误，请稍后重试或联系管理员。' : message}</p>
    <%-- 返回首页 --%>
    <a class="btn btn-primary btn-sm" href="${ctx}/dashboard">返回首页</a>
</div>
</body>
</html>
