<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>댓글 수정 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <c:url var="readUrl" value="/board/readView">
        <c:param name="bno" value="${replyUpdate.bno}" />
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
            <p class="eyebrow">Edit reply</p>
            <h1>댓글 수정</h1>
            <p>댓글 내용을 수정한 뒤 저장해 주세요.</p>
        </div>
        <section class="panel" aria-labelledby="reply-update-title">
            <div class="panel__header"><h2 id="reply-update-title">댓글 내용</h2></div>
            <div class="panel__body">
                <form id="replyUpdateForm" method="post" action="${contextPath}/board/replyUpdate">
                    <input type="hidden" name="bno" value="<c:out value='${replyUpdate.bno}' />">
                    <input type="hidden" name="rno" value="<c:out value='${replyUpdate.rno}' />">
                    <input type="hidden" name="page" value="<c:out value='${scri.page}' />">
                    <input type="hidden" name="perPageNum" value="<c:out value='${scri.perPageNum}' />">
                    <input type="hidden" name="searchType" value="<c:out value='${scri.searchType}' />">
                    <input type="hidden" name="keyword" value="<c:out value='${scri.keyword}' />">
                    <div class="field">
                        <label for="replyContent">댓글 내용</label>
                        <textarea class="textarea" id="replyContent" name="content"
                                  maxlength="1000" required autofocus><c:out value="${replyUpdate.content}" /></textarea>
                    </div>
                    <div class="button-row button-row--end">
                        <a class="button" href="${readUrl}">취소</a>
                        <button class="button button--primary" type="submit" id="submitButton">저장</button>
                    </div>
                </form>
            </div>
        </section>
    </main>
    <footer class="site-footer">Spring Board</footer>
    <script>
        (function () {
            'use strict';
            var form = document.getElementById('replyUpdateForm');
            var button = document.getElementById('submitButton');
            form.addEventListener('submit', function () {
                if (!form.checkValidity()) return;
                button.disabled = true;
                button.textContent = '저장 중...';
            });
        }());
    </script>
</body>
</html>
