<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<c:if test="${member != null}">
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <c:set var="currentUri" value="${pageContext.request.requestURI}" />
    <c:set var="boardBase" value="${contextPath}/board/" />
    <c:set var="writePath" value="${contextPath}/board/writeView" />
    <c:set var="memberUpdatePath" value="${contextPath}/member/memberUpdateView" />
    <c:set var="memberDeletePath" value="${contextPath}/member/memberDeleteView" />
    <c:set var="dashboardPath" value="${contextPath}/" />
    <c:set var="isBoardPage" value="${fn:startsWith(currentUri, boardBase)}" />
    <c:set var="isWritePage" value="${currentUri eq writePath}" />
    <c:set var="isMemberPage" value="${currentUri eq memberUpdatePath || currentUri eq memberDeletePath}" />

    <aside class="global-sidebar" aria-labelledby="global-menu-title">
        <h2 class="global-sidebar__title" id="global-menu-title">메뉴</h2>
        <nav class="tree-menu" aria-label="서비스 메뉴">
            <details data-menu-group="board" ${isBoardPage ? 'open' : ''}>
                <summary>게시판 관리</summary>
                <div class="tree-menu__children">
                    <a href="${contextPath}/board/list"
                       class="${isBoardPage && !isWritePage ? 'is-active' : ''}"
                       ${isBoardPage && !isWritePage ? 'aria-current="page"' : ''}>게시글 목록</a>
                    <a href="${writePath}"
                       class="${isWritePage ? 'is-active' : ''}"
                       ${isWritePage ? 'aria-current="page"' : ''}>새 글 작성</a>
                </div>
            </details>
            <details data-menu-group="member" ${isMemberPage ? 'open' : ''}>
                <summary>회원 관리</summary>
                <div class="tree-menu__children">
                    <a href="${memberUpdatePath}"
                       class="${currentUri eq memberUpdatePath ? 'is-active' : ''}"
                       ${currentUri eq memberUpdatePath ? 'aria-current="page"' : ''}>회원정보 수정</a>
                    <a href="${memberDeletePath}"
                       class="${currentUri eq memberDeletePath ? 'is-active' : ''}"
                       ${currentUri eq memberDeletePath ? 'aria-current="page"' : ''}>회원 탈퇴</a>
                </div>
            </details>
            <details data-menu-group="account" ${currentUri eq dashboardPath ? 'open' : ''}>
                <summary>계정</summary>
                <div class="tree-menu__children">
                    <a href="${dashboardPath}"
                       class="${currentUri eq dashboardPath ? 'is-active' : ''}"
                       ${currentUri eq dashboardPath ? 'aria-current="page"' : ''}>대시보드</a>
                    <a href="${contextPath}/member/logout">로그아웃</a>
                </div>
            </details>
        </nav>
    </aside>
</c:if>
<script src="${pageContext.request.contextPath}/resources/js/menu-state.js"></script>
