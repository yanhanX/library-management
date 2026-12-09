/* 液态玻璃下拉：把原生 select 增强成玻璃面板，原生控件继续负责表单提交 */
(function () {
    // 严格模式
    'use strict';

    // 已增强标记，避免重复处理
    var MARK = 'data-glass';

    // 创建单个下拉的玻璃外壳
    function enhance(select) {
        // 已处理或无选项时跳过
        if (!select || select.getAttribute(MARK) === '1' || select.multiple) {
            return;
        }
        // 打标记
        select.setAttribute(MARK, '1');

        // 外层容器
        var wrap = document.createElement('div');
        // 容器类名
        wrap.className = 'gsel';
        // 继承原下拉的行内宽度，没有则铺满父级
        wrap.style.width = select.style.width || '100%';

        // 原生下拉加类，保持可提交、可被脚本读写
        select.classList.add('gsel-native');
        // 去掉原行内宽度，交给容器控制
        select.style.width = '100%';

        // 触发按钮
        var btn = document.createElement('button');
        // 按钮类型为普通按钮，避免触发表单提交
        btn.type = 'button';
        // 按钮类名
        btn.className = 'gsel-btn';
        // 无障碍属性
        btn.setAttribute('aria-haspopup', 'listbox');
        // 默认收起状态
        btn.setAttribute('aria-expanded', 'false');

        // 按钮文字区
        var label = document.createElement('span');
        // 文字区类名
        label.className = 'gsel-label';
        // 箭头
        var caret = document.createElement('i');
        // 箭头类名
        caret.className = 'gsel-caret';
        // 箭头字符
        caret.textContent = '⌄';
        // 组装按钮
        btn.appendChild(label);
        // 追加箭头
        btn.appendChild(caret);

        // 面板
        var panel = document.createElement('div');
        // 面板类名
        panel.className = 'gsel-panel';
        // 面板语义
        panel.setAttribute('role', 'listbox');

        // 把原生下拉移入容器
        select.parentNode.insertBefore(wrap, select);
        // 容器接收原生下拉
        wrap.appendChild(select);
        // 容器追加按钮
        wrap.appendChild(btn);
        // 容器追加面板
        wrap.appendChild(panel);

        // 刷新按钮显示文字
        function syncLabel() {
            // 当前选中项
            var opt = select.options[select.selectedIndex];
            // 有值时显示文字，否则显示占位
            label.textContent = opt && opt.value ? opt.textContent.trim() : (opt ? opt.textContent.trim() : '');
            // 空值加占位样式
            label.classList.toggle('is-placeholder', !opt || !opt.value);
        }

        // 重建面板选项，读取最新的隐藏与禁用状态
        function buildPanel() {
            // 清空旧节点
            panel.innerHTML = '';
            // 遍历全部选项
            for (var i = 0; i < select.options.length; i++) {
                // 当前选项
                var opt = select.options[i];
                // 跳过被外部过滤掉的选项
                if (opt.hidden) {
                    continue;
                }
                // 选项节点
                var item = document.createElement('div');
                // 选项类名
                item.className = 'gsel-opt';
                // 语义
                item.setAttribute('role', 'option');
                // 记录索引
                item.setAttribute('data-index', String(i));
                // 选项文字
                item.textContent = opt.textContent.trim();
                // 选中态
                if (i === select.selectedIndex) {
                    item.classList.add('is-selected');
                    // 无障碍选中标记
                    item.setAttribute('aria-selected', 'true');
                }
                // 禁用态
                if (opt.disabled) {
                    item.classList.add('is-disabled');
                }
                // 点击选中
                item.addEventListener('mousedown', function (e) {
                    // 阻止按钮失焦
                    e.preventDefault();
                    // 取索引
                    var idx = Number(this.getAttribute('data-index'));
                    // 写入原生下拉
                    select.selectedIndex = idx;
                    // 通知外部逻辑
                    select.dispatchEvent(new Event('change', { bubbles: true }));
                    // 刷新文字
                    syncLabel();
                    // 收起面板
                    close();
                    // 焦点回到按钮
                    btn.focus();
                });
                // 追加选项
                panel.appendChild(item);
            }
        }

        // 打开面板
        function open() {
            // 关闭其他已打开的下拉
            document.querySelectorAll('.gsel.is-open').forEach(function (other) {
                // 跳过自己
                if (other !== wrap) {
                    // 移除打开态
                    other.classList.remove('is-open');
                }
            });
            // 重建选项
            buildPanel();
            // 加打开态
            wrap.classList.add('is-open');
            // 展开状态
            btn.setAttribute('aria-expanded', 'true');
        }

        // 收起面板
        function close() {
            // 移除打开态
            wrap.classList.remove('is-open');
            // 收起状态
            btn.setAttribute('aria-expanded', 'false');
        }

        // 切换面板
        function toggle() {
            // 已打开则收起，否则打开
            if (wrap.classList.contains('is-open')) {
                // 收起
                close();
            } else {
                // 打开
                open();
            }
        }

        // 点击按钮切换
        btn.addEventListener('click', toggle);

        // 键盘操作
        btn.addEventListener('keydown', function (e) {
            // 当前索引
            var idx = select.selectedIndex;
            // 向下移动
            if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
                // 阻止页面滚动
                e.preventDefault();
                // 还没打开时先打开
                if (!wrap.classList.contains('is-open')) {
                    // 打开面板
                    open();
                    // 结束本次处理
                    return;
                }
                // 计算下一个索引
                var next = e.key === 'ArrowDown' ? Math.min(idx + 1, select.options.length - 1)
                    : Math.max(idx - 1, 0);
                // 跳过被过滤的选项
                while (next > 0 && next < select.options.length && select.options[next].hidden) {
                    // 继续移动
                    next += e.key === 'ArrowDown' ? 1 : -1;
                }
                // 写入选中项
                select.selectedIndex = next;
                // 通知外部
                select.dispatchEvent(new Event('change', { bubbles: true }));
                // 刷新文字
                syncLabel();
                // 重建高亮
                buildPanel();
            } else if (e.key === 'Enter' || e.key === ' ') {
                // 回车或空格打开
                e.preventDefault();
                // 打开面板
                open();
            } else if (e.key === 'Escape') {
                // 退出键收起
                close();
            }
        });

        // 原生下拉变化时同步文字
        select.addEventListener('change', syncLabel);

        // 面板内部滚轮只滚选项，不触发页面滚动关闭
        panel.addEventListener('wheel', function (e) {
            // 阻止冒泡，避免被 window 的 scroll 监听误判
            e.stopPropagation();
        }, { passive: true });

        // 点击外部收起
        document.addEventListener('mousedown', function (e) {
            // 点在容器外才收起
            if (!wrap.contains(e.target)) {
                // 收起
                close();
            }
        });

        // 页面滚动时收起，避免面板错位；面板内部滚动不关闭，否则选项滚不动
        window.addEventListener('scroll', function (e) {
            // 事件目标在面板或容器内部时，说明是在滚选项，保持打开
            if (wrap.contains(e.target)) {
                return;
            }
            // 页面或其它区域滚动才收起
            close();
        }, true);

        // 初始化文字
        syncLabel();
    }

    // 批量增强
    function scan(root) {
        // 遍历匹配的下拉
        (root || document).querySelectorAll('select.form-select').forEach(enhance);
    }

    // DOM 就绪后执行
    function ready() {
        // 首次扫描
        scan(document);
        // 监听动态插入的下拉
        var observer = new MutationObserver(function (list) {
            // 逐个变更检查
            list.forEach(function (m) {
                // 新节点里找下拉
                m.addedNodes.forEach(function (n) {
                    // 元素节点才处理
                    if (n.nodeType === 1) {
                        // 自身是下拉时增强
                        if (n.matches && n.matches('select.form-select')) {
                            enhance(n);
                        }
                        // 子孙下拉一并增强
                        if (n.querySelectorAll) {
                            scan(n);
                        }
                    }
                });
            });
        });
        // 监听整页结构变化
        observer.observe(document.body, { childList: true, subtree: true });
    }

    // 对外暴露刷新方法，供外部过滤逻辑调用
    window.GlassSelect = {
        refresh: function (select) {
            // 触发一次变化，按钮文字跟着更新
            if (select) {
                select.dispatchEvent(new Event('change', { bubbles: true }));
            }
        },
        scan: scan
    };

    // 根据文档状态启动
    if (document.readyState === 'loading') {
        // 解析中，等就绪
        document.addEventListener('DOMContentLoaded', ready);
    } else {
        // 已就绪，直接启动
        ready();
    }
})();
