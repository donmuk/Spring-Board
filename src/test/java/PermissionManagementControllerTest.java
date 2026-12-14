import java.util.*;
import org.junit.*;import static org.junit.Assert.*;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import kr.co.controller.PermissionManagementController;import kr.co.service.*;import kr.co.vo.MemberVO;
public class PermissionManagementControllerTest {
 static class Stub extends PermissionManagementService {
  int saves;Stub(){super(new DriverManagerDataSource(),new AuthorizationService(new DriverManagerDataSource()));}
  public void requireAdmin(String actor){if(!"admin".equals(actor))throw new SecurityException("관리자만 접근할 수 있습니다.");}
  public Object saveDefinition(String kind,Map<String,Object>v,String actor){saves++;return Collections.singletonMap("saved",true);}
 }
 private Stub service;private MockMvc mvc;
 @Before public void setup(){service=new Stub();PermissionManagementController c=new PermissionManagementController();ReflectionTestUtils.setField(c,"service",service);mvc=MockMvcBuilders.standaloneSetup(c).build();}
 private MockHttpSession session(String user){MockHttpSession s=new MockHttpSession();MemberVO m=new MemberVO();m.setUserId(user);s.setAttribute("member",m);s.setAttribute("commonCsrf","token");return s;}
 @Test public void ordinaryMemberCannotReadAdministration()throws Exception{mvc.perform(get("/common/authorization/roles").session(session("member"))).andExpect(status().isForbidden());}
 @Test public void anonymousCannotReadAdministration()throws Exception{mvc.perform(get("/common/authorization/users")).andExpect(status().isForbidden());}
 @Test public void missingCsrfDoesNotWrite()throws Exception{mvc.perform(post("/common/authorization/api/definition/roles").session(session("admin")).contentType("application/json").content("{}")).andExpect(status().isForbidden());assertEquals(0,service.saves);}
 @Test public void validCsrfWritesOnce()throws Exception{mvc.perform(post("/common/authorization/api/definition/roles").session(session("admin")).header("X-Common-CSRF","token").contentType("application/json").content("{}")).andExpect(status().isOk());assertEquals(1,service.saves);}
 @Test public void invalidPageIsRejected()throws Exception{mvc.perform(get("/common/authorization/unknown").session(session("admin"))).andExpect(status().isBadRequest());}
}
