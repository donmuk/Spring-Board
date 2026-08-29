<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<header class="global-header">
    <a class="brand" href="${contextPath}/">Spring Board</a>
    <div class="global-header__actions">
        <span class="global-header__user"><strong><c:out value="${member.userId}" /></strong>님, 안녕하세요.</span>
        <a class="button button--small" href="${contextPath}/">대시보드</a>
        <a class="button button--small" href="${contextPath}/member/logout">로그아웃</a>
    </div>
</header>
<div class="global-header-spacer" aria-hidden="true"></div>
