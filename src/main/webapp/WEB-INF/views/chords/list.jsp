<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>코드악보 | Home</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/code-sheets.css?v=1">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <%@ include file="../common/header.jsp" %>
    <%@ include file="../common/sidebar.jsp" %>

    <main class="page-shell page-shell--with-sidebar">
        <div class="page-heading">
            <p class="eyebrow">Music Library</p>
            <h1>코드악보</h1>
            <p>곡과 아티스트를 기준으로 코드악보를 찾아볼 수 있는 공간입니다.</p>
        </div>

        <section class="panel chord-sheet-search" aria-labelledby="chord-search-title">
            <div class="chord-sheet-search__heading">
                <div>
                    <h2 id="chord-search-title">악보 찾기</h2>
                    <p>검색 기능은 악보 데이터 연동 후 사용할 수 있습니다.</p>
                </div>
                <span class="chord-sheet-status">준비 중</span>
            </div>
            <form class="chord-sheet-search__form" role="search">
                <label class="chord-sheet-search__label" for="chord-keyword">곡명 또는 아티스트</label>
                <input class="input" type="search" id="chord-keyword"
                       placeholder="곡명 또는 아티스트를 입력하세요" disabled>
                <button class="button button--primary" type="button" disabled>검색</button>
            </form>
        </section>

        <section class="panel chord-sheet-empty" aria-label="코드악보 목록">
            <svg class="chord-sheet-empty__icon" viewBox="0 0 48 48" aria-hidden="true" focusable="false">
                <path d="M29 7v25.5a7.5 7.5 0 1 1-3-6V13l16-4v19.5a7.5 7.5 0 1 1-3-6V5z" />
            </svg>
            <h2>등록된 코드악보가 없습니다</h2>
            <p>악보 데이터가 준비되면 이곳에서 확인할 수 있습니다.</p>
        </section>
    </main>
</body>
</html>
