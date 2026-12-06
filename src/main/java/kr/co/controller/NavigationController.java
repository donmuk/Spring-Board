package kr.co.controller;
import java.util.*;
import javax.inject.Inject;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.ui.Model;
import org.springframework.http.HttpStatus;
import kr.co.service.NavigationMenuService;
import kr.co.vo.*;
@Controller
public class NavigationController {
 @Inject private NavigationMenuService menus;
 @RequestMapping(value="/workspace/menu/{id}",method=RequestMethod.GET)
 public String page(@PathVariable long id,HttpSession session,Model model){
  MemberVO member=(MemberVO)session.getAttribute("member");if(member==null)return "redirect:/";
  NavigationMenu menu=menus.find(menus.tree(member.getUserId()),id);if(menu==null)throw new MenuNotFound();
  model.addAttribute("selectedMenu",menu);return "workspace/menu";
 }
 @ResponseStatus(HttpStatus.NOT_FOUND)public static class MenuNotFound extends RuntimeException{private static final long serialVersionUID=1L;}
}
