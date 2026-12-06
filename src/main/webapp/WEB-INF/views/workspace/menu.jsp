<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html><html lang="ko"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title><c:out value="${selectedMenu.name}" /> | Spring Board</title><link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css"><link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4"></head><body>
<%@ include file="../common/header.jsp" %><%@ include file="../common/sidebar.jsp" %>
<main class="page-shell page-shell--with-sidebar"><div class="page-heading"><h1><c:out value="${selectedMenu.name}" /></h1><p><c:out value="${selectedMenu.description}" /></p></div>
<section class="panel panel__body"><h2>업무 메뉴 구성</h2><p>메뉴 정보는 DB에서 불러왔습니다. 이 업무의 상세 조회·등록 기능은 아직 구현 전입니다.</p><p class="field-hint">메뉴 코드: <c:out value="${selectedMenu.code}" /> · <c:out value="${selectedMenu.depth}" />단계</p></section></main></body></html>
