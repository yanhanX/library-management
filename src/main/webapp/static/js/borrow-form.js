/* 借书表单交互：读者搜索与档案自动展示、图书下拉搜索过滤 */
(function () {
    // 严格模式
    'use strict';

    // 通用过滤：按输入词隐藏不匹配选项
    function bindFilter(input, select, hint, totalText, hitText) {
        // 缺少元素时不绑定
        if (!input || !select) {
            return;
        }
        // 记住可选项总数，第一项是占位
        var total = select.options.length - 1;
        // 过滤函数
        function run() {
            // 搜索词去空格并转小写
            var term = (input.value || '').trim().toLowerCase();
            // 命中数量
            var shown = 0;
            // 从第二项开始遍历
            for (var i = 1; i < select.options.length; i++) {
                // 当前选项
                var opt = select.options[i];
                // 是否匹配
                var match = !term || (opt.textContent || '').toLowerCase().indexOf(term) >= 0;
                // 隐藏不匹配项并禁用
                opt.hidden = !match;
                opt.disabled = !match;
                // 统计命中
                if (match) {
                    shown++;
                }
            }
            // 当前选中项被过滤掉时清空
            if (select.selectedIndex > 0 && select.options[select.selectedIndex].hidden) {
                select.selectedIndex = 0;
                // 通知外部刷新档案
                select.dispatchEvent(new Event('change'));
            }
            // 更新提示
            if (hint) {
                hint.textContent = term ? hitText + shown : totalText + total;
            }
        }
        // 输入即过滤
        input.addEventListener('input', run);
        // 初始化一次
        run();
    }

    // DOM 就绪后初始化
    function ready() {
        // 读者下拉
        var reader = document.getElementById('readerId');
        // 读者信息卡片
        var info = document.getElementById('readerInfo');

        // 有读者下拉和信息卡片时才绑定
        if (reader && info) {
            // 切换读者时刷新档案
            function showReader() {
                // 当前选中的 option
                var opt = reader.options[reader.selectedIndex];
                // 没选中读者时隐藏卡片
                if (!opt || !opt.value) {
                    info.classList.add('d-none');
                    return;
                }
                // 依次写入证号、姓名、类型、手机号、在借额度
                document.getElementById('riNo').textContent = opt.getAttribute('data-no') || '';
                document.getElementById('riName').textContent = opt.getAttribute('data-name') || '';
                document.getElementById('riType').textContent = opt.getAttribute('data-type') || '';
                document.getElementById('riPhone').textContent = opt.getAttribute('data-phone') || '';
                document.getElementById('riBorrowing').textContent =
                    (opt.getAttribute('data-borrowing') || '0') + ' / ' + (opt.getAttribute('data-max') || '0');
                // 显示卡片
                info.classList.remove('d-none');
            }
            // 绑定切换与初始化
            reader.addEventListener('change', showReader);
            // 初始化一次
            showReader();
            // 读者搜索
            bindFilter(document.getElementById('readerSearch'), reader, null, '', '');
        }

        // 图书搜索，带命中数量提示
        bindFilter(document.getElementById('bookSearch'), document.getElementById('bookId'),
            document.getElementById('bookSearchHint'), '共 ', '搜索到 ');
        // 编号提示后缀
        var hint = document.getElementById('bookSearchHint');
        // 追加单位文字
        if (hint && hint.textContent.indexOf('本可借图书') < 0) {
            // 记录原始数量
            var count = hint.textContent.replace(/\D/g, '');
            // 重写为完整文案
            hint.textContent = '共 ' + count + ' 本可借图书';
        }
    }

    // 根据文档状态初始化
    if (document.readyState === 'loading') {
        // 解析中，等就绪
        document.addEventListener('DOMContentLoaded', ready);
    } else {
        // 已就绪，直接执行
        ready();
    }

    // 过滤后统一补单位文字
    document.addEventListener('input', function () {
        // 定位提示元素
        var hint = document.getElementById('bookSearchHint');
        // 元素存在才处理
        if (hint && hint.textContent.indexOf('本可借图书') < 0) {
            // 补上单位
            hint.textContent = hint.textContent + ' 本可借图书';
        }
    });
})();
