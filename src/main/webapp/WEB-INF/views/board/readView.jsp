<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><c:out value="${read.title}" /> | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <c:url var="listUrl" value="/board/list">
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
                <a href="${contextPath}/board/writeView">글 작성</a>
                <c:choose>
                    <c:when test="${member != null}"><a href="${contextPath}/member/logout">로그아웃</a></c:when>
                    <c:otherwise><a href="${contextPath}/">로그인</a></c:otherwise>
                </c:choose>
            </nav>
        </div>
    </header>

    <main class="page-shell">
        <div class="page-heading">
            <p class="eyebrow">Board detail</p>
            <h1>게시글 보기</h1>
            <p>게시글 내용과 댓글을 확인할 수 있습니다.</p>
        </div>

        <article class="panel article">
            <h2 class="article__title"><c:out value="${read.title}" /></h2>
            <div class="article__meta">
                <span>작성자 <strong><c:out value="${read.writer}" /></strong></span>
                <span>작성일 <fmt:formatDate value="${read.regdate}" pattern="yyyy-MM-dd HH:mm" /></span>
                <span>조회수 <c:out value="${read.hit}" /></span>
            </div>
            <div class="article__content"><c:out value="${read.content}" /></div>

            <c:set var="activeFileCount" value="0" />
            <c:forEach var="attachedFile" items="${file}">
                <c:if test="${attachedFile.DEL_GB eq 'N'}">
                    <c:set var="activeFileCount" value="${activeFileCount + 1}" />
                </c:if>
            </c:forEach>
            <div class="attachment-list">
                <h3>첨부파일 <c:if test="${activeFileCount > 0}">(<c:out value="${activeFileCount}" />)</c:if></h3>
                <c:choose>
                    <c:when test="${activeFileCount == 0}">
                        <p class="field-hint">첨부된 파일이 없습니다.</p>
                    </c:when>
                    <c:otherwise>
                        <c:forEach var="attachedFile" items="${file}">
                            <c:if test="${attachedFile.DEL_GB eq 'N'}">
                                <c:url var="downloadUrl" value="/board/fileDown">
                                    <c:param name="FILE_NO" value="${attachedFile.FILE_NO}" />
                                </c:url>
                                <div class="attachment-item">
                                    <a href="${downloadUrl}"><c:out value="${attachedFile.ORG_FILE_NAME}" /></a>
                                    <span><c:out value="${attachedFile.FILE_SIZE}" /> bytes</span>
                                </div>
                            </c:if>
                        </c:forEach>
                    </c:otherwise>
                </c:choose>
            </div>
        </article>

        <div class="button-row">
            <a class="button" href="${listUrl}">목록으로</a>
            <c:if test="${member != null && member.userId eq read.writer}">
                <form method="get" action="${contextPath}/board/updateView">
                    <input type="hidden" name="bno" value="<c:out value='${read.bno}' />">
                    <input type="hidden" name="page" value="<c:out value='${scri.page}' />">
                    <input type="hidden" name="perPageNum" value="<c:out value='${scri.perPageNum}' />">
                    <input type="hidden" name="searchType" value="<c:out value='${scri.searchType}' />">
                    <input type="hidden" name="keyword" value="<c:out value='${scri.keyword}' />">
                    <button class="button" type="submit">수정</button>
                </form>
                <form class="delete-post-form" method="post" action="${contextPath}/board/delete">
                    <input type="hidden" name="bno" value="<c:out value='${read.bno}' />">
                    <input type="hidden" name="page" value="<c:out value='${scri.page}' />">
                    <input type="hidden" name="perPageNum" value="<c:out value='${scri.perPageNum}' />">
                    <input type="hidden" name="searchType" value="<c:out value='${scri.searchType}' />">
                    <input type="hidden" name="keyword" value="<c:out value='${scri.keyword}' />">
                    <button class="button button--danger" type="submit">삭제</button>
                </form>
            </c:if>
        </div>

        <section class="section" aria-labelledby="reply-title">
            <h2 class="section-title" id="reply-title">댓글</h2>
            <div class="panel">
                <div class="panel__body">
                    <c:choose>
                        <c:when test="${empty replyList}">
                            <p class="empty-state">첫 번째 댓글을 남겨보세요.</p>
                        </c:when>
                        <c:otherwise>
                            <ol class="reply-list">
                                <c:forEach items="${replyList}" var="reply">
                                    <li class="reply-item">
                                        <div class="reply-item__meta">
                                            <strong><c:out value="${reply.writer}" /></strong>
                                            <time><fmt:formatDate value="${reply.regdate}" pattern="yyyy-MM-dd HH:mm" /></time>
                                        </div>
                                        <p class="reply-item__content"><c:out value="${reply.content}" /></p>
                                        <c:if test="${member != null && member.userId eq reply.writer}">
                                            <c:url var="replyUpdateUrl" value="/board/replyUpdateView">
                                                <c:param name="bno" value="${read.bno}" />
                                                <c:param name="rno" value="${reply.rno}" />
                                                <c:param name="page" value="${scri.page}" />
                                                <c:param name="perPageNum" value="${scri.perPageNum}" />
                                                <c:param name="searchType" value="${scri.searchType}" />
                                                <c:param name="keyword" value="${scri.keyword}" />
                                            </c:url>
                                            <c:url var="replyDeleteUrl" value="/board/replyDeleteView">
                                                <c:param name="bno" value="${read.bno}" />
                                                <c:param name="rno" value="${reply.rno}" />
                                                <c:param name="page" value="${scri.page}" />
                                                <c:param name="perPageNum" value="${scri.perPageNum}" />
                                                <c:param name="searchType" value="${scri.searchType}" />
                                                <c:param name="keyword" value="${scri.keyword}" />
                                            </c:url>
                                            <div class="reply-item__actions">
                                                <a class="button button--small" href="${replyUpdateUrl}">수정</a>
                                                <a class="button button--small button--danger" href="${replyDeleteUrl}">삭제</a>
                                            </div>
                                        </c:if>
                                    </li>
                                </c:forEach>
                            </ol>
                        </c:otherwise>
                    </c:choose>

                    <c:choose>
                        <c:when test="${member != null}">
                            <form class="reply-form" id="replyForm" method="post" action="${contextPath}/board/replyWrite">
                                <input type="hidden" name="bno" value="<c:out value='${read.bno}' />">
                                <input type="hidden" name="page" value="<c:out value='${scri.page}' />">
                                <input type="hidden" name="perPageNum" value="<c:out value='${scri.perPageNum}' />">
                                <input type="hidden" name="searchType" value="<c:out value='${scri.searchType}' />">
                                <input type="hidden" name="keyword" value="<c:out value='${scri.keyword}' />">
                                <div class="field">
                                    <label for="replyContent">댓글 내용</label>
                                    <textarea class="textarea" id="replyContent" name="content" rows="4"
                                              maxlength="1000" placeholder="댓글을 입력하세요" required></textarea>
                                </div>
                                <div class="button-row button-row--end">
                                    <button class="button button--primary" type="submit" id="replySubmitButton">댓글 작성</button>
                                </div>
                            </form>
                        </c:when>
                        <c:otherwise>
                            <div class="reply-form">
                                <p class="notice">댓글을 작성하려면 로그인이 필요합니다.</p>
                                <div class="button-row"><a class="button button--primary" href="${contextPath}/">로그인</a></div>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </section>
    </main>

    <footer class="site-footer">Spring Board</footer>
    <script>
        (function () {
            'use strict';
            document.querySelectorAll('.delete-post-form').forEach(function (form) {
                form.addEventListener('submit', function (event) {
                    if (!window.confirm('게시글을 삭제하시겠습니까? 삭제한 글은 복구할 수 없습니다.')) {
                        event.preventDefault();
                    }
                });
            });

            var replyForm = document.getElementById('replyForm');
            if (replyForm) {
                replyForm.addEventListener('submit', function () {
                    if (!replyForm.checkValidity()) return;
                    var button = document.getElementById('replySubmitButton');
                    button.disabled = true;
                    button.textContent = '등록 중...';
                });
            }
        }());
    </script>
</body>
</html>
