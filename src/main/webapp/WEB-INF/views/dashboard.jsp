<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>대시보드 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css?v=4">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <div class="app-layout">
        <%@ include file="common/header.jsp" %>

        <div class="app-middle">
            <%@ include file="common/sidebar.jsp" %>

            <main class="workspace">
                <section class="workspace-hero">
                    <p class="eyebrow">Dashboard</p>
                    <h1><c:out value="${member.userId}" />님, 반갑습니다.</h1>
                    <p>왼쪽 트리 메뉴에서 기능을 선택하거나 아래 바로가기를 이용하세요.</p>
                </section>
                <div class="workspace-grid">
                    <section class="workspace-card">
                        <h2>메모 둘러보기</h2>
                        <p>기록한 메모를 확인하고 필요한 내용을 찾아보세요.</p>
                        <div class="button-row"><a class="button button--primary" href="${contextPath}/board/list">목록 열기</a></div>
                    </section>
                    <section class="workspace-card">
                        <h2>새 메모 작성</h2>
                        <p>기억할 내용과 아이디어를 새 메모로 남겨보세요.</p>
                        <div class="button-row"><a class="button button--primary" href="${contextPath}/board/writeView">작성하기</a></div>
                    </section>
                    <section class="workspace-card">
                        <h2>회원정보 관리</h2>
                        <p>현재 계정의 이름과 보안 정보를 확인하고 관리할 수 있습니다.</p>
                        <div class="button-row"><a class="button" href="${contextPath}/member/memberUpdateView">정보 수정</a></div>
                    </section>
                    <section class="workspace-card">
                        <h2>코드악보 조회</h2>
                        <p>등록된 코드악보를 검색하고 연주할 키와 박자를 확인하세요.</p>
                        <div class="button-row">
                            <a class="button" href="${contextPath}/chords">악보 조회</a>
                        </div>
                    </section>
                </div>
            </main>
        </div>

        <footer class="app-footer">
            <div class="app-footer__inner">
                <span>Spring Board</span>
                <span>MEMO 서비스 · 로그인 사용자 전용 화면</span>
            </div>
        </footer>
    </div>
</body>
</html>
