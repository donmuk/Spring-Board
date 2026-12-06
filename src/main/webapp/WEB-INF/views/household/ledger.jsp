<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html><html lang="ko"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>가계부 | Toy Project</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4">
<%@ include file="../common/vendor.jsp" %><script src="${pageContext.request.contextPath}/resources/js/household.js?v=1" defer></script></head><body>
<%@ include file="../common/header.jsp" %><%@ include file="../common/sidebar.jsp" %>
<main class="page-shell page-shell--with-sidebar" id="ledger-app" data-kind="${ledgerKind}" data-base="${pageContext.request.contextPath}/household/api/" data-csrf="<c:out value='${ledgerCsrf}' />">
<div class="page-heading"><h1 id="ledger-title">가계부</h1><p id="ledger-description"></p></div>
<div class="ledger-toolbar"><div class="field"><label for="ledger-month">조회 월</label><input type="month" class="input" id="ledger-month" required></div><div class="field"><label for="ledger-search">검색</label><input type="search" class="input" id="ledger-search" placeholder="메모·계좌·분류 검색"></div><button class="button" type="button" id="ledger-reload">조회</button><button class="button" type="button" id="ledger-export">CSV 다운로드</button></div>
<p id="ledger-status" class="ledger-status" role="status" aria-live="polite"></p>
<div class="ledger-summary" id="ledger-summary"><article><p>월 수입</p><strong id="sum-income" class="income">0원</strong></article><article><p>월 지출</p><strong id="sum-expense" class="expense">0원</strong></article><article><p>월 수지</p><strong id="sum-net">0원</strong></article><article><p>총 계좌 잔액</p><strong id="sum-balance">0원</strong></article></div>
<section class="panel panel__body ledger-panel" id="ledger-editor"><div class="management-heading"><h2 id="ledger-form-title">새 내역</h2></div><form id="ledger-form" class="ledger-form"></form></section>
<div class="ledger-charts" id="ledger-charts" hidden><section class="panel panel__body"><h2>분류별 지출</h2><div class="ledger-chart"><canvas id="spend-chart" aria-label="분류별 지출 차트" role="img"></canvas></div></section><section class="panel panel__body"><h2>최근 6개월 수입·지출</h2><div class="ledger-chart"><canvas id="trend-chart" aria-label="월별 수입·지출 차트" role="img"></canvas></div></section></div>
<section class="panel panel__body ledger-panel"><h2 id="ledger-grid-title">내역</h2><p class="field-hint" id="ledger-grid-hint">행을 선택하면 수정할 수 있습니다. 금액은 원 단위입니다.</p><div id="ledger-grid"></div></section>
</main></body></html>
