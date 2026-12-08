<%-- 页面指令与说明 --%>
<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" buffer="128kb" language="java" %>
<%-- 欢迎页：直接转发到登录控制器，避免用户直接看到目录列表 --%>
<%
    // 跳转到登录入口，由控制器判断是否已登录
    response.sendRedirect(request.getContextPath() + "/login");
%>
