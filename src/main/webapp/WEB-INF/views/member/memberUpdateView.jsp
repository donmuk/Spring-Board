<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>회원정보 수정 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <%@ include file="../common/header.jsp" %>
    <%@ include file="../common/sidebar.jsp" %>

    <main class="page-shell page-shell--narrow page-shell--with-sidebar">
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
                <form action="${contextPath}/member/memberUpdate" method="post" data-common-form
                      data-confirm="회원정보를 수정하시겠습니까? 수정 후 다시 로그인해야 합니다.">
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
                        <button class="button button--primary" type="submit" data-submit-button data-submit-label="수정 중...">정보 수정</button>
                    </div>
                </form>
            </div>
        </section>
        <section class="panel password-change-panel" id="password-change" aria-labelledby="password-change-title">
            <div class="panel__header"><h2 id="password-change-title">비밀번호 변경</h2></div>
            <div class="panel__body">
                <p>계정 보호를 위해 현재 비밀번호를 확인한 뒤 새 비밀번호를 설정해 주세요.</p>
                <c:if test="${not empty passwordError}">
                    <p class="notice notice--danger" role="alert"><c:out value="${passwordError}" /></p>
                </c:if>
                <c:if test="${not empty passwordMessage}">
                    <p class="notice notice--success" role="status"><c:out value="${passwordMessage}" /></p>
                </c:if>
                <form action="${contextPath}/member/passwordUpdate" method="post" data-common-form>
                    <div class="field">
                        <label for="currentPassword">현재 비밀번호</label>
                        <input class="input" type="password" id="currentPassword" name="currentPassword"
                               autocomplete="current-password" required>
                    </div>
                    <div class="field">
                        <label for="newPassword">새 비밀번호</label>
                        <input class="input" type="password" id="newPassword" name="newPassword"
                               minlength="8" maxlength="72" autocomplete="new-password" required>
                        <p class="field-hint">8~72자로 입력해 주세요.</p>
                    </div>
                    <div class="field">
                        <label for="confirmPassword">새 비밀번호 확인</label>
                        <input class="input" type="password" id="confirmPassword" name="confirmPassword"
                               minlength="8" maxlength="72" autocomplete="new-password" required>
                    </div>
                    <div class="button-row button-row--end">
                        <button class="button button--primary" type="submit"
                                data-submit-button data-submit-label="변경 중...">비밀번호 변경</button>
                    </div>
                </form>
            </div>
        </section>
        <section class="panel password-change-panel" id="account-delete"><div class="panel__header"><h2>회원 탈퇴</h2></div><div class="panel__body"><p>탈퇴 전 계정과 등록 정보를 확인해 주세요.</p><a class="button button--danger" href="${contextPath}/member/memberDeleteView">회원 탈퇴 화면 열기</a></div></section>
    </main>
    <footer class="site-footer">Spring Board</footer>
    <script src="${contextPath}/resources/js/common.js"></script>
</body>
</html>
