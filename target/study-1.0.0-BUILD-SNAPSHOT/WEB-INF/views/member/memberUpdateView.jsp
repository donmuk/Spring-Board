<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>회원정보 수정 | Spring Board</title>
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
                <a href="${contextPath}/member/logout">로그아웃</a>
            </nav>
        </div>
    </header>

    <main class="page-shell page-shell--narrow">
        <div class="page-heading">
            <p class="eyebrow">Account settings</p>
            <h1>회원정보 수정</h1>
            <p>본인 확인을 위해 현재 비밀번호를 입력해 주세요.</p>
        </div>
        <section class="panel" aria-labelledby="update-member-title">
            <div class="panel__header"><h2 id="update-member-title">회원 정보</h2></div>
            <div class="panel__body">
                <c:if test="${not empty memberError}">
                    <p class="notice notice--danger" role="alert"><c:out value="${memberError}" /></p>
                </c:if>
                <form id="memberUpdateForm" action="${contextPath}/member/memberUpdate" method="post">
                    <div class="field">
                        <label for="userId">아이디</label>
                        <input class="input" type="text" id="userId" value="<c:out value='${member.userId}' />" readonly>
                    </div>
                    <div class="field">
                        <label for="userPass">현재 비밀번호</label>
                        <input class="input" type="password" id="userPass" name="userPass"
                               autocomplete="current-password" required>
                    </div>
                    <div class="field">
                        <label for="userName">이름</label>
                        <input class="input" type="text" id="userName" name="userName"
                               value="<c:out value='${member.userName}' />"
                               maxlength="30" autocomplete="name" required>
                    </div>
                    <div class="button-row button-row--end">
                        <a class="button" href="${contextPath}/">취소</a>
                        <button class="button button--primary" type="submit" id="submitButton">정보 수정</button>
                    </div>
                </form>
            </div>
        </section>
    </main>
    <footer class="site-footer">Spring Board</footer>
    <script>
        (function () {
            'use strict';
            var form = document.getElementById('memberUpdateForm');
            var button = document.getElementById('submitButton');
            form.addEventListener('submit', function (event) {
                if (!form.checkValidity()) return;
                if (!window.confirm('회원정보를 수정하시겠습니까? 수정 후 다시 로그인해야 합니다.')) {
                    event.preventDefault();
                    return;
                }
                button.disabled = true;
                button.textContent = '수정 중...';
            });
        }());
    </script>
</body>
</html>
