<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<header class="global-header">
    <a class="brand" href="${contextPath}/">Toy Project</a>
    <div class="global-header__actions">
        <c:if test="${member != null}">
            <div class="global-header__account">
                <button class="global-header__user" type="button" aria-expanded="false"
                        aria-controls="global-account-menu">
                    <strong><c:out value="${member.userId}" /></strong>
                </button>
                <span class="global-header__greeting">님, 안녕하세요.</span>
                <nav class="global-account-menu" id="global-account-menu" aria-label="회원 메뉴" hidden>
                    <a href="${contextPath}/member/memberUpdateView">회원정보 관리</a>

                    <a href="${contextPath}/member/logout">로그아웃</a>
                </nav>
            </div>
        </c:if>


    </div>
</header>
<div class="global-header-spacer" aria-hidden="true"></div>
<script src="${contextPath}/resources/js/account-menu.js?v=2" defer></script>

<c:if test="${member != null}">
    <span id="workspace-config" hidden data-context="${pageContext.request.contextPath}" data-user="<c:out value='${member.userId}' />"></span>
    <link rel="stylesheet" href="${contextPath}/resources/css/workspace-tabs.css?v=4">
    <script src="${contextPath}/resources/js/workspace-tab-policy.js?v=6"></script>
    <script src="${contextPath}/resources/js/workspace-tabs.js?v=4" defer></script>
</c:if>

<c:if test="${member != null}"><div hidden id="button-permissions"><c:forEach items="${buttonPermissions}" var="permission"><c:if test="${not permission.value}"><span data-denied-button="<c:out value='${permission.key}' />"></span></c:if></c:forEach></div><script src="${contextPath}/resources/js/button-permissions.js?v=1" defer></script></c:if>
