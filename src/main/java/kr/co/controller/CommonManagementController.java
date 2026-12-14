package kr.co.controller;
import java.util.*;
import javax.inject.Inject;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.*;
import org.springframework.dao.DataIntegrityViolationException;
import kr.co.service.CommonManagementService;
import kr.co.vo.MemberVO;
@Controller @RequestMapping("/common")
public class CommonManagementController {
 @Inject private CommonManagementService service;
 private String user(HttpSession session){MemberVO m=(MemberVO)session.getAttribute("member");if(m==null)throw new SecurityException("다시 로그인해 주세요.");service.requireAdmin(m.getUserId());return m.getUserId();}
 private String page(String kind,HttpSession session,Model model){user(session);synchronized(session){if(session.getAttribute("commonCsrf")==null)session.setAttribute("commonCsrf",UUID.randomUUID().toString());}model.addAttribute("commonKind",kind);model.addAttribute("commonCsrf",session.getAttribute("commonCsrf"));return "common/management";}
 @RequestMapping(value="/menus",method=RequestMethod.GET)public String menusPage(HttpSession s,Model m){return page("menus",s,m);}
 @RequestMapping(value="/permissions",method=RequestMethod.GET)public String permissionsPage(HttpSession s,Model m){return page("permissions",s,m);}
 @RequestMapping(value="/codes",method=RequestMethod.GET)public String codesPage(HttpSession s,Model m){return page("codes",s,m);}
 private String saveUser(HttpSession s,String token){String actor=user(s);if(token==null||!token.equals(s.getAttribute("commonCsrf")))throw new SecurityException("저장 확인 정보가 만료되었습니다. 화면을 새로고침해 주세요.");return actor;}
 @RequestMapping(value="/api/chains",method=RequestMethod.GET)@ResponseBody public Object chains(HttpSession s){user(s);return service.chains();}
 @RequestMapping(value="/api/menus",method=RequestMethod.GET)@ResponseBody public Object menus(HttpSession s){user(s);return service.menus();}
 @RequestMapping(value="/api/users",method=RequestMethod.GET)@ResponseBody public Object users(HttpSession s){user(s);return service.users();}
 @RequestMapping(value="/api/menus/save",method=RequestMethod.POST)@ResponseBody public Object saveMenu(HttpSession s,@RequestHeader(value="X-Common-CSRF",required=false)String token,@RequestBody Map<String,Object>v){return service.saveMenu(v,saveUser(s,token));}
 @RequestMapping(value="/api/permissions",method=RequestMethod.GET)@ResponseBody public Object permissions(HttpSession s,@RequestParam String userId){user(s);return service.permissions(userId);}
 @RequestMapping(value="/api/permissions/save",method=RequestMethod.POST)@ResponseBody public Object savePermissions(HttpSession s,@RequestHeader(value="X-Common-CSRF",required=false)String token,@RequestBody Map<String,Object>v){return service.savePermissions(v,saveUser(s,token));}
 @RequestMapping(value="/api/code/groups",method=RequestMethod.GET)@ResponseBody public Object groups(HttpSession s){user(s);return service.groups();}
 @RequestMapping(value="/api/code/details",method=RequestMethod.GET)@ResponseBody public Object details(HttpSession s,@RequestParam String group){user(s);return service.details(group);}
 @RequestMapping(value="/api/code/groups/save",method=RequestMethod.POST)@ResponseBody public Object saveGroup(HttpSession s,@RequestHeader(value="X-Common-CSRF",required=false)String token,@RequestBody Map<String,Object>v){return service.saveCode(v,saveUser(s,token),false);}
 @RequestMapping(value="/api/code/details/save",method=RequestMethod.POST)@ResponseBody public Object saveDetail(HttpSession s,@RequestHeader(value="X-Common-CSRF",required=false)String token,@RequestBody Map<String,Object>v){return service.saveCode(v,saveUser(s,token),true);}
 @ExceptionHandler(SecurityException.class)@ResponseBody public ResponseEntity<Map<String,String>> denied(SecurityException e){return error(403,e.getMessage());}
 @ExceptionHandler(IllegalArgumentException.class)@ResponseBody public ResponseEntity<Map<String,String>> invalid(IllegalArgumentException e){return error(400,e.getMessage());}
 @ExceptionHandler(ConcurrentModificationException.class)@ResponseBody public ResponseEntity<Map<String,String>> conflict(ConcurrentModificationException e){return error(409,e.getMessage());}
 @ExceptionHandler(DataIntegrityViolationException.class)@ResponseBody public ResponseEntity<Map<String,String>> duplicate(DataIntegrityViolationException e){return error(409,"중복 코드 또는 상하위 연결 정보를 확인해 주세요.");}
 private ResponseEntity<Map<String,String>>error(int code,String message){return new ResponseEntity<Map<String,String>>(Collections.singletonMap("message",message),HttpStatus.valueOf(code));}
}
