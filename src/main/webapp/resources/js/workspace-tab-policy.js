(function (root, factory) {
    'use strict';
    if (typeof module === 'object' && module.exports) module.exports = factory();
    else root.WorkspaceTabPolicy = factory();
}(typeof window === 'undefined' ? this : window, function () {
    'use strict';
    var limit = 10;
    function page(raw, context, origin) {
        var url;
        try { url = new URL(raw, origin + context + '/'); } catch (error) { return null; }
        if (url.origin !== origin) return null;
        if (url.username || url.password) return null;
        var path = url.pathname;
        if (path === context + '/') return {key:'home', url:context + '/', title:'대시보드'};
        if (context && path.indexOf(context + '/') !== 0) return null;
        var relative = path.substring(context.length), title, key = relative;
        if (relative === '/board/list') title = 'MEMO';
        else if (relative === '/board/writeView') title = '메모 작성';
        else if (/^\/board\/(readView|updateView)$/.test(relative)) {
            var bno = url.searchParams.get('bno');
            if (!/^\d+$/.test(bno || '')) return null;
            key += '?bno=' + bno;
            title = (relative === '/board/readView' ? '메모 보기 #' : '메모 수정 #') + bno;
        } else if (/^\/board\/reply(Update|Delete)View$/.test(relative)) {
            var rno = url.searchParams.get('rno');
            if (!/^\d+$/.test(rno || '')) return null;
            key += '?rno=' + rno;
            title = relative.indexOf('Update') !== -1 ? '댓글 수정' : '댓글 삭제';
        } else if (relative === '/chords') title = '코드악보 조회';
        else if (relative === '/chords/admin') title = '코드악보관리';
        else if (relative === '/chords/view') {
            var id = url.searchParams.get('id');
            if (!id || id.length > 100) return null;
            key += '?id=' + encodeURIComponent(id); title = '코드악보 보기';
        } else if (/^\/workspace\/menu\/\d+$/.test(relative)) title = '업무 메뉴';
        else if (/^\/common\/(menus|permissions|codes)$/.test(relative)) title = relative === '/common/menus' ? '메뉴관리' : relative === '/common/permissions' ? '사용자별 권한관리' : '공통코드관리';
        else if (/^\/common\/authorization\/(chains|roles|functions|role-menus|role-functions|users|favorites)$/.test(relative)) title = {chains:'업무체인관리',roles:'역할관리',functions:'Function관리','role-menus':'권한별 메뉴관리','role-functions':'메뉴별 Function관리',users:'사용자별 역할관리',favorites:'사용자 즐겨찾기관리'}[relative.split('/')[3]];
        else if (/^\/household\/(income|expense|transfer|monthly|category|account|budget)$/.test(relative)) title = {income:'수입내역',expense:'지출내역',transfer:'계좌이체',monthly:'월별결산',category:'분류관리',account:'계좌관리',budget:'월별예산'}[relative.split('/')[2]];
        else if (/^\/schedule\/(calendar|tasks|repeat)$/.test(relative)) title = {calendar:'일정조회',tasks:'할 일',repeat:'반복일정'}[relative.split('/')[2]];
        else if (relative === '/member/memberUpdateView') title = '회원정보 관리';
        else if (relative === '/member/memberDeleteView') title = '회원 탈퇴';
        else return null;
        return {key:key, url:path + url.search + url.hash, title:title};
    }
    function decision(tabs, next) {
        if (!next) return 'invalid';
        if (next.key === 'home') return 'dashboard';
        if (tabs.some(function (tab) { return tab.key === next.key; })) return 'activate';
        return tabs.length >= limit ? 'limit' : 'create';
    }
    return {limit:limit, page:page, decision:decision};
}));
