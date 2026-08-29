<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>회원 탈퇴 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <header class="site-header">
        <div class="site-header__inner">
            <a class="brand" href="${contextPath}/">Spring Board</a>
            <nav class="site-nav" aria-label="주요 메뉴">
                <span class="site-nav__user"><c:out value="${member.userId}" />님, 안녕하세요.</span>
                <a href="${contextPath}/board/list">게시판</a>
                <a href="${contextPath}/">홈</a>
            </nav>
        </div>
    </header>

    <main class="page-shell page-shell--narrow">
        <div class="page-heading">
            <p class="eyebrow">Delete account</p>
            <h1>회원 탈퇴</h1>
            <p>탈퇴하기 전에 아래 내용을 확인해 주세요.</p>
        </div>
        <section class="panel danger-zone" aria-labelledby="delete-member-title">
            <div class="panel__header"><h2 id="delete-member-title">계정 삭제</h2></div>
            <div class="panel__body">
                <p class="notice notice--danger">탈퇴한 계정은 복구할 수 없습니다. 본인 확인을 위해 현재 비밀번호를 입력해 주세요.</p>
                <c:if test="${not empty memberError}">
                    <p class="notice notice--danger" role="alert"><c:out value="${memberError}" /></p>
                </c:if>
                <form id="memberDeleteForm" action="${contextPath}/member/memberDelete" method="post">
                    <div class="field">
                        <label for="userId">아이디</label>
                        <input class="input" type="text" id="userId" value="<c:out value='${member.userId}' />" readonly>
                    </div>
                    <div class="field">
                        <label for="userName">이름</label>
                        <input class="input" type="text" id="userName" value="<c:out value='${member.userName}' />" readonly>
                    </div>
                    <div class="field">
                        <label for="userPass">현재 비밀번호</label>
                        <input class="input" type="password" id="userPass" name="userPass"
                               autocomplete="current-password" required>
                    </div>
                    <div class="button-row button-row--end">
                        <a class="button" href="${contextPath}/">취소</a>
                        <button class="button button--danger" type="submit" id="deleteButton">회원 탈퇴</button>
                    </div>
                </form>
            </div>
        </section>
    </main>
    <footer class="site-footer">Spring Board</footer>
    <script>
        (function () {
            'use strict';
            var form = document.getElementById('memberDeleteForm');
            var button = document.getElementById('deleteButton');
            form.addEventListener('submit', function (event) {
                if (!form.checkValidity()) return;
                if (!window.confirm('정말로 탈퇴하시겠습니까? 이 작업은 되돌릴 수 없습니다.')) {
                    event.preventDefault();
                    return;
                }
                button.disabled = true;
                button.textContent = '처리 중...';
            });
        }());
    </script>
</body>
</html>
