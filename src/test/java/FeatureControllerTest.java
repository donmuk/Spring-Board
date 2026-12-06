import org.junit.*;
import static org.junit.Assert.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;
import org.springframework.test.web.servlet.*;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.jdbc.datasource.DriverManagerDataSource;
import org.springframework.mock.web.MockHttpSession;
import kr.co.controller.ChordSheetController;
import kr.co.service.ChordSheetService;
import kr.co.vo.*;

public class FeatureControllerTest {
 private MockMvc mvc;
 private static class StubService extends ChordSheetService {
  StubService(){super(new DriverManagerDataSource());}
  @Override public boolean isAdmin(String user){return "db-admin".equals(user);}
  @Override public ChordSheetVO save(ChordSheetVO v,String user){v.setId(7L);return v;}
 }
 @Before public void setup(){ChordSheetController controller=new ChordSheetController();ReflectionTestUtils.setField(controller,"service",new StubService());mvc=MockMvcBuilders.standaloneSetup(controller).build();}
 private MockHttpSession session(String user){MockHttpSession s=new MockHttpSession();MemberVO m=new MemberVO();m.setUserId(user);s.setAttribute("member",m);s.setAttribute("chordCsrf","valid-token");return s;}
 @Test public void loggedOutSaveIsDenied()throws Exception{mvc.perform(post("/chords/api/admin/save").contentType("application/json").content("{}")).andExpect(status().isUnauthorized());}
 @Test public void ordinaryMemberIsDenied()throws Exception{mvc.perform(post("/chords/api/admin/save").session(session("member")).header("X-Chord-CSRF","valid-token").contentType("application/json").content("{}")).andExpect(status().isForbidden());}
 @Test public void missingCsrfIsDenied()throws Exception{mvc.perform(post("/chords/api/admin/save").session(session("db-admin")).contentType("application/json").content("{}")).andExpect(status().isForbidden());}
 @Test public void databaseAdminAndCsrfPermitSave()throws Exception{String json=mvc.perform(post("/chords/api/admin/save").session(session("db-admin")).header("X-Chord-CSRF","valid-token").contentType("application/json").content("{}")).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();assertTrue(json.contains("\"id\":7"));}
 @Test public void adminPageCreatesCsrfForDbRole()throws Exception{MockHttpSession s=session("db-admin");s.removeAttribute("chordCsrf");mvc.perform(get("/chords/admin").session(s)).andExpect(status().isOk()).andExpect(view().name("chords/admin"));assertNotNull(s.getAttribute("chordCsrf"));}
}
