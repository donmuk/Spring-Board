<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>댓글 삭제 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <c:url var="readUrl" value="/board/readView">
        <c:param name="bno" value="${replyDelete.bno}" />
        <c:param name="page" value="${scri.page}" />
        <c:param name="perPageNum" value="${scri.perPageNum}" />
        <c:param name="searchType" value="${scri.searchType}" />
        <c:param name="keyword" value="${scri.keyword}" />
    </c:url>
    <header class="site-header">
        <div class="site-header__inner">
            <a class="brand" href="${contextPath}/">Spring Board</a>
            <nav class="site-nav" aria-label="주요 메뉴">
                <a href="${contextPath}/board/list">게시판</a>
                <a href="${readUrl}">게시글 보기</a>
            </nav>
        </div>
    </header>
    <main class="page-shell page-shell--narrow">
        <div class="page-heading">
            <p class="eyebrow">Delete reply</p>
            <h1>댓글 삭제</h1>
            <p>삭제한 댓글은 복구할 수 없습니다.</p>
        </div>
        <section class="panel danger-zone" aria-labelledby="reply-delete-title">
            <div class="panel__header"><h2 id="reply-delete-title">삭제 확인</h2></div>
            <div class="panel__body">
                <p class="notice notice--danger">다음 댓글을 정말 삭제하시겠습니까?</p>
                <p class="reply-item__content"><c:out value="${replyDelete.content}" /></p>
                <form id="replyDeleteForm" method="post" action="${contextPath}/board/replyDelete">
                    <input type="hidden" name="bno" value="<c:out value='${replyDelete.bno}' />">
                    <input type="hidden" name="rno" value="<c:out value='${replyDelete.rno}' />">
                    <input type="hidden" name="page" value="<c:out value='${scri.page}' />">
                    <input type="hidden" name="perPageNum" value="<c:out value='${scri.perPageNum}' />">
                    <input type="hidden" name="searchType" value="<c:out value='${scri.searchType}' />">
                    <input type="hidden" name="keyword" value="<c:out value='${scri.keyword}' />">
                    <div class="button-row button-row--end">
                        <a class="button" href="${readUrl}">취소</a>
                        <button class="button button--danger" type="submit" id="deleteButton">댓글 삭제</button>
                    </div>
                </form>
            </div>
        </section>
    </main>
    <footer class="site-footer">Spring Board</footer>
    <script>
        (function () {
            'use strict';
            var form = document.getElementById('replyDeleteForm');
            var button = document.getElementById('deleteButton');
            form.addEventListener('submit', function () {
                button.disabled = true;
                button.textContent = '삭제 중...';
            });
        }());
    </script>
</body>
</html>
