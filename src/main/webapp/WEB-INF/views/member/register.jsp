<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>회원가입 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
    <style>
        .validation-message { min-height: 20px; margin: 7px 0 0; color: #697682; font-size: 12px; }
        .validation-message.is-success { color: #167266; }
        .validation-message.is-error { color: #b63e46; }
    </style>
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />

    <header class="site-header">
        <div class="site-header__inner">
            <a class="brand" href="${contextPath}/">Spring Board</a>
            <nav class="site-nav" aria-label="주요 메뉴">
                <a href="${contextPath}/board/list">게시판</a>
                <a href="${contextPath}/">로그인</a>
            </nav>
        </div>
    </header>

    <main class="page-shell page-shell--narrow">
        <div class="page-heading">
            <p class="eyebrow">Create account</p>
            <h1>회원가입</h1>
            <p>Spring Board에서 사용할 계정 정보를 입력해 주세요.</p>
        </div>

        <section class="panel" aria-labelledby="register-title">
            <div class="panel__header">
                <h2 id="register-title">계정 정보</h2>
            </div>
            <div class="panel__body">
                <c:if test="${not empty registerError}">
                    <p class="notice notice--danger" role="alert"><c:out value="${registerError}" /></p>
                </c:if>

                <form action="${contextPath}/member/register" method="post" id="registerForm">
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

                    <div class="field">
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

                    <div class="field">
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

    <footer class="site-footer">Spring Board</footer>

    <script>
        (function () {
            'use strict';

            var form = document.getElementById('registerForm');
            var userId = document.getElementById('userId');
            var userPass = document.getElementById('userPass');
            var userPassConfirm = document.getElementById('userPassConfirm');
            var checkIdButton = document.getElementById('checkIdButton');
            var idMessage = document.getElementById('idMessage');
            var checkedId = '';

            function showIdMessage(message, type) {
                idMessage.textContent = message;
                idMessage.className = 'validation-message' + (type ? ' is-' + type : '');
            }

            userId.addEventListener('input', function () {
                checkedId = '';
                showIdMessage('아이디가 변경되었습니다. 중복 확인을 다시 해주세요.', '');
            });

            checkIdButton.addEventListener('click', function () {
                var id = userId.value.trim();
                userId.value = id;

                if (!userId.checkValidity()) {
                    userId.reportValidity();
                    return;
                }

                checkIdButton.disabled = true;
                showIdMessage('아이디를 확인하고 있습니다.', '');

                fetch('${contextPath}/member/idChk', {
                    method: 'POST',
                    headers: {'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8'},
                    body: 'userId=' + encodeURIComponent(id)
                })
                .then(function (response) {
                    if (!response.ok) throw new Error('request failed');
                    return response.json();
                })
                .then(function (result) {
                    if (Number(result) === 0) {
                        checkedId = id;
                        showIdMessage('사용할 수 있는 아이디입니다.', 'success');
                    } else {
                        checkedId = '';
                        showIdMessage('이미 사용 중인 아이디입니다.', 'error');
                        userId.focus();
                    }
                })
                .catch(function () {
                    checkedId = '';
                    showIdMessage('중복 확인 중 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.', 'error');
                })
                .then(function () {
                    checkIdButton.disabled = false;
                });
            });

            form.addEventListener('submit', function (event) {
                if (checkedId !== userId.value.trim()) {
                    event.preventDefault();
                    showIdMessage('아이디 중복 확인이 필요합니다.', 'error');
                    userId.focus();
                    return;
                }

                if (userPass.value !== userPassConfirm.value) {
                    event.preventDefault();
                    userPassConfirm.setCustomValidity('비밀번호가 일치하지 않습니다.');
                    userPassConfirm.reportValidity();
                    userPassConfirm.focus();
                } else {
                    userPassConfirm.setCustomValidity('');
                }
            });

            userPassConfirm.addEventListener('input', function () {
                userPassConfirm.setCustomValidity('');
            });
        }());
    </script>
</body>
</html>
