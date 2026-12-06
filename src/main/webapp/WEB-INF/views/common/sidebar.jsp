<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<c:if test="${member != null}">
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <c:set var="currentUri" value="${pageContext.request.requestURI}" />
    <c:set var="boardBase" value="${contextPath}/board/" />
    <c:set var="chordSheetsPath" value="${contextPath}/chords" />
    <c:set var="isBoardPage" value="${fn:startsWith(currentUri, boardBase)}" />
    <c:set var="isChordSheetsPage" value="${currentUri eq chordSheetsPath}" />

    <aside class="global-sidebar" aria-label="좌측 메뉴">
        <nav class="tree-menu" id="global-menu" aria-label="서비스 메뉴">
            <div class="tree-menu__primary">
                <a class="tree-menu__link ${isBoardPage ? 'is-active' : ''}"
                   href="${boardBase}list" ${isBoardPage ? 'aria-current="page"' : ''}>게시판</a>
                <button class="global-sidebar__toggle" type="button" aria-controls="global-menu"
                        aria-expanded="true" aria-label="메뉴 접기" title="메뉴 접기">
                    <svg viewBox="0 0 24 24" aria-hidden="true" focusable="false">
                        <path d="m14.5 5-7 7 7 7" />
                    </svg>
                </button>
            </div>
            <a class="tree-menu__link ${isChordSheetsPage ? 'is-active' : ''}"
               href="${chordSheetsPath}" ${isChordSheetsPage ? 'aria-current="page"' : ''}>코드악보</a>
        </nav>
    </aside>
</c:if>
<script src="${pageContext.request.contextPath}/resources/js/menu-state.js?v=2"></script>
