import org.junit.*;
import static org.junit.Assert.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import org.springframework.test.web.servlet.*;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.mock.web.MockHttpSession;
import java.util.*;
import kr.co.controller.HouseholdController;
import kr.co.service.*;
import kr.co.vo.MemberVO;
public class HouseholdControllerTest {
 private MockMvc mvc;private StubService service;private StubAuth auth;
 static class StubService extends HouseholdService {String user,type;StubService(){super(new DriverManagerDataSource());}@Override public void initialize(String u){user=u;}@Override public Map<String,Object>data(String u,String month){user=u;return Collections.<String,Object>singletonMap("month",month);}@Override public Map<String,Object>save(String u,String kind,Map<String,Object>v){user=u;type=(String)v.get("type");return Collections.<String,Object>singletonMap("id",1);}}
 static class StubAuth extends AuthorizationService {boolean menu=true,button=true;StubAuth(){super(new DriverManagerDataSource());}@Override public boolean menuAllowed(String u,String c){return menu;}@Override public boolean buttonAllowed(String u,String c){return button;}}
 @Before public void setup(){HouseholdController c=new HouseholdController();service=new StubService();auth=new StubAuth();ReflectionTestUtils.setField(c,"service",service);ReflectionTestUtils.setField(c,"auth",auth);mvc=MockMvcBuilders.standaloneSetup(c).build();}
 MockHttpSession session(){MockHttpSession s=new MockHttpSession();MemberVO m=new MemberVO();m.setUserId("test-owner");s.setAttribute("member",m);s.setAttribute("ledgerCsrf","token");return s;}
 @Test public void anonymousDenied()throws Exception{mvc.perform(get("/household/api/income").param("month","2026-12")).andExpect(status().isForbidden());}
 @Test public void menuDenied()throws Exception{auth.menu=false;mvc.perform(get("/household/api/income").session(session()).param("month","2026-12")).andExpect(status().isForbidden());}
 @Test public void missingCsrfDenied()throws Exception{mvc.perform(post("/household/api/income/save").session(session()).contentType("application/json").content("{}")).andExpect(status().isForbidden());}
 @Test public void buttonDenied()throws Exception{auth.button=false;mvc.perform(post("/household/api/income/save").session(session()).header("X-Ledger-CSRF","token").contentType("application/json").content("{}")).andExpect(status().isForbidden());}
 @Test public void typeAndOwnerAreServerControlled()throws Exception{mvc.perform(post("/household/api/expense/save").session(session()).header("X-Ledger-CSRF","token").contentType("application/json").content("{\"userId\":\"victim\",\"type\":\"INCOME\"}")).andExpect(status().isOk());assertEquals("test-owner",service.user);assertEquals("EXPENSE",service.type);}
 @Test public void summaryIsReadOnly()throws Exception{mvc.perform(post("/household/api/monthly/save").session(session()).header("X-Ledger-CSRF","token").contentType("application/json").content("{}")).andExpect(status().isBadRequest());}
 @Test public void pageProvidesCsrf()throws Exception{MockHttpSession s=session();s.removeAttribute("ledgerCsrf");mvc.perform(get("/household/account").session(s)).andExpect(status().isOk()).andExpect(view().name("household/ledger"));assertNotNull(s.getAttribute("ledgerCsrf"));}
}
