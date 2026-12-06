<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<nav class="site-nav" aria-label="MEMO 메뉴">
    <c:if test="${member != null}">
        <span class="site-nav__user"><c:out value="${member.userId}" />님, 안녕하세요.</span>
    </c:if>
    <a href="${contextPath}/board/list">목록</a>
    <a data-button-code="MEMO_CREATE" href="${contextPath}/board/writeView">글 작성</a>
    <c:choose>
        <c:when test="${member != null}">
            <a href="${contextPath}/member/memberUpdateView">회원정보</a>
            <a href="${contextPath}/member/logout">로그아웃</a>
        </c:when>
        <c:otherwise>
            <a href="${contextPath}/">로그인</a>
        </c:otherwise>
    </c:choose>
</nav>
