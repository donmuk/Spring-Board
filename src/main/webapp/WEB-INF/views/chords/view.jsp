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
</head><body>


<main class="page-shell chord-view-page" id="chord-app" data-base="${pageContext.request.contextPath}/chords">

<section id="sheet-detail"><div class="page-heading chord-heading"><div><h1 id="sheet-title"></h1></div></div>

<section class="panel"><div class="chord-toolbar" aria-label="악보 조절">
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
<div class="chord-paper"><div class="chord-paper-meta"><span id="sheet-meta"></span><span id="sheet-time"></span><span id="shift-label" aria-live="polite">원키</span></div>
<div id="sheet-content" class="chord-content"></div></div></section></section>
<section class="panel chord-sheet-empty" id="sheet-missing" hidden><h1>악보를 찾을 수 없습니다</h1><p>목록에서 악보를 다시 선택해 주세요.</p></section>
</main></body></html>
