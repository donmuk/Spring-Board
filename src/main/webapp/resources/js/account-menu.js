(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', function () {
        var trigger = document.querySelector('.global-header__user');
        var menu = document.getElementById('global-account-menu');
        if (!trigger || !menu) return;

        function setOpen(open) {
            trigger.setAttribute('aria-expanded', String(open));
            menu.hidden = !open;
        }

        trigger.addEventListener('click', function () {
            setOpen(menu.hidden);
        });

        menu.addEventListener('click', function (event) { if (event.target.closest('a')) setOpen(false); });

        document.addEventListener('click', function (event) {
            if (!menu.hidden && !menu.contains(event.target) && !trigger.contains(event.target)) {
                setOpen(false);
            }
        });

        document.addEventListener('keydown', function (event) {
            if (event.key === 'Escape' && !menu.hidden) {
                setOpen(false);
                trigger.focus();
            }
        });
    });
}());
