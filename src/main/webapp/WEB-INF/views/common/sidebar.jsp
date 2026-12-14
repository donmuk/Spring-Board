<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<c:if test="${member != null}"><c:set var="contextPath" value="${pageContext.request.contextPath}" />
<aside class="global-sidebar" aria-label="좌측 메뉴"><nav class="tree-menu" id="global-menu" aria-label="메뉴">

<c:if test="${not empty favoriteMenus}"><details class="tree-menu__group"><summary class="tree-menu__group-title">즐겨찾기</summary><div class="tree-menu__children"><c:forEach items="${favoriteMenus}" var="favorite"><c:url var="favoriteUrl" value="${favorite.MENU_URL}"/><a class="tree-menu__link" href="${favoriteUrl}" data-workspace-menu data-menu-title="<c:out value='${favorite.MENU_NAME}'/>"><c:out value="${favorite.MENU_NAME}"/></a></c:forEach></div></details></c:if>
<c:forEach items="${navigationMenus}" var="menu1"><c:choose>
<c:when test="${menu1.type eq 'GROUP'}">
<details class="tree-menu__group"><summary class="tree-menu__group-title"><c:out value="${menu1.name}" /></summary><div class="tree-menu__children">
<c:forEach items="${menu1.children}" var="menu2"><c:choose>
<c:when test="${menu2.type eq 'GROUP'}">
<details class="tree-menu__group"><summary class="tree-menu__group-title"><c:out value="${menu2.name}" /></summary><div class="tree-menu__children">
<c:forEach items="${menu2.children}" var="menu3"><c:choose>
<c:when test="${menu3.type eq 'GROUP'}">
<details class="tree-menu__group"><summary class="tree-menu__group-title"><c:out value="${menu3.name}" /></summary><div class="tree-menu__children">
</div></details></c:when><c:otherwise>
<c:url var="menuUrl3" value="${menu3.url}" /><a class="tree-menu__link" href="${menuUrl3}" data-workspace-menu data-menu-title="<c:out value='${menu3.name}' />"><c:out value="${menu3.name}" /></a>
</c:otherwise></c:choose></c:forEach>
</div></details></c:when><c:otherwise>
<c:url var="menuUrl2" value="${menu2.url}" /><a class="tree-menu__link" href="${menuUrl2}" data-workspace-menu data-menu-title="<c:out value='${menu2.name}' />"><c:out value="${menu2.name}" /></a>
</c:otherwise></c:choose></c:forEach>
</div></details></c:when><c:otherwise>
<c:url var="menuUrl1" value="${menu1.url}" /><a class="tree-menu__link" href="${menuUrl1}" data-workspace-menu data-menu-title="<c:out value='${menu1.name}' />"><c:out value="${menu1.name}" /></a>
</c:otherwise></c:choose></c:forEach>
</nav></aside><button class="global-sidebar__toggle" type="button" aria-controls="global-menu" aria-expanded="true" aria-label="메뉴 접기" title="메뉴 접기"><svg viewBox="0 0 24 24" aria-hidden="true"><path d="m14.5 5-7 7 7 7" /></svg></button></c:if>
<script src="${pageContext.request.contextPath}/resources/js/menu-state.js?v=4"></script>
