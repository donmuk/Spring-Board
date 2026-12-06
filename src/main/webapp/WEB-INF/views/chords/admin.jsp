<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>코드악보 | Home</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4">
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/code-sheets.css?v=3">
<script src="${pageContext.request.contextPath}/resources/js/chord-sheet-core.js?v=1" defer></script>
<script src="${pageContext.request.contextPath}/resources/js/chord-sheets.js?v=6" defer></script>
<%@ include file="../common/vendor.jsp" %></head><body>
<%@ include file="../common/header.jsp" %>
<%@ include file="../common/sidebar.jsp" %>
<main class="page-shell page-shell--with-sidebar" id="chord-app" data-base="${pageContext.request.contextPath}/chords" data-can-view="${buttonPermissions['CHORD_VIEW']}" data-can-edit="${buttonPermissions['CHORD_EDIT']}" data-csrf="<c:out value='${chordCsrf}' />">

<div class="page-heading"><h1>코드악보관리</h1><p>악보 정보를 입력하고 연주 화면을 미리 확인하세요.</p></div>
<div class="chord-admin-layout"><section class="panel panel__body"><h2>악보 등록</h2>
<form id="chord-editor"><div class="field"><label for="edit-title">곡명 *</label><input class="input" id="edit-title" required maxlength="100" placeholder="곡명을 입력하세요"></div>
<div class="field"><label for="edit-artist">아티스트 *</label><input class="input" id="edit-artist" required maxlength="100" placeholder="아티스트 또는 작곡자"></div>
<div class="chord-form-row"><div class="field"><label for="edit-key">원키 *</label><select class="select" id="edit-key"><option>C</option><option>C#</option><option>Db</option><option>D</option><option>D#</option><option>Eb</option><option>E</option><option>F</option><option>F#</option><option>Gb</option><option>G</option><option>G#</option><option>Ab</option><option>A</option><option>A#</option><option>Bb</option><option>B</option></select></div>
<div class="field"><label for="edit-mode">조성</label><select class="select" id="edit-mode"><option value="">장조</option><option value="m">단조</option></select></div></div>
<div class="field"><label for="edit-time">박자 *</label><select class="select" id="edit-time"><option>2/4</option><option>3/4</option><option selected>4/4</option><option>6/8</option><option>9/8</option><option>12/8</option></select></div>
<div class="field"><label for="edit-published">공개 여부</label><select class="select" id="edit-published"><option value="N">비공개</option><option value="Y">공개</option></select></div>
<div class="field"><label for="edit-source">출처 / 권리 메모</label><input class="input" id="edit-source" maxlength="300" placeholder="예: 직접 작곡한 연습곡"><p class="field-hint">직접 작성하거나 사용 허락을 받은 악보만 등록해 주세요.</p></div>
<div class="field"><label for="edit-content">코드악보 *</label><textarea class="textarea chord-editor" id="edit-content" required maxlength="20000" rows="13" spellcheck="false" aria-describedby="format-help" placeholder="| [C:2]오늘의 [G/B:2]연습을 | [Am7:2]천천히 [F:2]시작해요 |"></textarea>
<p class="field-hint" id="format-help">소절은 |로 구분하고 코드는 [C], [Am7], [G/B]로 입력하세요. [C:2]는 선택한 박자의 2박 길이입니다. 박 수를 생략한 코드는 남은 박을 균등하게 나눕니다. {verse: 1절}로 구간을 표시할 수 있습니다.</p></div>
<div class="button-row"><button class="button button--primary" type="submit" id="save-sheet" data-button-code="CHORD_SAVE">저장</button><button class="button" type="button" id="preview-sheet">미리보기</button><button class="button" type="button" id="new-sheet">새 악보</button></div>
<p id="editor-status" class="field-hint" role="status" aria-live="polite">새 악보를 작성하고 저장해 주세요.</p></form></section>
<section class="panel chord-preview"><div class="panel__header"><h2>악보 미리보기</h2><span class="chord-badge" id="editor-save-state">새 악보</span></div>
<div class="chord-preview-heading"><h2 id="sheet-title">새 코드악보</h2><p id="sheet-artist">입력 후 미리보기를 적용하세요.</p></div><div class="chord-toolbar" aria-label="악보 조절">
<div class="chord-key-control"><span>Key</span><button class="button" type="button" data-shift="-1" aria-label="반음 내리기">−</button>
<strong id="current-key" aria-live="polite">C</strong><button class="button" type="button" data-shift="1" aria-label="반음 올리기">+</button>
<button class="button button--small" type="button" id="reset-key">원키</button></div>
<label>표기 <select class="select" id="accidental"><option value="sharp">♯ 샵</option><option value="flat">♭ 플랫</option></select></label>
<div class="chord-display-options">
<label class="chord-check"><input type="checkbox" id="measure-break" checked> 소절 줄바꿈</label>
<label class="chord-check"><input type="checkbox" id="show-beats" checked> 박자 표시</label>
</div>
<label>글자 크기 <select class="select" id="sheet-size"><option value="16">보통</option><option value="19">크게</option><option value="22">아주 크게</option></select></label>
</div>
<div class="chord-paper"><div class="chord-paper-meta"><span id="sheet-meta">원키 C</span><span id="sheet-time">박자 4/4</span><span id="shift-label" aria-live="polite">원키</span></div><div id="sheet-content" class="chord-content"><p>악보 미리보기가 이곳에 표시됩니다.</p></div></div></section></div>
<section class="panel panel__body" style="margin-top:24px"><h2>등록된 코드악보</h2><form id="admin-sheet-search" class="chord-sheet-search__form"><input class="input" id="admin-keyword" aria-label="관리 악보 검색어" placeholder="곡명 또는 아티스트"><button class="button" type="submit">검색</button></form><p id="admin-list-status" role="status"></p><div class="chord-table-scroll"><table class="chord-table"><thead><tr><th scope="col">곡명</th><th scope="col">아티스트</th><th scope="col">원키</th><th scope="col">박자</th><th scope="col">공개</th><th scope="col">관리</th></tr></thead><tbody id="admin-sheet-results"></tbody></table></div><nav class="button-row" aria-label="관리 악보 페이지"><button type="button" class="button" id="admin-prev">이전</button><span id="admin-page"></span><button type="button" class="button" id="admin-next">다음</button></nav></section></main></body></html>
