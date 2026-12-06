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
@Controller @RequestMapping("/schedule") public class ScheduleController {
 @Inject private ScheduleService service;@Inject private AuthorizationService auth;
 private String user(HttpSession s,String page){MemberVO m=(MemberVO)s.getAttribute("member");String code=page.equals("calendar")?"SCHEDULE_CALENDAR":page.equals("tasks")?"SCHEDULE_TASKS":page.equals("repeat")?"SCHEDULE_REPEAT":null;if(m==null||code==null||!auth.menuAllowed(m.getUserId(),code))throw new SecurityException("로그인 및 메뉴 권한을 확인하세요.");return m.getUserId();}
 private String write(HttpSession s,String page,String token){String u=user(s,page);if(token==null||!token.equals(s.getAttribute("scheduleCsrf")))throw new SecurityException("저장 확인 정보가 만료되었습니다. 새로고침하세요.");if(!auth.buttonAllowed(u,"SC_"+page.toUpperCase(Locale.ROOT)+"_SAVE"))throw new SecurityException("일정 등록·수정·삭제 권한이 없습니다.");return u;}
 @RequestMapping(value="/{page}",method=RequestMethod.GET)public String page(@PathVariable String page,HttpSession s,Model m){user(s,page);synchronized(s){if(s.getAttribute("scheduleCsrf")==null)s.setAttribute("scheduleCsrf",UUID.randomUUID().toString());}m.addAttribute("scheduleKind",page);m.addAttribute("scheduleCsrf",s.getAttribute("scheduleCsrf"));return "schedule/management";}
 @RequestMapping(value="/api/calendar/events",method=RequestMethod.GET)@ResponseBody public Object events(@RequestParam String start,@RequestParam String end,HttpSession s){return service.calendar(user(s,"calendar"),start,end);}
 @RequestMapping(value="/api/{page}/items",method=RequestMethod.GET)@ResponseBody public Object items(@PathVariable String page,HttpSession s){String u=user(s,page);if(page.equals("tasks"))return service.tasks(u);if(page.equals("repeat"))return service.series(u);throw new IllegalArgumentException("조회 화면을 확인하세요.");}
 @RequestMapping(value="/api/{page}/event",method=RequestMethod.GET)@ResponseBody public Object event(@PathVariable String page,@RequestParam long id,HttpSession s){if(page.equals("tasks"))throw new IllegalArgumentException("일정 화면을 선택하세요.");Map<String,Object>v=service.event(user(s,page),id);if(page.equals("repeat")&&v.get("REPEAT_KIND").equals("NONE"))throw new SecurityException("반복일정만 조회할 수 있습니다.");return v;}
 @RequestMapping(value="/api/{page}/save",method=RequestMethod.POST)@ResponseBody public Object save(@PathVariable String page,@RequestHeader(value="X-Schedule-CSRF",required=false)String token,@RequestBody Map<String,Object>v,HttpSession s){String u=write(s,page,token);return page.equals("tasks")?service.saveTask(u,v):service.saveEvent(u,v,page.equals("repeat"));}
 private long number(Object n){try{return Long.parseLong(String.valueOf(n));}catch(Exception e){throw new IllegalArgumentException("번호를 확인하세요.");}}
 @RequestMapping(value="/api/{page}/delete",method=RequestMethod.POST)@ResponseBody public Object delete(@PathVariable String page,@RequestHeader(value="X-Schedule-CSRF",required=false)String token,@RequestBody Map<String,Object>v,HttpSession s){String u=write(s,page,token);if(page.equals("tasks"))service.deleteTask(u,number(v.get("id")),number(v.get("versionNo")));else service.deleteEvent(u,number(v.get("id")),number(v.get("versionNo")),page.equals("repeat"));return Collections.singletonMap("success",true);}
 @RequestMapping(value="/api/{page}/exclude",method=RequestMethod.POST)@ResponseBody public Object exclude(@PathVariable String page,@RequestHeader(value="X-Schedule-CSRF",required=false)String token,@RequestBody Map<String,Object>v,HttpSession s){String u=write(s,page,token);if(page.equals("tasks"))throw new IllegalArgumentException("반복일정을 선택하세요.");service.exclude(u,v,page.equals("repeat"));return Collections.singletonMap("success",true);}
 @ExceptionHandler(SecurityException.class)@ResponseBody public ResponseEntity<?>denied(SecurityException e){return error(403,e.getMessage());}
 @ExceptionHandler(IllegalArgumentException.class)@ResponseBody public ResponseEntity<?>invalid(IllegalArgumentException e){return error(400,e.getMessage());}
 @ExceptionHandler(ConcurrentModificationException.class)@ResponseBody public ResponseEntity<?>conflict(ConcurrentModificationException e){return error(409,e.getMessage());}
 @ExceptionHandler(DataIntegrityViolationException.class)@ResponseBody public ResponseEntity<?>integrity(DataIntegrityViolationException e){return error(409,"연결된 일정·입력 길이·중복 날짜를 확인하세요.");}
 private ResponseEntity<?>error(int n,String msg){return new ResponseEntity<Map<String,String>>(Collections.singletonMap("message",msg),HttpStatus.valueOf(n));}
}
