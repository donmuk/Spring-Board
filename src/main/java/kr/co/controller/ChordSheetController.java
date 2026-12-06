package kr.co.controller;
import java.util.*;
import javax.inject.Inject;
import javax.servlet.http.HttpSession;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.*;
import kr.co.service.ChordSheetService;
import kr.co.vo.*;
@Controller
@RequestMapping("/chords")
public class ChordSheetController {
 @Inject private ChordSheetService service;
 @RequestMapping(method=RequestMethod.GET)public String list(){return "chords/list";}
 @RequestMapping(value="/view",method=RequestMethod.GET)public String view(){return "chords/view";}
 @RequestMapping(value="/admin",method=RequestMethod.GET)public String admin(HttpSession session,Model model){
  MemberVO member=(MemberVO)session.getAttribute("member");if(member==null)return "redirect:/";requireAdmin(session);
  synchronized(session){if(session.getAttribute("chordCsrf")==null)session.setAttribute("chordCsrf",UUID.randomUUID().toString());}
  model.addAttribute("chordCsrf",session.getAttribute("chordCsrf"));return "chords/admin";
 }
 private String requireAdmin(HttpSession session){MemberVO m=(MemberVO)session.getAttribute("member");if(m==null)throw new ApiException(401,"다시 로그인해 주세요.");if(!service.isAdmin(m.getUserId()))throw new ApiException(403,"코드악보 관리자 권한이 필요합니다.");return m.getUserId();}
 @RequestMapping(value="/api/sheets",method=RequestMethod.GET)@ResponseBody
 public Map<String,Object> sheets(@RequestParam(defaultValue="")String keyword,@RequestParam(defaultValue="1")int page){return service.list(keyword,page,false);}
 @RequestMapping(value="/api/sheets/{id}",method=RequestMethod.GET)@ResponseBody
 public ChordSheetVO sheet(@PathVariable long id){ChordSheetVO v=service.get(id,false);if(v==null)throw new ApiException(404,"공개된 악보를 찾을 수 없습니다.");return v;}
 @RequestMapping(value="/api/admin/sheets",method=RequestMethod.GET)@ResponseBody
 public Map<String,Object> adminSheets(HttpSession session,@RequestParam(defaultValue="")String keyword,@RequestParam(defaultValue="1")int page){requireAdmin(session);return service.list(keyword,page,true);}
 @RequestMapping(value="/api/admin/sheets/{id}",method=RequestMethod.GET)@ResponseBody
 public ChordSheetVO adminSheet(HttpSession session,@PathVariable long id){requireAdmin(session);ChordSheetVO v=service.get(id,true);if(v==null)throw new ApiException(404,"악보를 찾을 수 없습니다.");return v;}
 @RequestMapping(value="/api/admin/save",method=RequestMethod.POST)@ResponseBody
 public ChordSheetVO save(HttpSession session,@RequestHeader(value="X-Chord-CSRF",required=false)String token,@RequestBody ChordSheetVO sheet){
  String user=requireAdmin(session);Object expected=session.getAttribute("chordCsrf");if(expected==null||!expected.equals(token))throw new ApiException(403,"저장 확인 정보가 만료되었습니다. 화면을 새로고침해 주세요.");return service.save(sheet,user);
 }
 @ExceptionHandler(ApiException.class)@ResponseBody public ResponseEntity<Map<String,String>> apiError(ApiException e){return error(e.status,e.getMessage());}
 @ExceptionHandler(IllegalArgumentException.class)@ResponseBody public ResponseEntity<Map<String,String>> validation(IllegalArgumentException e){return error(400,e.getMessage());}
 @ExceptionHandler(ConcurrentModificationException.class)@ResponseBody public ResponseEntity<Map<String,String>> conflict(ConcurrentModificationException e){return error(409,e.getMessage());}
 @ExceptionHandler(SecurityException.class)@ResponseBody public ResponseEntity<Map<String,String>> denied(SecurityException e){return error(403,e.getMessage());}
 private ResponseEntity<Map<String,String>> error(int status,String message){return new ResponseEntity<Map<String,String>>(Collections.singletonMap("message",message),HttpStatus.valueOf(status));}
 static class ApiException extends RuntimeException{private static final long serialVersionUID=1L;final int status;ApiException(int status,String message){super(message);this.status=status;}}
}
