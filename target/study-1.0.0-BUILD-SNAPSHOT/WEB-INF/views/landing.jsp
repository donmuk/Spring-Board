<%@ page language="java" pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/home.css">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <header class="topbar">
        <div class="topbar-inner">
            <a class="brand" href="${contextPath}/">Spring Board</a>
            <a class="board-link" href="${contextPath}/board/list">게시판 보기</a>
        </div>
    </header>
    <main class="main">
        <section class="intro">
            <p class="intro-label">SPRING MVC BOARD</p>
            <h1>이야기를 나누고 기록하는 게시판</h1>
            <p class="intro-copy">게시글을 작성하고 댓글로 의견을 나눠보세요. 로그인하면 회원 정보와 게시글을 편리하게 관리할 수 있습니다.</p>
            <a class="intro-action" href="${contextPath}/board/list">게시글 둘러보기</a>
        </section>
        <section class="account-panel" aria-labelledby="account-title">
            <c:choose>
                <c:when test="${member == null}">
                    <h2 id="account-title">로그인</h2>
                    <p class="panel-copy">계정으로 로그인하고 게시판 활동을 시작하세요.</p>
                    <form method="post" action="${contextPath}/member/login">
                        <div class="field">
                            <label for="userId">아이디</label>
                            <input type="text" id="userId" name="userId" autocomplete="username" required>
                        </div>
                        <div class="field">
                            <label for="userPass">비밀번호</label>
                            <input type="password" id="userPass" name="userPass" autocomplete="current-password" required>
                        </div>
                        <button class="button button-primary" type="submit">로그인</button>
                        <a class="button button-secondary" href="${contextPath}/member/register">회원가입</a>
                        <c:if test="${msg == false}">
                            <p class="login-error" role="alert">아이디 또는 비밀번호를 확인해 주세요.</p>
                        </c:if>
                    </form>
                </c:when>
                <c:otherwise>
                    <h2 id="account-title">내 계정</h2>
                    <p class="panel-copy">로그인되어 있습니다.</p>
                    <div class="welcome-box">
                        <strong><c:out value="${member.userId}" />님</strong>
                        <span>다시 만나서 반갑습니다.</span>
                    </div>
                    <div class="signed-in-actions">
                        <a class="button button-primary" href="${contextPath}/board/list">게시판으로 이동</a>
                        <a class="button button-secondary" href="${contextPath}/member/logout">로그아웃</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>
    </main>
</body>
</html>

