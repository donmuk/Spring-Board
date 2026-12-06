package kr.co.controller;
import java.util.*;
import javax.inject.Inject;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.*;
import org.springframework.dao.DataIntegrityViolationException;
import kr.co.service.*;
import kr.co.vo.MemberVO;
@Controller @RequestMapping("/household")
public class HouseholdController {
 @Inject private HouseholdService service; @Inject private AuthorizationService auth;
 private static final Map<String,String> MENUS=new HashMap<>();static{MENUS.put("income","HOUSEHOLD_INCOME");MENUS.put("expense","HOUSEHOLD_EXPENSE");MENUS.put("transfer","HOUSEHOLD_TRANSFER");MENUS.put("monthly","HOUSEHOLD_MONTHLY");MENUS.put("category","HOUSEHOLD_CATEGORY");MENUS.put("account","HOUSEHOLD_ACCOUNT");MENUS.put("budget","HOUSEHOLD_BUDGET");}
 private String user(HttpSession s,String page){MemberVO m=(MemberVO)s.getAttribute("member");if(m==null||!MENUS.containsKey(page)||!auth.menuAllowed(m.getUserId(),MENUS.get(page)))throw new SecurityException("로그인 및 메뉴 권한을 확인하세요.");return m.getUserId();}
 @RequestMapping(value="/{page}",method=RequestMethod.GET)public String page(@PathVariable String page,HttpSession s,Model model){String u=user(s,page);service.initialize(u);synchronized(s){if(s.getAttribute("ledgerCsrf")==null)s.setAttribute("ledgerCsrf",UUID.randomUUID().toString());}model.addAttribute("ledgerKind",page);model.addAttribute("ledgerCsrf",s.getAttribute("ledgerCsrf"));return "household/ledger";}
 @RequestMapping(value="/api/{page}",method=RequestMethod.GET)@ResponseBody public Object data(@PathVariable String page,@RequestParam String month,HttpSession s){return service.data(user(s,page),month);}
 private String write(HttpSession s,String page,String token){String u=user(s,page);if(token==null||!token.equals(s.getAttribute("ledgerCsrf")))throw new SecurityException("저장 확인 정보가 만료되었습니다. 새로고침하세요.");if(!auth.buttonAllowed(u,"HH_"+page.toUpperCase(Locale.ROOT)+"_SAVE"))throw new SecurityException("저장·삭제 권한이 없습니다.");return u;}
 private String kind(String page,Map<String,Object>v){if(Arrays.asList("income","expense","transfer").contains(page)){v.put("type",page.toUpperCase(Locale.ROOT));return "entry";}if(!Arrays.asList("account","category","budget").contains(page))throw new IllegalArgumentException("이 화면은 조회 전용입니다.");return page;}
 @RequestMapping(value="/api/{page}/save",method=RequestMethod.POST)@ResponseBody public Object save(@PathVariable String page,@RequestHeader(value="X-Ledger-CSRF",required=false)String token,@RequestBody Map<String,Object>v,HttpSession s){String u=write(s,page,token);return service.save(u,kind(page,v),v);}
 @RequestMapping(value="/api/{page}/delete",method=RequestMethod.POST)@ResponseBody public Object delete(@PathVariable String page,@RequestHeader(value="X-Ledger-CSRF",required=false)String token,@RequestBody Map<String,Object>v,HttpSession s){String u=write(s,page,token);String k=kind(page,v);if(k.equals("entry"))service.requireEntryType(u,CommonManagementServiceNumber(v.get("id")),page.toUpperCase(Locale.ROOT));service.delete(u,k,v);return Collections.singletonMap("success",true);}
 private long CommonManagementServiceNumber(Object n){try{return Long.parseLong(String.valueOf(n));}catch(Exception e){throw new IllegalArgumentException("번호를 확인하세요.");}}
 @ExceptionHandler(SecurityException.class)@ResponseBody public ResponseEntity<?>denied(SecurityException e){return error(403,e.getMessage());}
 @ExceptionHandler(IllegalArgumentException.class)@ResponseBody public ResponseEntity<?>invalid(IllegalArgumentException e){return error(400,e.getMessage());}
 @ExceptionHandler(ConcurrentModificationException.class)@ResponseBody public ResponseEntity<?>conflict(ConcurrentModificationException e){return error(409,e.getMessage());}
 @ExceptionHandler(DataIntegrityViolationException.class)@ResponseBody public ResponseEntity<?>duplicate(DataIntegrityViolationException e){return error(409,"중복된 이름·월별 예산 또는 연결된 데이터를 확인하세요.");}
 private ResponseEntity<?>error(int n,String message){return new ResponseEntity<Map<String,String>>(Collections.singletonMap("message",message),HttpStatus.valueOf(n));}
}
