<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>대시보드 | Spring Board</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/app.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/layout.css">
</head>
<body>
    <c:set var="contextPath" value="${pageContext.request.contextPath}" />
    <div class="app-layout">
        <header class="app-header">
            <div class="app-header__inner">
                <a class="brand" href="${contextPath}/">Spring Board</a>
                <div class="app-user">
                    <span><strong><c:out value="${member.userId}" /></strong>님, 안녕하세요.</span>
                    <a class="button button--small" href="${contextPath}/member/logout">로그아웃</a>
                </div>
            </div>
        </header>

        <div class="app-middle">
            <aside class="sidebar" aria-labelledby="menu-title">
                <h2 class="sidebar__title" id="menu-title">메뉴</h2>
                <nav class="tree-menu" aria-label="서비스 메뉴">
                    <details open>
                        <summary>게시판 관리</summary>
                        <div class="tree-menu__children">
                            <a href="${contextPath}/board/list">게시글 목록</a>
                            <a href="${contextPath}/board/writeView">새 글 작성</a>
                        </div>
                    </details>
                    <details>
                        <summary>회원 관리</summary>
                        <div class="tree-menu__children">
                            <a href="${contextPath}/member/memberUpdateView">회원정보 수정</a>
                            <a href="${contextPath}/member/memberDeleteView">회원 탈퇴</a>
                        </div>
                    </details>
                    <details>
                        <summary>계정</summary>
                        <div class="tree-menu__children">
                            <a href="${contextPath}/">대시보드</a>
                            <a href="${contextPath}/member/logout">로그아웃</a>
                        </div>
                    </details>
                </nav>
            </aside>

            <main class="workspace">
                <section class="workspace-hero">
                    <p class="eyebrow">Dashboard</p>
                    <h1><c:out value="${member.userId}" />님, 반갑습니다.</h1>
                    <p>왼쪽 트리 메뉴에서 기능을 선택하거나 아래 바로가기를 이용하세요.</p>
                </section>
                <div class="workspace-grid">
                    <section class="workspace-card">
                        <h2>게시글 둘러보기</h2>
                        <p>새로운 게시글을 읽고 다른 회원들과 의견을 나눠보세요.</p>
                        <div class="button-row"><a class="button button--primary" href="${contextPath}/board/list">목록 열기</a></div>
                    </section>
                    <section class="workspace-card">
                        <h2>새 글 작성</h2>
                        <p>공유하고 싶은 이야기나 정보를 새로운 게시글로 작성하세요.</p>
                        <div class="button-row"><a class="button button--primary" href="${contextPath}/board/writeView">작성하기</a></div>
                    </section>
                    <section class="workspace-card">
                        <h2>회원정보 관리</h2>
                        <p>현재 계정의 이름과 보안 정보를 확인하고 관리할 수 있습니다.</p>
                        <div class="button-row"><a class="button" href="${contextPath}/member/memberUpdateView">정보 수정</a></div>
                    </section>
                    <section class="workspace-card">
                        <h2>계정 관리</h2>
                        <p>서비스 이용을 마치거나 계정을 삭제하는 메뉴로 이동합니다.</p>
                        <div class="button-row">
                            <a class="button" href="${contextPath}/member/logout">로그아웃</a>
                            <a class="button button--danger" href="${contextPath}/member/memberDeleteView">회원 탈퇴</a>
                        </div>
                    </section>
                </div>
            </main>
        </div>

        <footer class="app-footer">
            <div class="app-footer__inner">
                <span>Spring Board</span>
                <span>게시판 서비스 · 로그인 사용자 전용 화면</span>
            </div>
        </footer>
    </div>
</body>
</html>
