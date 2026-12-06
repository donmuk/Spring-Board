<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko"><head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>코드악보 | Home</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4">
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/code-sheets.css?v=3">
<%@ include file="../common/vendor.jsp" %>
<script src="${pageContext.request.contextPath}/resources/js/chord-sheet-core.js?v=1" defer></script>
<script src="${pageContext.request.contextPath}/resources/js/chord-sheets.js?v=6" defer></script>
</head><body>
<%@ include file="../common/header.jsp" %>
<%@ include file="../common/sidebar.jsp" %>
<main class="page-shell page-shell--with-sidebar" id="chord-app" data-base="${pageContext.request.contextPath}/chords" data-can-view="${buttonPermissions['CHORD_VIEW']}" data-can-edit="${buttonPermissions['CHORD_EDIT']}">

<div class="page-heading"><h1>코드악보 조회</h1></div>
<section class="panel chord-sheet-search"><form id="chord-search" class="chord-sheet-search__form" role="search">
<label for="chord-keyword" class="chord-sheet-search__label">곡명 또는 아티스트</label>
<input class="input" type="search" id="chord-keyword" maxlength="100" placeholder="예: 아침, 연습실" autocomplete="off">
<button class="button button--primary" type="submit">검색</button></form>
<div class="chord-search-footer"><span>곡명 · 아티스트로 검색할 수 있어요</span><button type="button" class="chord-text-button" id="clear-search">전체 보기</button></div></section>
<p id="chord-api-status" role="status" aria-live="polite"></p>
<div class="chord-results-heading"><h2>악보 둘러보기</h2><span id="result-count" role="status" aria-live="polite"></span></div>
<section class="panel chord-table-panel" id="chord-table-panel"><div class="chord-table-scroll">
<table class="chord-table"><caption class="chord-sr-only">코드악보 목록. 행을 클릭하거나 Enter 키를 눌러 악보를 새 작업 탭으로 엽니다.</caption>
<thead><tr><th scope="col">번호</th><th scope="col">곡명</th><th scope="col">아티스트</th><th scope="col">원키</th><th scope="col">박자</th><th scope="col">악보</th></tr></thead>
<tbody id="chord-results"></tbody></table></div></section>
<nav class="button-row" aria-label="악보 목록 페이지"><button type="button" class="button" id="chord-prev">이전</button><span id="chord-page"></span><button type="button" class="button" id="chord-next">다음</button></nav>

<section class="panel chord-sheet-empty" id="chord-empty" hidden><h2>검색 결과가 없습니다</h2><p>다른 곡명이나 아티스트로 검색해 보세요.</p><button class="button" type="button" id="empty-reset">전체 악보 보기</button></section>
</main></body></html>
