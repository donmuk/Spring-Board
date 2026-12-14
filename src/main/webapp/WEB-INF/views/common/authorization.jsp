<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html><html lang="ko"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>권한관리 | Toy Project</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4"><link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/common-management.css?v=3"><link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/authorization.css?v=1">
<%@ include file="vendor.jsp" %><script src="${pageContext.request.contextPath}/resources/js/authorization.js?v=1" defer></script></head><body>
<%@ include file="header.jsp" %><%@ include file="sidebar.jsp" %>
<main class="page-shell page-shell--with-sidebar" id="authorization-app" data-page="${permissionPage}" data-base="${pageContext.request.contextPath}/common/authorization/api" data-csrf="<c:out value='${commonCsrf}'/>">
<div class="page-heading"><h1 id="authorization-title">권한관리</h1><p id="authorization-description"></p></div>
<section class="panel panel__body auth-filter"><div id="authorization-filters" class="auth-filter__fields"></div><div class="button-row"><button class="button" id="authorization-reload" type="button">조회</button><button class="button button--primary" id="authorization-save" data-button-code="COMMON_AUTH_SAVE" type="button">저장</button><button class="button" id="authorization-new" data-button-code="COMMON_AUTH_SAVE" type="button" hidden>행 추가</button></div></section>
<p id="authorization-status" role="status" aria-live="polite"></p><div id="authorization-content"></div>
</main></body></html>
