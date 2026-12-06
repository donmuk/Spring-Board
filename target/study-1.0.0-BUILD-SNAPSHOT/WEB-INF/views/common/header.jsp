<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:set var="contextPath" value="${pageContext.request.contextPath}" />
<header class="global-header">
    <a class="brand" href="${contextPath}/">Home</a>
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
                    <a href="${contextPath}/member/memberUpdateView#password-change">비밀번호 변경</a>
                    <a href="${contextPath}/member/memberDeleteView">회원 탈퇴</a>
                </nav>
            </div>
        </c:if>
        <a class="button button--small" href="${contextPath}/">대시보드</a>
        <a class="button button--small" href="${contextPath}/member/logout">로그아웃</a>
    </div>
</header>
<div class="global-header-spacer" aria-hidden="true"></div>
<script src="${contextPath}/resources/js/account-menu.js?v=1" defer></script>
