/* 借书表单交互：图书下拉搜索过滤 */
(function () {
    // 严格模式
    'use strict';

    // DOM 就绪后初始化
    function ready() {
        // 图书搜索框
        var search = document.getElementById('bookSearch');
        // 图书下拉
        var book = document.getElementById('bookId');
        // 命中数量提示
        var hint = document.getElementById('bookSearchHint');

        // 缺少元素时不绑定
        if (!search || !book) {
            return;
        }

        // 记住可借图书总数
        var total = book.options.length - 1;

        // 过滤函数
        function filterBooks() {
            // 搜索词去空格并转小写
            var term = (search.value || '').trim().toLowerCase();
            // 命中数量
            var shown = 0;
            // 从第二项开始遍历，第一项是“请选择图书”
            for (var i = 1; i < book.options.length; i++) {
                // 当前选项
                var opt = book.options[i];
                // 选项文本
                var text = (opt.textContent || '').toLowerCase();
                // 是否匹配
                var match = !term || text.indexOf(term) >= 0;
                // 隐藏不匹配项并禁用，避免被选中
                opt.hidden = !match;
                opt.disabled = !match;
                // 统计命中
                if (match) {
                    shown++;
                }
            }
            // 当前选中项被过滤掉时清空选择
            if (book.selectedIndex > 0 && book.options[book.selectedIndex].hidden) {
                book.selectedIndex = 0;
            }
            // 更新提示文字
            if (hint) {
                hint.textContent = term
                    ? '搜索到 ' + shown + ' 本可借图书'
                    : '共 ' + total + ' 本可借图书';
            }
        }

        // 输入即过滤
        search.addEventListener('input', filterBooks);
        // 初始化一次
        filterBooks();
    }

    // 根据文档状态初始化
    if (document.readyState === 'loading') {
        // 解析中，等就绪
        document.addEventListener('DOMContentLoaded', ready);
    } else {
        // 已就绪，直接执行
        ready();
    }
})();
