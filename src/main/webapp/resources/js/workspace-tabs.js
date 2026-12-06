(function () {
    'use strict';
    var config = document.getElementById('workspace-config');
    if (!config) return;
    var context = config.dataset.context, policy = window.WorkspaceTabPolicy;
    var origin = window.location.origin;
    if (window.parent !== window) {
        document.documentElement.classList.add('workspace-embedded');
        document.addEventListener('click', function (event) {
            var link = event.target.closest('a[href]');
            if (!link || event.defaultPrevented || event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey || link.target || link.hasAttribute('download')) return;
            var url = new URL(link.href, window.location.href);
            if (url.origin !== origin) return;
            if (url.pathname === context + '/member/logout') { event.preventDefault(); window.top.location.href = link.href; return; }
            var next = policy.page(url.href, context, origin);
            // Pagination and query changes belong to the existing page.
            if (next && (url.pathname !== window.location.pathname || (next.key.indexOf('?') !== -1 && url.search !== window.location.search))) {
                event.preventDefault(); window.parent.postMessage({type:'workspace:open', url:next.url}, origin);
            }
        });
        return;
    }
    var route = policy.page(window.location.href, context, origin);
    if (route && route.key !== 'home') {
        window.location.replace(context + '/?workspace=' + encodeURIComponent(route.url));
        return;
    }
    document.addEventListener('DOMContentLoaded', function () {
        var main = document.querySelector('main');
        if (!main) return;
        document.body.classList.add('workspace-host');
        var shell = document.createElement('section'); shell.className = 'tab-workspace';
        shell.setAttribute('aria-label','작업 화면');
        var header = document.createElement('div'); header.className = 'workspace-tab-header';
        var tablist = document.createElement('div'); tablist.className = 'workspace-tab-list'; tablist.setAttribute('role','tablist'); tablist.setAttribute('aria-label','열린 화면');
        var count = document.createElement('span'); count.className = 'workspace-tab-count';
        header.appendChild(tablist); header.appendChild(count);
        var closeAll = document.createElement('button'); closeAll.type = 'button'; closeAll.className = 'button button--small workspace-close-all'; closeAll.textContent = '탭 전체 닫기';
        closeAll.addEventListener('click',function () { showDashboard(true); }); header.appendChild(closeAll);
        var notice = document.createElement('p'); notice.className = 'workspace-tab-notice'; notice.setAttribute('role','alert'); notice.hidden = true;
        var panels = document.createElement('div'); panels.className = 'workspace-tab-panels';
        shell.appendChild(header); shell.appendChild(notice); shell.appendChild(panels);
        main.parentNode.insertBefore(shell, main);
        var home = document.createElement('div'); home.className = 'workspace-tab-panel workspace-home-panel';
        home.appendChild(main); panels.appendChild(home);
        var tabs = [], active = null, serial = 0;
        var storageKey = 'spring-board.workspace.v1:' + context + ':' + config.dataset.user;
        function save() {
            try { sessionStorage.setItem(storageKey, JSON.stringify({tabs:tabs.map(function (t) { return {url:t.url}; }), active:active})); } catch (error) { /* unavailable storage still permits live tabs */ }
        }
        function menuState(tab) {
            document.querySelectorAll('[data-workspace-menu]').forEach(function (link) {
                var p = policy.page(link.href, context, origin);
                var selected = p && (p.key === tab.key || (p.key === '/board/list' && tab.key.indexOf('/board/') === 0) || (p.key === '/chords' && tab.key.indexOf('/chords/view') === 0));
                link.classList.toggle('is-active', !!selected);
                if (selected) link.setAttribute('aria-current','page'); else link.removeAttribute('aria-current');
            });
        }
        function showDashboard(focus) {
            tabs.forEach(function (tab) { tab.tab.remove(); tab.panel.remove(); });
            tabs = []; active = null;
            home.hidden = false; header.hidden = true; notice.hidden = true;
            count.textContent = '0 / ' + policy.limit;
            menuState({key:'home'});
            window.history.replaceState(null,'',context + '/');
            save();
            if (focus) {
                var heading = main.querySelector('h1');
                if (heading) { heading.tabIndex = -1; heading.focus(); }
            }
        }
        function activate(tab, focus) {
            active = tab.key;
            home.hidden = true; header.hidden = false;
            window.history.replaceState(null,'',context + '/?workspace=' + encodeURIComponent(tab.url));
            tabs.forEach(function (item) {
                var selected = item === tab;
                item.panel.hidden = !selected; item.button.setAttribute('aria-selected', String(selected));
                item.button.tabIndex = selected ? 0 : -1; item.tab.classList.toggle('is-active', selected);
            });
            menuState(tab); notice.hidden = true;
            tab.button.scrollIntoView({block:'nearest', inline:'nearest'});
            if (focus) tab.button.focus();
            save();
        }
        function close(tab) {
            if (tabs.length === 1) { showDashboard(true); return; }
            var index = tabs.indexOf(tab), selected = active === tab.key;
            tabs.splice(index,1); tab.tab.remove(); tab.panel.remove();
            count.textContent = tabs.length + ' / ' + policy.limit;
            if (selected) activate(tabs[Math.min(index, tabs.length - 1)], true);
            else save();
        }
        function open(raw, focus) {
            var next = policy.page(raw, context, origin), action = policy.decision(tabs, next);
            if (action === 'invalid') return;
            if (action === 'dashboard') { showDashboard(focus); return; }
            if (action === 'activate') { activate(tabs.filter(function (t) { return t.key === next.key; })[0], focus); return; }
            if (action === 'limit') {
                notice.textContent = '탭은 최대 10개까지 열 수 있습니다. 사용하지 않는 탭을 닫은 후 다시 열어 주세요.'; notice.hidden = false; return;
            }
            document.querySelectorAll('[data-workspace-menu]').forEach(function(link) {
                var menu = policy.page(link.href,context,origin);
                if (menu && menu.key === next.key && link.dataset.menuTitle) next.title = link.dataset.menuTitle;
            });
            var tab = next, id = 'workspace-tab-' + (++serial);
            tab.tab = document.createElement('div'); tab.tab.className = 'workspace-tab'; tab.tab.setAttribute('role','presentation');
            tab.button = document.createElement('button'); tab.button.type = 'button'; tab.button.textContent = tab.title;
            tab.button.setAttribute('role','tab'); tab.button.id = id; tab.button.setAttribute('aria-controls',id + '-panel');
            tab.button.addEventListener('click',function () { activate(tab, true); });
            tab.button.addEventListener('keydown',function (event) {
                var index = tabs.indexOf(tab), target;
                if (event.key === 'ArrowRight') target = tabs[(index + 1) % tabs.length];
                if (event.key === 'ArrowLeft') target = tabs[(index + tabs.length - 1) % tabs.length];
                if (event.key === 'Home') target = tabs[0];
                if (event.key === 'End') target = tabs[tabs.length - 1];
                if (event.key === 'Delete') { event.preventDefault(); close(tab); return; }
                if (target) { event.preventDefault(); activate(target,true); }
            });
            var closeButton = document.createElement('button'); closeButton.type = 'button'; closeButton.className = 'workspace-tab-close';
            closeButton.textContent = '×'; closeButton.setAttribute('aria-label',tab.title + ' 탭 닫기');
            closeButton.addEventListener('click',function () { close(tab); });
            tab.tab.appendChild(tab.button); tab.tab.appendChild(closeButton); tablist.appendChild(tab.tab);
            {
                tab.panel = document.createElement('div'); tab.panel.className = 'workspace-tab-panel';
                var frame = document.createElement('iframe'); frame.title = tab.title; frame.src = tab.url; frame.className = 'workspace-tab-frame';
                frame.addEventListener('load',function () {
                    if (tabs.indexOf(tab) === -1) return;
                    try {
                        var location = frame.contentWindow.location;
                        if (location.origin !== origin) return;
                        if (location.pathname === context + '/' && !frame.contentDocument.getElementById('workspace-config')) {
                            try { sessionStorage.removeItem(storageKey); } catch (error) {}
                            window.location.href = context + '/'; return;
                        }
                        var current = policy.page(location.href, context, origin);
                        if (current && current.key === 'home') { showDashboard(false); return; }
                        if (current) {
                            if (current.key.indexOf('/workspace/menu/') === 0) {
                                var heading = frame.contentDocument.querySelector('main h1');
                                if (heading) { tab.title = heading.textContent; tab.button.textContent = tab.title; frame.title = tab.title; closeButton.setAttribute('aria-label',tab.title + ' 탭 닫기'); }
                            }
                            tab.url = current.url;
                            if (active === tab.key) window.history.replaceState(null,'',context + '/?workspace=' + encodeURIComponent(tab.url));
                            save();
                        }
                    } catch (error) { /* retain a usable tab when a request fails */ }
                });
                tab.frame = frame; tab.panel.appendChild(frame); panels.appendChild(tab.panel);
            }
            tab.panel.id = id + '-panel'; tab.panel.setAttribute('role','tabpanel'); tab.panel.setAttribute('aria-labelledby',id);
            tabs.push(tab); count.textContent = tabs.length + ' / ' + policy.limit;
            activate(tab, focus);
        }
        var requested = new URLSearchParams(window.location.search).get('workspace');
        var requestedPage = requested && policy.page(requested,context,origin);
        if (requestedPage && requestedPage.key !== 'home') {
            var saved = null;
            try { saved = JSON.parse(sessionStorage.getItem(storageKey)); } catch (error) {}
            if (saved && Array.isArray(saved.tabs)) {
                saved.tabs.filter(function (item) {
                    var page = item && typeof item.url === 'string' && policy.page(item.url,context,origin);
                    return page && page.key !== 'home';
                }).slice(0,policy.limit).forEach(function (item) { open(item.url,false); });
            }
            open(requestedPage.url,false);
            if (!tabs.length) showDashboard(false);
        } else showDashboard(false);
        document.addEventListener('click',function (event) {
            var link = event.target.closest('a[href]');
            if (!link || event.defaultPrevented || event.button !== 0 || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey || link.target || link.hasAttribute('download')) return;
            var next = policy.page(link.href,context,origin);
            if (next) { event.preventDefault(); open(next.url,true); }
            else if (new URL(link.href).pathname === context + '/member/logout') {
                try { sessionStorage.removeItem(storageKey); } catch (error) {}
            }
        });
        window.addEventListener('message',function (event) {
            if (event.origin !== origin || !event.data) return;
            if (event.data.type === 'workspace:navigation-changed') {
                if (tabs.some(function(tab){return tab.frame && tab.frame.contentWindow === event.source;})) notice.textContent='메뉴·권한 변경 사항은 다음 조회에 적용됩니다. 좌측 메뉴 갱신은 새로고침해 주세요.';
                return;
            }
            if (event.data.type === 'workspace:chords-changed') {
                if (!tabs.some(function(tab) { return tab.frame && tab.frame.contentWindow === event.source; })) return;
                tabs.forEach(function(tab) { if (tab.frame && tab.frame.contentWindow !== event.source) tab.frame.contentWindow.postMessage({type:'chords:refresh'},origin); }); return;
            }
            if (event.data.type !== 'workspace:open') return;
            if (!tabs.some(function (tab) { return tab.frame && tab.frame.contentWindow === event.source; })) return;
            if (typeof event.data.url === 'string') open(event.data.url,true);
        });
    });
}());
