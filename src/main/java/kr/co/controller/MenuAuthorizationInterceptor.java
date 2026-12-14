package kr.co.controller;
import javax.inject.Inject;
import javax.servlet.http.*;
import org.springframework.web.servlet.handler.HandlerInterceptorAdapter;
import kr.co.service.AuthorizationService;
import kr.co.vo.MemberVO;
public class MenuAuthorizationInterceptor extends HandlerInterceptorAdapter {
 @Inject private AuthorizationService auth;
 @Override public boolean preHandle(HttpServletRequest request,HttpServletResponse response,Object handler)throws Exception{
  String path=new org.springframework.web.util.UrlPathHelper().getPathWithinApplication(request).replaceAll("/+","/").replaceAll("/+$",""),menu=null,button=null;
  if(handler instanceof org.springframework.web.method.HandlerMethod){
   org.springframework.web.method.HandlerMethod method=(org.springframework.web.method.HandlerMethod)handler;String name=method.getMethod().getName();Class<?> type=method.getBeanType();
   if(BoardController.class.isAssignableFrom(type))path="/board/"+name;
   else if(ChordSheetController.class.isAssignableFrom(type)){
    if(name.equals("list"))path="/chords";else if(name.equals("view"))path="/chords/view";else if(name.equals("admin"))path="/chords/admin";
    else if(name.equals("sheets"))path="/chords/api/sheets";else if(name.equals("sheet"))path="/chords/api/sheets/1";else if(name.equals("adminSheets"))path="/chords/api/admin/sheets";else if(name.equals("adminSheet"))path="/chords/api/admin/sheets/1";else if(name.equals("save"))path="/chords/api/admin/save";
   }
   else if(CommonManagementController.class.isAssignableFrom(type)){
    path="/common/"+name;
    if(!name.endsWith("Page"))path="/common/api/"+(name.equals("savePermissions")?"permissions/save":name.equals("saveGroup")||name.equals("saveDetail")?"code/save":name.equals("saveMenu")?"menus/save":name);
   }
  }
  if(path.startsWith("/board/")){menu="MEMO";String action=path.substring(7);if(action.equals("write")||action.equals("writeView"))button="MEMO_CREATE";else if(action.equals("update")||action.equals("updateView"))button="MEMO_UPDATE";else if(action.equals("delete"))button="MEMO_DELETE";else if(action.equals("replyWrite"))button="MEMO_REPLY_CREATE";else if(action.equals("replyUpdate")||action.equals("replyUpdateView"))button="MEMO_REPLY_UPDATE";else if(action.equals("replyDelete")||action.equals("replyDeleteView"))button="MEMO_REPLY_DELETE";else if(action.equals("fileDown"))button="MEMO_DOWNLOAD";}
  if(path.equals("/chords")||path.startsWith("/chords/")){boolean admin=path.equals("/chords/admin")||path.startsWith("/chords/api/admin/");menu=admin?"CHORD_ADMIN":"CHORD_LIST";if(path.equals("/chords/api/admin/save"))button="CHORD_SAVE";else if(path.matches("/chords/api/admin/sheets/[0-9]+"))button="CHORD_EDIT";else if(path.equals("/chords/view")||path.matches("/chords/api/sheets/[0-9]+"))button="CHORD_VIEW";}
  boolean common=path.startsWith("/common/");if(menu==null&&!common)return true;
  MemberVO member=(MemberVO)request.getSession().getAttribute("member");String user=member==null?null:member.getUserId();
  boolean allowed=user!=null&&(common?(auth.isSystemAdmin(user)&&auth.isAccountActive(user)):auth.menuAllowed(user,menu));
  if(common&&request.getMethod().equals("POST")){button=(path.contains("/permissions/")||path.contains("/authorization/"))?"COMMON_AUTH_SAVE":path.contains("/code/")?"COMMON_CODE_SAVE":"COMMON_MENU_SAVE";}
  if(allowed&&button!=null)allowed=auth.buttonAllowed(user,button);
  if(allowed)return true;
  if(path.contains("/api/")){response.setStatus(user==null?401:403);response.setContentType("application/json;charset=UTF-8");response.getWriter().write("{\"message\":\""+(user==null?"다시 로그인해 주세요.":"이 메뉴 또는 버튼의 사용 권한이 없습니다.")+"\"}");}
  else if(user==null)response.sendRedirect(request.getContextPath()+"/");else response.sendError(403,"이 메뉴 또는 버튼의 사용 권한이 없습니다.");return false;
 }
}
