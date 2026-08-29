<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:if test="${member != null}">
    <aside class="global-sidebar" aria-labelledby="global-menu-title">
        <h2 class="global-sidebar__title" id="global-menu-title">메뉴</h2>
        <nav class="tree-menu" aria-label="서비스 메뉴">
            <details open>
                <summary>게시판 관리</summary>
                <div class="tree-menu__children">
                    <a href="${pageContext.request.contextPath}/board/list">게시글 목록</a>
                    <a href="${pageContext.request.contextPath}/board/writeView">새 글 작성</a>
                </div>
            </details>
            <details>
                <summary>회원 관리</summary>
                <div class="tree-menu__children">
                    <a href="${pageContext.request.contextPath}/member/memberUpdateView">회원정보 수정</a>
                    <a href="${pageContext.request.contextPath}/member/memberDeleteView">회원 탈퇴</a>
                </div>
            </details>
            <details>
                <summary>계정</summary>
                <div class="tree-menu__children">
                    <a href="${pageContext.request.contextPath}/">대시보드</a>
                    <a href="${pageContext.request.contextPath}/member/logout">로그아웃</a>
                </div>
            </details>
        </nav>
    </aside>
</c:if>
