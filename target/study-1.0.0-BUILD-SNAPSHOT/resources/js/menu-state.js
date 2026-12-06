(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', function () {
        var sidebar = document.querySelector('.global-sidebar');
        var toggle = document.querySelector('.global-sidebar__toggle');
        if (!sidebar || !toggle) return;

        var collapsed = false;

        function setCollapsed(value) {
            collapsed = value;
            document.body.classList.toggle('sidebar-collapsed', collapsed);
            toggle.setAttribute('aria-expanded', String(!collapsed));
            toggle.setAttribute('aria-label', collapsed ? '메뉴 펼치기' : '메뉴 접기');
            toggle.title = collapsed ? '메뉴 펼치기' : '메뉴 접기';
        }

        setCollapsed(collapsed);
        toggle.addEventListener('click', function () {
            setCollapsed(!collapsed);
        });
    });
}());
