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
    <%-- 页面字符集 --%>
    <meta charset="UTF-8">
    <%-- 移动端适配 --%>
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <%-- 页面标题 --%>
    <title>创建账号 · 图书管理系统</title>
    <%-- 主题预加载：读取上次选择，默认浅色 --%>
    <script>
        // 在首帧样式计算前应用主题
        (function () {
            // 默认浅色
            var t = 'light';
            // 尝试读上次选择
            try {
                // 只有明确存 dark 才切深色
                if (window.localStorage.getItem('library-theme') === 'dark') {
                    // 应用深色
                    t = 'dark';
                }
            } catch (e) {
                // 存储不可用时保留浅色
            }
            // 写入根节点
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
    <%-- 本地 Bootstrap --%>
    <link rel="stylesheet" href="${ctx}/static/css/bootstrap.min.css">
    <%-- 项目样式 --%>
    <link rel="stylesheet" href="${ctx}/static/css/app.css">
</head>
<%-- 页面主体 --%>
<body class="login-page register-page">
<%-- 注册双栏卡片 --%>
<div class="login-shell register-shell">
    <%-- 左侧品牌与权益说明 --%>
    <section class="login-side register-side login-side-plain">
        <%-- 结构说明 --%>
        <div>
            <%-- 主题切换开关：与登录页一样放在系统标题正上方 --%>
            <button type="button" class="theme-switch register-head-switch" role="switch" aria-checked="false"
                    aria-label="切换到深色模式" title="切换到深色模式">
                <%-- 滑动圆钮 --%>
                <span class="ts-knob">
                    <%-- 浅色太阳 --%>
                    <i class="ts-ico ts-sun">☀</i>
                    <%-- 深色月亮 --%>
                    <i class="ts-ico ts-moon">☾</i>
                </span>
            </button>
            <%-- 系统名称 --%>
            <h1>加入图书管理系统</h1>
            <%-- 注册说明 --%>
            <p>创建一个馆员账号，开始办理借阅、归还和读者服务。</p>
            <%-- 注册权益列表 --%>
            <div class="login-feats">
                <%-- 权益一 --%>
                <div><span class="dot">✓</span>账号创建后即可登录办理业务</div>
                <%-- 权益二 --%>
                <div><span class="dot">✓</span>新账号默认为普通馆员角色</div>
                <%-- 权益三 --%>
                <div><span class="dot">✓</span>密码加盐哈希存储，不保存明文</div>
            </div>
        </div>
        <%-- 已注册人数 --%>
        <div class="register-count">已有 <strong>${userCount}</strong> 个账号加入</div>
    </section>
    <%-- 右侧注册表单 --%>
    <section class="login-main register-main">
        <%-- 表单标题 --%>
        <h2>创建账号</h2>
        <%-- 表单说明 --%>
        <div class="hint">填写以下信息完成注册</div>
        <%-- 注册错误提示 --%>
        <c:if test="${not empty err}">
            <%-- 错误提示条 --%>
            <div class="alert alert-danger py-2">${err}</div>
        </c:if>
        <%-- 注册表单，服务端再次校验所有字段 --%>
        <form action="${ctx}/doRegister" method="post" autocomplete="off" id="registerForm">
            <%-- 用户名 --%>
            <div class="mb-3">
                <%-- 用户名标签 --%>
                <label for="username" class="form-label">账号<span class="required">*</span></label>
                <%-- 用户名输入 --%>
                <input type="text" class="form-control" id="username" name="username"
                       value="${form.username}" placeholder="4-20 位，以英文字母开头" required maxlength="20">
                <%-- 用户名规则提示 --%>
                <div class="form-text">可使用英文字母、数字、下划线</div>
            </div>
            <%-- 姓名与手机号并排 --%>
            <div class="row g-3">
                <%-- 姓名 --%>
                <div class="col-md-5 mb-2">
                    <%-- 姓名标签 --%>
                    <label for="realName" class="form-label">姓名<span class="required">*</span></label>
                    <%-- 姓名输入，仅接受中文 --%>
                    <input type="text" class="form-control" id="realName" name="realName"
                           value="${form.realName}" placeholder="请填写中文姓名" required maxlength="16">
                    <%-- 姓名规则提示 --%>
                    <div class="form-text" id="nameHint">需为 2-16 个中文字符</div>
                </div>
                <%-- 手机号：必填且唯一 --%>
                <div class="col-md-7 mb-2">
                    <%-- 手机号标签 --%>
                    <label for="phone" class="form-label">手机号<span class="required">*</span></label>
                    <%-- 手机号输入 --%>
                    <input type="tel" class="form-control" id="phone" name="phone"
                           value="${form.phone}" placeholder="11 位中国大陆手机号" required maxlength="11" inputmode="numeric" autocomplete="tel">
                    <%-- 手机号规则提示 --%>
                    <div class="form-text" id="phoneHint">手机号用于账号联系，一个号码只能注册一次</div>
                </div>
            </div>
            <%-- 身份证号：实名认证必填 --%>
            <div class="mb-2">
                <%-- 身份证标签 --%>
                <label for="idCard" class="form-label">身份证号<span class="required">*</span></label>
                <%-- 身份证输入 --%>
                <input type="text" class="form-control" id="idCard" name="idCard"
                       value="${form.idCard}" placeholder="18 位居民身份证号，最后一位可为 X"
                       required maxlength="18" inputmode="text" autocomplete="off">
                <%-- 校验结果提示 --%>
                <div class="form-text" id="idCardHint">填写后自动校验位数、出生日期与末位校验码</div>
            </div>
            <%-- 密码 --%>
            <div class="mb-2">
                <%-- 密码标签 --%>
                <label for="password" class="form-label">密码<span class="required">*</span></label>
                <%-- 密码输入 --%>
                <input type="password" class="form-control" id="password" name="password"
                       placeholder="6-20 位，需包含字母和数字" required minlength="6" maxlength="20">
                <%-- 密码强度轨道 --%>
                <div class="password-meter" aria-hidden="true"><span id="passwordMeter"></span></div>
                <%-- 强度说明 --%>
                <div class="password-hint" id="passwordHint">密码强度：未输入</div>
            </div>
            <%-- 确认密码 --%>
            <div class="mb-3">
                <%-- 确认密码标签 --%>
                <label for="confirmPassword" class="form-label">确认密码<span class="required">*</span></label>
                <%-- 再次输入密码 --%>
                <input type="password" class="form-control" id="confirmPassword" name="confirmPassword"
                       placeholder="再次输入密码" required minlength="6" maxlength="20">
                <%-- 客户端一致性提示 --%>
                <div class="form-text" id="confirmHint">两次密码需保持一致</div>
            </div>
            <%-- 创建账号按钮 --%>
            <button type="submit" class="btn btn-primary w-100 mt-1">创建账号</button>
        </form>
        <%-- 返回登录 --%>
        <div class="register-login-link">已有账号？<a href="${ctx}/login">返回登录</a></div>
    </section>
</div>
<%-- 本地交互脚本 --%>
<script src="${ctx}/static/js/bootstrap.bundle.min.js"></script>
<%-- 液态玻璃高光跟随 --%>
<script src="${ctx}/static/js/liquid.js"></script>
<%-- 主题开关脚本 --%>
<script src="${ctx}/static/js/theme.js"></script>
<%-- 密码强度与确认校验 --%>
<script src="${ctx}/static/js/register.js"></script>
</body>
</html>
