package kr.co.controller;
import java.util.*;
import javax.inject.Inject;
import javax.servlet.http.HttpSession;
import org.springframework.web.bind.annotation.*;
import kr.co.service.NavigationMenuService;
import kr.co.service.AuthorizationService;
import kr.co.vo.*;
@ControllerAdvice
public class NavigationAdvice {
 @Inject private NavigationMenuService menus;
 @Inject private AuthorizationService auth;
 @Inject private kr.co.service.PermissionManagementService permissions;
 @ModelAttribute("favoriteMenus") public List<Map<String,Object>> favorites(HttpSession s){MemberVO m=(MemberVO)s.getAttribute("member");return m==null?Collections.<Map<String,Object>>emptyList():permissions.favorites(m.getUserId());}
 @ModelAttribute("buttonPermissions") public Map<String,Boolean>buttons(HttpSession session){MemberVO m=(MemberVO)session.getAttribute("member");return auth.buttons(m==null?null:m.getUserId());}
 @ModelAttribute("navigationMenus")
 public List<NavigationMenu> navigation(HttpSession session){MemberVO member=(MemberVO)session.getAttribute("member");return member==null?Collections.<NavigationMenu>emptyList():menus.tree(member.getUserId());}
}
