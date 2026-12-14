import org.junit.*;
import static org.junit.Assert.*;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.mock.web.*;
import org.springframework.test.util.ReflectionTestUtils;
import kr.co.service.AuthorizationService;
import kr.co.controller.MenuAuthorizationInterceptor;
import kr.co.vo.MemberVO;
public class MenuAuthorizationTest {
 private MenuAuthorizationInterceptor interceptor;private Stub auth;
 static class Stub extends AuthorizationService{boolean menu=true,button=false,system=false;Stub(){super(new DriverManagerDataSource());}public boolean menuAllowed(String u,String c){return menu;}public boolean buttonAllowed(String u,String c){return button;}public boolean isSystemAdmin(String u){return system;}public boolean isAccountActive(String u){return true;}}
 @Before public void setup(){auth=new Stub();interceptor=new MenuAuthorizationInterceptor();ReflectionTestUtils.setField(interceptor,"auth",auth);}
 private MockHttpServletRequest request(String path,boolean login){MockHttpServletRequest r=new MockHttpServletRequest("POST",path);if(login){MemberVO m=new MemberVO();m.setUserId("member");r.getSession().setAttribute("member",m);}return r;}
 @Test public void revokedButtonBlocksDirectPost()throws Exception{MockHttpServletResponse response=new MockHttpServletResponse();assertFalse(interceptor.preHandle(request("/board/delete",true),response,new Object()));assertEquals(403,response.getStatus());}
 @Test public void matrixPathCannotBypassButton()throws Exception{MockHttpServletResponse response=new MockHttpServletResponse();assertFalse(interceptor.preHandle(request("/board/delete;anything=x",true),response,new Object()));assertEquals(403,response.getStatus());}
 @Test public void encodedPathCannotBypassButton()throws Exception{assertFalse(interceptor.preHandle(request("/board/%64elete",true),new MockHttpServletResponse(),new Object()));}
 @Test public void ordinaryMemberCannotEnterCommonApi()throws Exception{MockHttpServletResponse response=new MockHttpServletResponse();assertFalse(interceptor.preHandle(request("/common/api/menus/save",true),response,new Object()));assertEquals(403,response.getStatus());}
 @Test public void loggedOutApiIs401()throws Exception{MockHttpServletResponse response=new MockHttpServletResponse();assertFalse(interceptor.preHandle(request("/chords/api/admin/save",false),response,new Object()));assertEquals(401,response.getStatus());}
 @Test public void allowedButtonPermitsRequest()throws Exception{auth.button=true;assertTrue(interceptor.preHandle(request("/board/update",true),new MockHttpServletResponse(),new Object()));}
 @Test public void trailingSlashCannotBypassButton()throws Exception{assertFalse(interceptor.preHandle(request("/board/delete/",true),new MockHttpServletResponse(),new Object()));}
 @Test public void suffixMappedHandlerCannotBypassButton()throws Exception{java.lang.reflect.Method target=null;for(java.lang.reflect.Method m:kr.co.controller.BoardController.class.getMethods())if(m.getName().equals("delete"))target=m;assertNotNull(target);org.springframework.web.method.HandlerMethod handler=new org.springframework.web.method.HandlerMethod(new kr.co.controller.BoardController(),target);assertFalse(interceptor.preHandle(request("/board/delete.json",true),new MockHttpServletResponse(),handler));}
}
