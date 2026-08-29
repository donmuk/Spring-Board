(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', function () {
        var menu = document.querySelector('.global-sidebar .tree-menu');
        if (!menu) return;

        var active = menu.querySelector('a.is-active');
        var storageKey = 'springBoard.activeMenu';

        if (active) {
            sessionStorage.setItem(storageKey, active.getAttribute('href'));
        } else {
            var savedHref = sessionStorage.getItem(storageKey);
            if (savedHref) {
                var saved = Array.prototype.find.call(menu.querySelectorAll('a'), function (link) {
                    return link.getAttribute('href') === savedHref;
                });
                if (saved) {
                    menu.querySelectorAll('a.is-active').forEach(function (link) {
                        link.classList.remove('is-active');
                        link.removeAttribute('aria-current');
                    });
                    saved.classList.add('is-active');
                    saved.setAttribute('aria-current', 'page');
                    active = saved;
                }
            }
        }

        if (active) {
            var group = active.closest('details');
            if (group) group.open = true;
        }

        menu.querySelectorAll('a').forEach(function (link) {
            link.addEventListener('click', function () {
                if (link.getAttribute('href').indexOf('/logout') === -1) {
                    sessionStorage.setItem(storageKey, link.getAttribute('href'));
                } else {
                    sessionStorage.removeItem(storageKey);
                }
            });
        });
    });
}());
