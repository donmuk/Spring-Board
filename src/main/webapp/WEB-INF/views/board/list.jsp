<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>게시판 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css">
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
                <a href="${contextPath}/board/list" aria-current="page">게시판</a>
                <a href="${contextPath}/board/writeView">글 작성</a>
                <c:choose>
                    <c:when test="${member != null}"><a href="${contextPath}/member/logout">로그아웃</a></c:when>
                    <c:otherwise><a href="${contextPath}/">로그인</a></c:otherwise>
                </c:choose>
            </nav>
        </div>
    </header>
    <%@ include file="../common/sidebar.jsp" %>

    <main class="page-shell page-shell--with-sidebar">
        <div class="page-heading">
            <p class="eyebrow">Spring MVC Board</p>
            <h1>게시판</h1>
            <p>새로운 이야기를 확인하고 자유롭게 의견을 나눠보세요.</p>
        </div>

        <div class="list-toolbar">
            <form class="search-form" method="get" action="${contextPath}/board/list" role="search">
                <select id="searchType" name="searchType" class="select" aria-label="검색 조건">
                    <option value="n" ${empty scri.searchType || scri.searchType eq 'n' ? 'selected' : ''}>전체</option>
                    <option value="t" ${scri.searchType eq 't' ? 'selected' : ''}>제목</option>
                    <option value="c" ${scri.searchType eq 'c' ? 'selected' : ''}>내용</option>
                    <option value="w" ${scri.searchType eq 'w' ? 'selected' : ''}>작성자</option>
                    <option value="tc" ${scri.searchType eq 'tc' ? 'selected' : ''}>제목 + 내용</option>
                </select>
                <input class="input" type="search" id="keywordInput" name="keyword"
                       value="<c:out value='${scri.keyword}' />" placeholder="검색어를 입력하세요" aria-label="검색어">
                <button class="button" type="submit">검색</button>
            </form>
            <a class="button button--primary" href="${contextPath}/board/writeView">글 작성</a>
        </div>

        <section class="panel" aria-label="게시글 목록">
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th scope="col">번호</th><th scope="col">제목</th><th scope="col">작성자</th>
                            <th scope="col">등록일</th><th scope="col">조회수</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty list}">
                                <tr><td class="empty-state" colspan="5">등록된 게시글이 없습니다.</td></tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach items="${list}" var="board">
                                    <c:url var="readUrl" value="/board/readView">
                                        <c:param name="bno" value="${board.bno}" />
                                        <c:param name="page" value="${scri.page}" />
                                        <c:param name="perPageNum" value="${scri.perPageNum}" />
                                        <c:param name="searchType" value="${scri.searchType}" />
                                        <c:param name="keyword" value="${scri.keyword}" />
                                    </c:url>
                                    <tr>
                                        <td class="cell-number"><c:out value="${board.bno}" /></td>
                                        <td><a class="title-link" href="${readUrl}"><c:out value="${board.title}" /></a></td>
                                        <td><c:out value="${board.writer}" /></td>
                                        <td class="cell-date"><fmt:formatDate value="${board.regdate}" pattern="yyyy-MM-dd" /></td>
                                        <td class="cell-count"><c:out value="${board.hit}" /></td>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </section>

        <c:if test="${pageMaker.endPage > 0}">
            <nav class="pagination" aria-label="게시글 페이지">
                <c:if test="${pageMaker.prev}">
                    <a href="${contextPath}/board/list${pageMaker.makeSearch(pageMaker.startPage - 1)}">이전</a>
                </c:if>
                <c:forEach begin="${pageMaker.startPage}" end="${pageMaker.endPage}" var="idx">
                    <a href="${contextPath}/board/list${pageMaker.makeSearch(idx)}"
                       class="${pageMaker.cri.page == idx ? 'is-active' : ''}"
                       ${pageMaker.cri.page == idx ? 'aria-current="page"' : ''}>${idx}</a>
                </c:forEach>
                <c:if test="${pageMaker.next}">
                    <a href="${contextPath}/board/list${pageMaker.makeSearch(pageMaker.endPage + 1)}">다음</a>
                </c:if>
            </nav>
        </c:if>
    </main>
    <footer class="site-footer">Spring Board</footer>
</body>
</html>
