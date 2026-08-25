<%@ page language="java" pageEncoding="UTF-8" contentType="text/html; charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Spring Board</title>
    <style>
        * { box-sizing: border-box; }
        body {
            margin: 0;
            min-height: 100vh;
            color: #20242a;
            background: #f3f5f7;
            font-family: "Malgun Gothic", "Apple SD Gothic Neo", sans-serif;
        }
        a { color: inherit; text-decoration: none; }
        .topbar { height: 64px; border-bottom: 1px solid #dde2e7; background: #fff; }
        .topbar-inner {
            width: min(1080px, calc(100% - 40px));
            height: 100%;
            margin: 0 auto;
            display: flex;
            align-items: center;
            justify-content: space-between;
        }
        .brand { font-size: 20px; font-weight: 700; }
        .board-link { color: #3d556e; font-size: 14px; font-weight: 600; }
        .board-link:hover { color: #167266; }
        .main {
            width: min(1080px, calc(100% - 40px));
            min-height: calc(100vh - 64px);
            margin: 0 auto;
            padding: 56px 0;
            display: grid;
            grid-template-columns: minmax(0, 1fr) 400px;
            align-items: center;
            gap: 80px;
        }
        .intro-label { margin: 0 0 14px; color: #167266; font-size: 14px; font-weight: 700; }
        .intro h1 { max-width: 600px; margin: 0; font-size: 42px; line-height: 1.25; }
        .intro-copy {
            max-width: 560px;
            margin: 20px 0 32px;
            color: #65717d;
            font-size: 17px;
            line-height: 1.75;
        }
        .intro-action, .button {
            display: inline-flex;
            min-height: 44px;
            padding: 0 18px;
            align-items: center;
            justify-content: center;
            border-radius: 5px;
            font-size: 14px;
            font-weight: 700;
        }
        .intro-action { border: 1px solid #cbd3da; background: #fff; }
        .intro-action:hover { border-color: #167266; color: #167266; }
        .account-panel {
            padding: 32px;
            border: 1px solid #dce1e5;
            border-radius: 8px;
            background: #fff;
            box-shadow: 0 12px 30px rgba(27, 39, 51, .08);
        }
        .account-panel h2 { margin: 0 0 8px; font-size: 22px; }
        .panel-copy { margin: 0 0 26px; color: #74808b; font-size: 14px; line-height: 1.6; }
        .field { margin-bottom: 18px; }
        .field label { display: block; margin-bottom: 7px; font-size: 13px; font-weight: 700; }
        .field input {
            width: 100%;
            height: 44px;
            padding: 0 13px;
            border: 1px solid #cbd3da;
            border-radius: 5px;
            outline: none;
            font: inherit;
        }
        .field input:focus { border-color: #167266; box-shadow: 0 0 0 3px rgba(22, 114, 102, .12); }
        .button { width: 100%; border: 0; cursor: pointer; font-family: inherit; }
        .button-primary { color: #fff; background: #167266; }
        .button-primary:hover { background: #115e54; }
        .button-secondary {
            margin-top: 10px;
            border: 1px solid #cbd3da;
            color: #34404c;
            background: #fff;
        }
        .button-secondary:hover { border-color: #8996a3; background: #f7f8f9; }
        .login-error {
            margin: 16px 0 0;
            padding: 11px 13px;
            border-left: 3px solid #c34141;
            color: #9d2f2f;
            background: #fff4f4;
            font-size: 13px;
            line-height: 1.5;
        }
        .welcome-box {
            padding: 20px;
            border: 1px solid #d9e7e4;
            border-radius: 6px;
            background: #f3faf8;
        }
        .welcome-box strong { display: block; margin-bottom: 6px; color: #115e54; font-size: 18px; }
        .welcome-box span { color: #65717d; font-size: 14px; }
        .signed-in-actions { margin-top: 18px; }
        @media (max-width: 820px) {
            .main { grid-template-columns: 1fr; gap: 40px; padding: 48px 0; }
            .intro h1 { font-size: 34px; }
            .account-panel { width: 100%; max-width: 520px; }
        }
        @media (max-width: 480px) {
            .topbar-inner, .main { width: calc(100% - 28px); }
            .topbar { height: 58px; }
            .main { min-height: calc(100vh - 58px); padding: 34px 0; }
            .intro h1 { font-size: 29px; }
            .intro-copy { font-size: 15px; }
            .account-panel { padding: 24px 20px; }
        }
    </style>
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
