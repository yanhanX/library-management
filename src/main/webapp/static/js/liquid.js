/* 液态玻璃交互脚本：让高光跟随指针，形成流动的液面反光 */
(function () {
    // 严格模式，避免意外的全局变量
    'use strict';

    // 需要绑定高光的元素：菜单项、按钮、行内操作
    var SELECTOR = '.menu-item, .btn, .op-link';

    // 单个元素绑定指针跟随
    function bind(el) {
        // 避免重复绑定
        if (el.__liquidBound) {
            return;
        }
        // 标记已绑定
        el.__liquidBound = true;
        // 帧请求句柄，用来合并高频事件
        var raf = 0;
        // 当前高光横向位置百分比，默认居中
        var px = 50;
        // 当前高光纵向位置百分比，默认贴顶部
        var py = 0;

        // 把位置写进 CSS 变量
        function apply() {
            // 清空句柄，允许下一帧
            raf = 0;
            // 横向百分比
            el.style.setProperty('--mx', px + '%');
            // 纵向百分比
            el.style.setProperty('--my', py + '%');
        }

        // 指针移动：更新光斑位置
        el.addEventListener('pointermove', function (e) {
            // 元素矩形
            var rect = el.getBoundingClientRect();
            // 尺寸异常时跳过
            if (!rect.width || !rect.height) {
                // 元素不可见，不做计算
                return;
            }
            // 计算横向百分比
            px = ((e.clientX - rect.left) / rect.width) * 100;
            // 计算纵向百分比
            py = ((e.clientY - rect.top) / rect.height) * 100;
            // 合并到下一帧执行，避免高频重排
            if (!raf) {
                // 申请下一帧写入变量
                raf = window.requestAnimationFrame(apply);
            }
        }, { passive: true }); // 监听不阻塞滚动

        // 指针离开：光斑回到中心偏上
        el.addEventListener('pointerleave', function () {
            // 复位横向
            px = 50;
            // 复位纵向
            py = 0;
            // 下一帧把复位后的位置写回变量
            if (!raf) {
                // 申请下一帧写入变量
                raf = window.requestAnimationFrame(apply);
            }
        }, { passive: true }); // 监听不阻塞滚动
    }

    // 扫描页面上的目标元素
    function scan() {
        // 取全部匹配元素
        var list = document.querySelectorAll(SELECTOR);
        // 逐个绑定
        for (var i = 0; i < list.length; i++) {
            bind(list[i]);
        }
    }

    // DOM 就绪后执行
    if (document.readyState === 'loading') {
        // 还在解析，等 DOMContentLoaded
        document.addEventListener('DOMContentLoaded', scan);
    } else {
        // 已经就绪，直接执行
        scan();
    }
})();
