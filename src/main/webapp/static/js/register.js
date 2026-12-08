/* 注册页增强：中文姓名、身份证校验、密码强度与确认一致性 */
(function () {
    // 严格模式
    'use strict';

    // 身份证前 17 位权重
    var WEIGHTS = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2];
    // 模 11 校验码表
    var CHECK_CODES = ['1', '0', 'X', '9', '8', '7', '6', '5', '4', '3', '2'];

    // 校验身份证号并返回结构化结果
    function checkIdCard(raw) {
        // 统一大写并去空格
        var id = (raw || '').replace(/\s/g, '').toUpperCase();
        // 长度不足时视为未输完
        if (id.length < 18) {
            // 返回未完成状态
            return {ok: false, done: false, msg: '还差 ' + (18 - id.length) + ' 位'};
        }
        // 格式必须为 17 位数字加数字或 X
        if (!/^[0-9]{17}[0-9X]$/.test(id)) {
            // 格式错误
            return {ok: false, done: true, msg: '格式应为 18 位，前 17 位数字，末位数字或 X'};
        }
        // 出生日期片段
        var y = parseInt(id.substr(6, 4), 10);
        var m = parseInt(id.substr(10, 2), 10);
        // 提取身份证日期中的日
        var d = parseInt(id.substr(12, 2), 10);
        // 构造日期用于校验真实存在
        var dt = new Date(y, m - 1, d);
        // 年月日必须完全对应，且年份合理
        if (dt.getFullYear() !== y || dt.getMonth() !== m - 1 || dt.getDate() !== d || y < 1900 || dt > new Date()) {
            // 日期无效
            return {ok: false, done: true, msg: '第 7-14 位出生日期不合法'};
        }
        // 加权求和
        var sum = 0;
        // 逐位累加
        for (var i = 0; i < 17; i++) {
            // 数字乘权重
            sum += parseInt(id.charAt(i), 10) * WEIGHTS[i];
        }
        // 期望校验码
        var expect = CHECK_CODES[sum % 11];
        // 比较末位
        if (expect !== id.charAt(17)) {
            // 校验位不匹配
            return {ok: false, done: true, msg: '末位校验码应为 ' + expect + '，请核对'};
        }
        // 顺序码奇偶决定性别
        var gender = parseInt(id.charAt(16), 10) % 2 === 1 ? '男' : '女';
        // 返回成功与解析信息
        return {ok: true, done: true, msg: '校验通过 · ' + y + '年' + m + '月' + d + '日 · ' + gender};
    }

    // DOM 就绪后绑定
    function ready() {
        // 姓名输入
        var realName = document.getElementById('realName');
        // 姓名提示
        var nameHint = document.getElementById('nameHint');
        // 身份证输入
        var idCard = document.getElementById('idCard');
        // 身份证提示
        var idCardHint = document.getElementById('idCardHint');
        // 手机号输入
        var phone = document.getElementById('phone');
        // 手机号提示
        var phoneHint = document.getElementById('phoneHint');
        // 密码输入
        var password = document.getElementById('password');
        // 确认密码
        var confirm = document.getElementById('confirmPassword');
        // 强度条
        var meter = document.getElementById('passwordMeter');
        // 强度文字
        var hint = document.getElementById('passwordHint');
        // 确认提示
        var confirmHint = document.getElementById('confirmHint');
        // 表单
        var form = document.getElementById('registerForm');

        // 任一元素缺失时退出
        if (!realName || !idCard || !phone || !password || !confirm || !meter || !hint || !confirmHint || !form) {
            // 无需绑定
            return;
        }

        // 中文姓名实时提示
        function updateName() {
            // 原始值去空格
            var v = (realName.value || '').trim();
            // 空值时恢复默认
            if (!v) {
                // 默认提示
                nameHint.textContent = '需为 2-16 个中文字符';
                // 默认颜色
                nameHint.className = 'form-text';
                // 返回
                return;
            }
            // 中文姓名正则，允许间隔号
            var ok = /^[\u4e00-\u9fa5·]{2,16}$/.test(v);
            // 按结果提示
            nameHint.textContent = ok ? '姓名格式正确' : '请填写 2-16 个中文字符，可包含间隔号“·”';
            // 设置颜色
            nameHint.className = ok ? 'form-text match-ok' : 'form-text match-error';
        }

        // 身份证实时提示
        function updateIdCard() {
            // 校验结果
            var r = checkIdCard(idCard.value);
            // 空值时恢复默认
            if (!idCard.value) {
                // 默认提示
                idCardHint.textContent = '填写后自动校验位数、出生日期与末位校验码';
                // 默认颜色
                idCardHint.className = 'form-text';
                // 返回
                return;
            }
            // 显示结果文字
            idCardHint.textContent = r.msg;
            // 通过为绿色，未完成中性，错误红色
            idCardHint.className = 'form-text ' + (r.ok ? 'match-ok' : (r.done ? 'match-error' : ''));
        }

        // 手机号实时提示
        function updatePhone() {
            // 去空格
            var v = (phone.value || '').replace(/\s/g, '');
            // 空值时恢复默认
            if (!v) {
                // 默认提示
                phoneHint.textContent = '手机号用于账号联系，一个号码只能注册一次';
                // 默认样式
                phoneHint.className = 'form-text';
                // 返回
                return;
            }
            // 11 位中国大陆手机号
            if (/^1[3-9]\d{9}$/.test(v)) {
                // 通过提示
                phoneHint.textContent = '手机号格式正确';
                // 绿色
                phoneHint.className = 'form-text match-ok';
            } else {
                // 未输完时的提示
                phoneHint.textContent = v.length < 11 ? '还需输入 ' + (11 - v.length) + ' 位数字' : '手机号格式不正确，需为 11 位';
                // 红色或中性
                phoneHint.className = v.length < 11 ? 'form-text' : 'form-text match-error';
            }
        }

        // 密码强度评分与进度条
        function updateStrength() {
            // 当前密码值
            var value = password.value || '';
            // 评分
            var score = 0;
            // 长度达标
            if (value.length >= 6) { score++; }
            // 字母加数字
            if (/[A-Za-z]/.test(value) && /\d/.test(value)) { score++; }
            // 长度达到 10 位
            if (value.length >= 10) { score++; }
            // 含特殊字符
            if (/[^A-Za-z0-9]/.test(value)) { score++; }
            // 封顶
            if (score > 4) { score = 4; }
            // 更新宽度
            meter.style.width = (score * 25) + '%';
            // 清空类
            meter.className = '';
            // 空密码
            if (!value.length) {
                // 默认文字
                hint.textContent = '密码强度：未输入';
                // 返回
                return;
            }
            // 分级显示
            if (score <= 1) {
                // 弱
                meter.classList.add('weak');
                // 文字
                hint.textContent = '密码强度：较弱';
            } else if (score <= 2) {
                // 中
                meter.classList.add('medium');
                // 文字
                hint.textContent = '密码强度：一般';
            } else {
                // 强
                meter.classList.add('strong');
                // 文字
                hint.textContent = '密码强度：较强';
            }
        }

        // 确认密码一致性
        function updateConfirm() {
            // 空值时默认
            if (!confirm.value) {
                // 提示
                confirmHint.textContent = '两次密码需保持一致';
                // 样式
                confirmHint.className = 'form-text';
                // 返回
                return true;
            }
            // 比较
            var matched = password.value === confirm.value;
            // 提示
            confirmHint.textContent = matched ? '两次密码一致' : '两次输入的密码不一致';
            // 样式
            confirmHint.className = matched ? 'form-text match-ok' : 'form-text match-error';
            // 返回
            return matched;
        }

        // 姓名输入时校验中文姓名
        realName.addEventListener('input', updateName);
        // 身份证输入时校验号码
        idCard.addEventListener('input', updateIdCard);
        // 手机号输入时校验格式
        phone.addEventListener('input', updatePhone);
        // 密码输入时同时刷新强度与一致性
        password.addEventListener('input', function () {
            // 刷新密码强度
            updateStrength();
            // 刷新两次密码一致性
            updateConfirm();
        });
        // 确认密码输入时校验一致性
        confirm.addEventListener('input', updateConfirm);

        // 提交前做一次客户端拦截，服务端仍会重复校验
        form.addEventListener('submit', function (event) {
            // 姓名是否合法
            var nameOk = /^[\u4e00-\u9fa5·]{2,16}$/.test((realName.value || '').trim());
            // 身份证是否合法
            var idOk = checkIdCard(idCard.value).ok;
            // 手机号是否合法
            var phoneOk = /^1[3-9]\d{9}$/.test((phone.value || '').replace(/\s/g, ''));
            // 密码是否一致
            var pwdOk = updateConfirm();
            // 任一不通过则阻止提交并聚焦第一个问题字段
            if (!nameOk) {
                // 阻止提交
                event.preventDefault();
                // 聚焦姓名
                realName.focus();
                // 结束
                return;
            }
            // 身份证不合法
            if (!idOk) {
                // 阻止提交
                event.preventDefault();
                // 聚焦身份证
                idCard.focus();
                // 结束
                return;
            }
            // 手机号不合法
            if (!phoneOk) {
                // 阻止提交
                event.preventDefault();
                // 聚焦手机号
                phone.focus();
                // 结束
                return;
            }
            // 密码不一致
            if (!pwdOk) {
                // 阻止提交
                event.preventDefault();
                // 聚焦确认密码
                confirm.focus();
            }
        });
    }

    // 就绪后初始化
    if (document.readyState === 'loading') {
        // 等待解析完成
        document.addEventListener('DOMContentLoaded', ready);
    } else {
        // 直接执行
        ready();
    }
})();
