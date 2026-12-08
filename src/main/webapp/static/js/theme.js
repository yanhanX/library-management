/* 主题切换脚本：浅色 / 深色，选择写入 localStorage，下次打开保持 */
(function () {
    // 严格模式
    'use strict';

    // 本地存储键名，与页面 head 里的预加载脚本保持一致
    var KEY = 'library-theme';
    // 根元素
    var root = document.documentElement;

    // 读取已保存的主题，没有就返回默认浅色
    function current() {
        // 根元素上的属性就是当前生效值
        var t = root.getAttribute('data-theme');
        // 兜底为浅色
        return t === 'dark' ? 'dark' : 'light';
    }

    // 应用主题并持久化
    function apply(theme) {
        // 只允许两个值
        var t = theme === 'dark' ? 'dark' : 'light';
        // 写到根元素，CSS 变量随之切换
        root.setAttribute('data-theme', t);
        // 持久化，忽略隐私模式下的写入异常
        try {
            // 写入本地存储
            window.localStorage.setItem(KEY, t);
        } catch (e) {
            // 隐私模式下可能禁止存储，忽略异常，本次会话仍然生效
        }
        // 同步按钮状态与提示文字
        sync();
    }

    // 同步所有开关按钮的可见状态
    function sync() {
        // 当前主题
        var t = current();
        // 取全部开关
        var list = document.querySelectorAll('.theme-switch');
        // 逐个更新
        for (var i = 0; i < list.length; i++) {
            // 无障碍描述跟着变
            list[i].setAttribute('aria-label', t === 'dark' ? '切换到浅色模式' : '切换到深色模式');
            // 给读屏用的开关状态
            list[i].setAttribute('aria-checked', t === 'dark' ? 'true' : 'false');
            // 普通按钮语义也同步按下状态
            list[i].setAttribute('aria-pressed', t === 'dark' ? 'true' : 'false');
            // 鼠标悬停提示
            list[i].setAttribute('title', t === 'dark' ? '切换到浅色模式' : '切换到深色模式');
        }
    }

    // 切换一次
    function toggle() {
        // 在两种主题间翻转
        apply(current() === 'dark' ? 'light' : 'dark');
    }

    // 绑定点击
    function bind() {
        // 取全部开关
        var list = document.querySelectorAll('.theme-switch');
        // 逐个绑定
        for (var i = 0; i < list.length; i++) {
            // 避免重复绑定
            if (list[i].__themeBound) {
                continue;
            }
            // 标记
            list[i].__themeBound = true;
            // 点击切换
            list[i].addEventListener('click', function (e) {
                // 阻止默认行为，按钮不是提交按钮但也防意外
                e.preventDefault();
                // 执行切换
                toggle();
            });
        }
        // 首次同步文案
        sync();
    }

    // 暴露给页面内联脚本使用
    window.LibraryTheme = {
        // 读取当前主题
        get: current,
        // 设置主题
        set: apply,
        // 切换主题
        toggle: toggle
    };

    // DOM 就绪后绑定
    if (document.readyState === 'loading') {
        // 解析中，等就绪
        document.addEventListener('DOMContentLoaded', bind);
    } else {
        // 已就绪，直接绑定
        bind();
    }
})();
