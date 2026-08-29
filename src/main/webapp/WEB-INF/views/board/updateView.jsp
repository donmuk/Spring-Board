<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>글 수정 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <c:url var="cancelUrl" value="/board/readView">
        <c:param name="bno" value="${update.bno}" />
        <c:param name="page" value="${scri.page}" />
        <c:param name="perPageNum" value="${scri.perPageNum}" />
        <c:param name="searchType" value="${scri.searchType}" />
        <c:param name="keyword" value="${scri.keyword}" />
    </c:url>

    <header class="site-header">
        <div class="site-header__inner">
            <a class="brand" href="${contextPath}/">Spring Board</a>
            <nav class="site-nav" aria-label="주요 메뉴">
                <c:if test="${member != null}">
                    <span class="site-nav__user"><c:out value="${member.userId}" />님, 안녕하세요.</span>
                </c:if>
                <a href="${contextPath}/board/list">게시판</a>
                <a href="${cancelUrl}">게시글 보기</a>
                <c:choose>
                    <c:when test="${member != null}"><a href="${contextPath}/member/logout">로그아웃</a></c:when>
                    <c:otherwise><a href="${contextPath}/">로그인</a></c:otherwise>
                </c:choose>
            </nav>
        </div>
    </header>

    <main class="page-shell page-shell--narrow">
        <div class="page-heading">
            <p class="eyebrow">Edit post</p>
            <h1>게시글 수정</h1>
            <p>게시글 내용과 첨부파일을 수정할 수 있습니다.</p>
        </div>

        <section class="panel" aria-labelledby="update-title">
            <div class="panel__header"><h2 id="update-title">게시글 정보</h2></div>
            <div class="panel__body">
                <form id="updateForm" method="post" action="${contextPath}/board/update" enctype="multipart/form-data">
                    <input type="hidden" name="bno" value="<c:out value='${update.bno}' />">
                    <input type="hidden" name="page" value="<c:out value='${scri.page}' />">
                    <input type="hidden" name="perPageNum" value="<c:out value='${scri.perPageNum}' />">
                    <input type="hidden" name="searchType" value="<c:out value='${scri.searchType}' />">
                    <input type="hidden" name="keyword" value="<c:out value='${scri.keyword}' />">
                    <div id="deletedFiles"></div>

                    <div class="field">
                        <label for="title">제목</label>
                        <input class="input" type="text" id="title" name="title"
                               value="<c:out value='${update.title}' />" maxlength="200" required>
                    </div>
                    <div class="field">
                        <label for="content">내용</label>
                        <textarea class="textarea" id="content" name="content" maxlength="10000" required><c:out value="${update.content}" /></textarea>
                    </div>
                    <div class="field">
                        <label for="writer">작성자</label>
                        <input class="input" type="text" id="writer" name="writer"
                               value="<c:out value='${update.writer}' />" readonly>
                    </div>
                    <div class="field">
                        <label>작성일</label>
                        <p class="field-hint"><fmt:formatDate value="${update.regdate}" pattern="yyyy-MM-dd HH:mm" /></p>
                    </div>

                    <div class="field">
                        <label>첨부파일</label>
                        <div id="existingFileList">
                            <c:choose>
                                <c:when test="${empty file}">
                                    <p class="field-hint" id="emptyFileMessage">등록된 첨부파일이 없습니다.</p>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="attachedFile" items="${file}">
                                        <div class="file-row existing-file"
                                             data-file-no="<c:out value='${attachedFile.FILE_NO}' />"
                                             data-file-name="<c:out value='${attachedFile.ORG_FILE_NAME}' />">
                                            <span><c:out value="${attachedFile.ORG_FILE_NAME}" /> (<c:out value="${attachedFile.FILE_SIZE}" /> bytes)</span>
                                            <button class="button button--small button--danger remove-existing-file" type="button">삭제</button>
                                        </div>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>
                        <div id="newFileList"></div>
                        <button class="button button--small" type="button" id="addFileButton">새 파일 추가</button>
                    </div>

                    <div class="button-row button-row--end">
                        <a class="button" href="${cancelUrl}">취소</a>
                        <button class="button button--primary" type="submit" id="submitButton">변경사항 저장</button>
                    </div>
                </form>
            </div>
        </section>
    </main>

    <footer class="site-footer">Spring Board</footer>
    <script>
        (function () {
            'use strict';
            var form = document.getElementById('updateForm');
            var deletedFiles = document.getElementById('deletedFiles');
            var newFileList = document.getElementById('newFileList');
            var addFileButton = document.getElementById('addFileButton');
            var submitButton = document.getElementById('submitButton');
            var fileIndex = 0;

            document.querySelectorAll('.remove-existing-file').forEach(function (button) {
                button.addEventListener('click', function () {
                    var row = button.closest('.existing-file');
                    var fileNoInput = document.createElement('input');
                    var fileNameInput = document.createElement('input');

                    fileNoInput.type = 'hidden';
                    fileNoInput.name = 'fileNoDel[]';
                    fileNoInput.value = row.dataset.fileNo;
                    fileNameInput.type = 'hidden';
                    fileNameInput.name = 'fileNameDel[]';
                    fileNameInput.value = row.dataset.fileName;
                    deletedFiles.appendChild(fileNoInput);
                    deletedFiles.appendChild(fileNameInput);
                    row.remove();
                });
            });

            addFileButton.addEventListener('click', function () {
                var row = document.createElement('div');
                var input = document.createElement('input');
                var removeButton = document.createElement('button');

                row.className = 'file-row';
                input.type = 'file';
                input.name = 'file_' + fileIndex++;
                input.setAttribute('aria-label', '새 첨부파일 선택');
                removeButton.type = 'button';
                removeButton.className = 'button button--small';
                removeButton.textContent = '삭제';
                removeButton.addEventListener('click', function () { row.remove(); });

                row.appendChild(input);
                row.appendChild(removeButton);
                newFileList.appendChild(row);
            });

            form.addEventListener('submit', function () {
                if (!form.checkValidity()) return;
                submitButton.disabled = true;
                submitButton.textContent = '저장 중...';
            });
        }());
    </script>
</body>
</html>
