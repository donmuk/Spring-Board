<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>회원가입 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4">
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/feature-ui.css?v=1">
</head>
<body class="register-page">
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />

    <header class="site-header">
        <div class="site-header__inner">
            <a class="brand" href="${contextPath}/">Toy Project</a>
            <nav class="site-nav" aria-label="주요 메뉴">

                <a href="${contextPath}/">로그인</a>
            </nav>
        </div>
    </header>

    <main class="page-shell register-shell">
        <div class="page-heading">

            <h1>회원가입</h1>
            <p>Toy Project에서 사용할 계정 정보를 입력해 주세요.</p>
        </div>

        <section class="panel" aria-labelledby="register-title">
            <div class="panel__header">
                <h2 id="register-title">계정 정보</h2>
            </div>
            <div class="panel__body">
                <c:if test="${not empty registerError}">
                    <p class="notice notice--danger" role="alert"><c:out value="${registerError}" /></p>
                </c:if>

                <form action="${contextPath}/member/register" method="post" id="registerForm"
                      data-id-check-url="${contextPath}/member/idChk">
                    <div class="field">
                        <label for="userId">아이디</label>
                        <div class="input-group">
                            <input class="input" type="text" id="userId" name="userId"
                                   value="<c:out value='${memberVO.userId}' />"
                                   minlength="4" maxlength="20" pattern="[A-Za-z0-9_]+"
                                   autocomplete="username" aria-describedby="idMessage" required>
                            <button class="button" type="button" id="checkIdButton">중복 확인</button>
                        </div>
                        <p class="validation-message" id="idMessage" aria-live="polite">영문, 숫자, 밑줄을 사용해 4~20자로 입력해 주세요.</p>
                    </div>

                    <div class="register-passwords"><div class="field">
                        <label for="userPass">비밀번호</label>
                        <input class="input" type="password" id="userPass" name="userPass"
                               minlength="8" maxlength="72" autocomplete="new-password"
                               aria-describedby="passwordHint" required>
                        <p class="field-hint" id="passwordHint">8자 이상 입력해 주세요.</p>
                    </div>

                    <div class="field">
                        <label for="userPassConfirm">비밀번호 확인</label>
                        <input class="input" type="password" id="userPassConfirm"
                               minlength="8" maxlength="72" autocomplete="new-password" required>
                    </div>

                    </div><div class="field">
                        <label for="userName">이름</label>
                        <input class="input" type="text" id="userName" name="userName"
                               value="<c:out value='${memberVO.userName}' />"
                               maxlength="30" autocomplete="name" required>
                    </div>

                    <div class="button-row button-row--end">
                        <a class="button" href="${contextPath}/">취소</a>
                        <button class="button button--primary" type="submit">회원가입</button>
                    </div>
                </form>
            </div>
        </section>
    </main>

    <footer class="site-footer">Toy Project</footer>
    <script src="${contextPath}/resources/js/register.js"></script>

</body>
</html>
