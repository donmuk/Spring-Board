<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>글 작성 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <header class="site-header">
        <div class="site-header__inner">
            <a class="brand" href="${contextPath}/">Spring Board</a>
            <nav class="site-nav" aria-label="주요 메뉴">
                <c:if test="${member != null}">
                    <span class="site-nav__user"><c:out value="${member.userId}" />님, 안녕하세요.</span>
                </c:if>
                <a href="${contextPath}/board/list">게시판</a>
                <c:choose>
                    <c:when test="${member != null}"><a href="${contextPath}/member/logout">로그아웃</a></c:when>
                    <c:otherwise><a href="${contextPath}/">로그인</a></c:otherwise>
                </c:choose>
            </nav>
        </div>
    </header>

    <main class="page-shell page-shell--narrow">
        <div class="page-heading">
            <p class="eyebrow">New post</p>
            <h1>새 글 작성</h1>
            <p>제목과 내용을 입력해 새로운 이야기를 남겨보세요.</p>
        </div>

        <c:choose>
            <c:when test="${member != null}">
                <section class="panel" aria-labelledby="write-title">
                    <div class="panel__header"><h2 id="write-title">게시글 정보</h2></div>
                    <div class="panel__body">
                        <form id="writeForm" method="post" action="${contextPath}/board/write" enctype="multipart/form-data">
                            <div class="field">
                                <label for="title">제목</label>
                                <input class="input" type="text" id="title" name="title" maxlength="200"
                                       placeholder="제목을 입력하세요" required autofocus>
                            </div>
                            <div class="field">
                                <label for="content">내용</label>
                                <textarea class="textarea" id="content" name="content" maxlength="10000"
                                          placeholder="내용을 입력하세요" required></textarea>
                            </div>
                            <div class="field">
                                <label for="writer">작성자</label>
                                <input class="input" type="text" id="writer" name="writer"
                                       value="<c:out value='${member.userId}' />" readonly>
                            </div>
                            <div class="field">
                                <label>첨부파일</label>
                                <p class="field-hint">필요한 파일을 추가할 수 있습니다. 비어 있는 항목은 저장되지 않습니다.</p>
                                <div id="fileList"></div>
                                <button class="button button--small" type="button" id="addFileButton">파일 추가</button>
                            </div>
                            <div class="button-row button-row--end">
                                <a class="button" href="${contextPath}/board/list">취소</a>
                                <button class="button button--primary" type="submit" id="submitButton">작성 완료</button>
                            </div>
                        </form>
                    </div>
                </section>
            </c:when>
            <c:otherwise>
                <section class="panel">
                    <div class="panel__body">
                        <p class="notice">게시글은 로그인한 회원만 작성할 수 있습니다.</p>
                        <div class="button-row button-row--end">
                            <a class="button" href="${contextPath}/board/list">목록으로</a>
                            <a class="button button--primary" href="${contextPath}/">로그인</a>
                        </div>
                    </div>
                </section>
            </c:otherwise>
        </c:choose>
    </main>

    <footer class="site-footer">Spring Board</footer>
    <c:if test="${member != null}">
        <script>
            (function () {
                'use strict';
                var form = document.getElementById('writeForm');
                var fileList = document.getElementById('fileList');
                var addFileButton = document.getElementById('addFileButton');
                var submitButton = document.getElementById('submitButton');
                var fileIndex = 0;

                function addFileInput() {
                    var row = document.createElement('div');
                    var input = document.createElement('input');
                    var removeButton = document.createElement('button');

                    row.className = 'file-row';
                    input.type = 'file';
                    input.name = 'file_' + fileIndex++;
                    input.setAttribute('aria-label', '첨부파일 선택');
                    removeButton.type = 'button';
                    removeButton.className = 'button button--small';
                    removeButton.textContent = '삭제';
                    removeButton.addEventListener('click', function () { row.remove(); });

                    row.appendChild(input);
                    row.appendChild(removeButton);
                    fileList.appendChild(row);
                }

                addFileButton.addEventListener('click', addFileInput);
                form.addEventListener('submit', function () {
                    if (!form.checkValidity()) return;
                    submitButton.disabled = true;
                    submitButton.textContent = '저장 중...';
                });
            }());
        </script>
    </c:if>
</body>
</html>
