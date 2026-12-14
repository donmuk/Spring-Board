package kr.co.controller;
import java.util.*;
import javax.inject.Inject;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.*;
import org.springframework.dao.DataIntegrityViolationException;
import kr.co.service.PermissionManagementService;
import kr.co.vo.MemberVO;
@Controller @RequestMapping("/common/authorization")
public class PermissionManagementController {
 @Inject private PermissionManagementService service;
 private String admin(HttpSession s){MemberVO m=(MemberVO)s.getAttribute("member");String u=m==null?null:m.getUserId();service.requireAdmin(u);return u;}
 private String save(HttpSession s,String token){String actor=admin(s);if(token==null||!token.equals(s.getAttribute("commonCsrf")))throw new SecurityException("저장 확인 정보가 만료되었습니다. 새로고침하세요.");return actor;}
 @RequestMapping(value="/{page}",method=RequestMethod.GET)public String page(@PathVariable String page,HttpSession s,Model m){admin(s);if(!Arrays.asList("chains","roles","functions","role-menus","role-functions","users","favorites").contains(page))throw new IllegalArgumentException("화면이 없습니다.");synchronized(s){if(s.getAttribute("commonCsrf")==null)s.setAttribute("commonCsrf",UUID.randomUUID().toString());}m.addAttribute("permissionPage",page);m.addAttribute("commonCsrf",s.getAttribute("commonCsrf"));return "common/authorization";}
 @RequestMapping(value="/api/bootstrap",method=RequestMethod.GET)@ResponseBody public Object bootstrap(HttpSession s){admin(s);Map<String,Object>d=new LinkedHashMap<String,Object>();d.put("chains",service.chains());d.put("functions",service.functions());return d;}
 @RequestMapping(value="/api/roles",method=RequestMethod.GET)@ResponseBody public Object roles(@RequestParam String chain,HttpSession s){admin(s);return service.roles(chain);}
 @RequestMapping(value="/api/buttons",method=RequestMethod.GET)@ResponseBody public Object buttons(@RequestParam String chain,HttpSession s){admin(s);return service.buttons(chain);}
 @RequestMapping(value="/api/role",method=RequestMethod.GET)@ResponseBody public Object role(@RequestParam String chain,@RequestParam String role,HttpSession s){admin(s);return service.roleDetail(chain,role);}
 @RequestMapping(value="/api/users",method=RequestMethod.GET)@ResponseBody public Object users(@RequestParam(defaultValue="")String q,HttpSession s){admin(s);return service.users(q);}
 @RequestMapping(value="/api/user",method=RequestMethod.GET)@ResponseBody public Object user(@RequestParam String userId,HttpSession s){admin(s);return service.userDetail(userId);}
 @RequestMapping(value="/api/favorites",method=RequestMethod.GET)@ResponseBody public Object favorites(@RequestParam String userId,HttpSession s){admin(s);Map<String,Object>d=service.userDetail(userId);List<Map<String,Object>> menus=new ArrayList<Map<String,Object>>();for(Map<String,Object>c:service.chains())menus.addAll(service.menus((String)c.get("CHAIN_CODE")));d.put("menus",menus);d.put("favorites",service.favorites(userId));return d;}
 @RequestMapping(value="/api/definition/{kind}",method=RequestMethod.POST)@ResponseBody public Object definition(@PathVariable String kind,@RequestBody Map<String,Object>v,@RequestHeader(value="X-Common-CSRF",required=false)String token,HttpSession s){return service.saveDefinition(kind,v,save(s,token));}
 @RequestMapping(value="/api/role-menus",method=RequestMethod.POST)@ResponseBody public Object saveMenus(@RequestBody Map<String,Object>v,@RequestHeader(value="X-Common-CSRF",required=false)String token,HttpSession s){return service.saveRole(v,save(s,token),false);}
 @RequestMapping(value="/api/role-functions",method=RequestMethod.POST)@ResponseBody public Object saveFunctions(@RequestBody Map<String,Object>v,@RequestHeader(value="X-Common-CSRF",required=false)String token,HttpSession s){return service.saveRole(v,save(s,token),true);}
 @RequestMapping(value="/api/buttons",method=RequestMethod.POST)@ResponseBody public Object saveButtons(@RequestBody Map<String,Object>v,@RequestHeader(value="X-Common-CSRF",required=false)String token,HttpSession s){return service.saveButtons(v,save(s,token));}
 @RequestMapping(value="/api/button",method=RequestMethod.POST)@ResponseBody public Object saveButton(@RequestBody Map<String,Object>v,@RequestHeader(value="X-Common-CSRF",required=false)String token,HttpSession s){return service.saveButton(v,save(s,token));}
 @RequestMapping(value="/api/user",method=RequestMethod.POST)@ResponseBody public Object saveUser(@RequestBody Map<String,Object>v,@RequestHeader(value="X-Common-CSRF",required=false)String token,HttpSession s){return service.saveUser(v,save(s,token));}
 @RequestMapping(value="/api/favorites",method=RequestMethod.POST)@ResponseBody public Object saveFavorites(@RequestBody Map<String,Object>v,@RequestHeader(value="X-Common-CSRF",required=false)String token,HttpSession s){String actor=save(s,token);Object user=v.get("userId");if(!(user instanceof String))throw new IllegalArgumentException("사용자를 선택하세요.");return service.saveFavorites((String)user,v,actor);}
 @ExceptionHandler(SecurityException.class)@ResponseBody public ResponseEntity<Map<String,String>> denied(SecurityException e){return error(403,e.getMessage());}
 @ExceptionHandler(IllegalArgumentException.class)@ResponseBody public ResponseEntity<Map<String,String>> invalid(IllegalArgumentException e){return error(400,e.getMessage());}
 @ExceptionHandler(ConcurrentModificationException.class)@ResponseBody public ResponseEntity<Map<String,String>> conflict(ConcurrentModificationException e){return error(409,e.getMessage());}
 @ExceptionHandler(DataIntegrityViolationException.class)@ResponseBody public ResponseEntity<Map<String,String>> duplicate(DataIntegrityViolationException e){return error(409,"중복 코드·업무체인·메뉴·기능 연결을 확인하세요.");}
 private ResponseEntity<Map<String,String>>error(int c,String m){return new ResponseEntity<Map<String,String>>(Collections.singletonMap("message",m),HttpStatus.valueOf(c));}
}
