package kr.co.service;
import java.util.*;
import javax.inject.Inject;
import javax.sql.DataSource;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
@Service
public class AuthorizationService {
 private final JdbcTemplate jdbc;
 @Inject public AuthorizationService(DataSource ds){jdbc=new kr.co.util.BoardJdbcTemplate(ds);}
 public boolean isSystemAdmin(String user){return user!=null&&jdbc.queryForObject("SELECT COUNT(*) FROM MP_SYSTEM_ADMIN WHERE USERID=?",Integer.class,user)>0;}
 public Set<Long> allowedMenuIds(String user){
  Set<Long> allowed=new HashSet<Long>();if(user==null||jdbc.queryForObject("SELECT COUNT(*) FROM MP_MEMBER WHERE USERID=?",Integer.class,user)==0)return allowed;
  boolean system=isSystemAdmin(user),chord=jdbc.queryForObject("SELECT COUNT(*) FROM MP_CHORD_ADMIN WHERE USERID=?",Integer.class,user)>0;
  for(Map<String,Object> row:jdbc.queryForList("SELECT M.*,A.ALLOW_YN USER_ALLOW FROM MP_MENU M LEFT JOIN MP_USER_MENU_AUTH A ON A.MENU_ID=M.MENU_ID AND A.USERID=? ORDER BY M.MENU_DEPTH,M.SORT_ORDER,M.MENU_ID",user)){
   if(!"Y".equals(row.get("ENABLED_YN")))continue;
   String role=(String)row.get("ACCESS_ROLE"),override=(String)row.get("USER_ALLOW");
   boolean access=system||("SYSTEM_ADMIN".equals(role)?false:override!=null?"Y".equals(override):"MEMBER".equals(role)||("CHORD_ADMIN".equals(role)&&chord));
   Number parent=(Number)row.get("PARENT_ID");if(access&&(parent==null||allowed.contains(parent.longValue())))allowed.add(((Number)row.get("MENU_ID")).longValue());
  }return allowed;
 }
 public boolean menuAllowed(String user,String code){if(user==null)return false;List<Long> ids=jdbc.queryForList("SELECT MENU_ID FROM MP_MENU WHERE MENU_CODE=?",Long.class,code);return !ids.isEmpty()&&allowedMenuIds(user).contains(ids.get(0));}
 public Map<String,Boolean> buttons(String user){
  Map<String,Boolean> result=new LinkedHashMap<String,Boolean>();Set<Long> menus=allowedMenuIds(user);boolean system=isSystemAdmin(user);
  for(Map<String,Object> row:jdbc.queryForList("SELECT B.*,A.ALLOW_YN USER_ALLOW FROM MP_BUTTON B LEFT JOIN MP_USER_BUTTON_AUTH A ON A.BUTTON_CODE=B.BUTTON_CODE AND A.USERID=? ORDER BY B.SORT_ORDER,B.BUTTON_CODE",user)){
   String override=(String)row.get("USER_ALLOW");boolean allow=user!=null&&"Y".equals(row.get("ENABLED_YN"))&&menus.contains(((Number)row.get("MENU_ID")).longValue())&&(system||"Y".equals(override==null?row.get("DEFAULT_YN"):override));result.put((String)row.get("BUTTON_CODE"),allow);
  }return result;
 }
 public boolean buttonAllowed(String user,String code){return Boolean.TRUE.equals(buttons(user).get(code));}
}
