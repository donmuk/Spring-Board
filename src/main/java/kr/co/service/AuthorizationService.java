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
 public boolean isAccountActive(String user){return user!=null&&jdbc.queryForObject("SELECT COUNT(*) FROM MP_MEMBER M LEFT JOIN MP_AUTH_USER_PROFILE P ON P.USERID=M.USERID WHERE M.USERID=? AND (P.USERID IS NULL OR (P.ENABLED_YN='Y' AND CURRENT_DATE BETWEEN P.START_DATE AND P.END_DATE))",Integer.class,user)>0;}
 private boolean roleMode(String user){List<String> modes=jdbc.queryForList("SELECT PERMISSION_MODE FROM MP_AUTH_USER_PROFILE WHERE USERID=?",String.class,user);return !modes.isEmpty()&&"ROLE".equals(modes.get(0));}
 private static final String ACTIVE_ROLE=" FROM MP_AUTH_USER_ROLE U JOIN MP_AUTH_ROLE R ON R.CHAIN_CODE=U.CHAIN_CODE AND R.ROLE_CODE=U.ROLE_CODE JOIN MP_AUTH_USER_CHAIN C ON C.USERID=U.USERID AND C.CHAIN_CODE=U.CHAIN_CODE JOIN MP_AUTH_CHAIN H ON H.CHAIN_CODE=U.CHAIN_CODE WHERE U.USERID=? AND U.ENABLED_YN='Y' AND R.ENABLED_YN='Y' AND C.ENABLED_YN='Y' AND H.ENABLED_YN='Y' AND CURRENT_DATE BETWEEN U.START_DATE AND U.END_DATE";
 public Set<Long> roleMenuIds(String user){return new HashSet<Long>(jdbc.queryForList("SELECT DISTINCT M.MENU_ID"+ACTIVE_ROLE.replace(" WHERE", " JOIN MP_AUTH_ROLE_MENU M ON M.CHAIN_CODE=U.CHAIN_CODE AND M.ROLE_CODE=U.ROLE_CODE WHERE"),Long.class,user));}
 private Set<String> roleButtons(String user){return new HashSet<String>(jdbc.queryForList("SELECT DISTINCT B.BUTTON_CODE"+ACTIVE_ROLE.replace(" WHERE"," JOIN MP_AUTH_ROLE_BUTTON B ON B.CHAIN_CODE=U.CHAIN_CODE AND B.ROLE_CODE=U.ROLE_CODE WHERE"),String.class,user));}
 public Set<Long> allowedMenuIds(String user){
  Set<Long> allowed=new HashSet<Long>();if(!isAccountActive(user))return allowed;
  boolean system=isSystemAdmin(user),managed=roleMode(user),chord=jdbc.queryForObject("SELECT COUNT(*) FROM MP_CHORD_ADMIN WHERE USERID=?",Integer.class,user)>0;
  Set<Long> grants=managed?roleMenuIds(user):Collections.<Long>emptySet();
  for(Map<String,Object> row:jdbc.queryForList("SELECT M.*,A.ALLOW_YN USER_ALLOW,C.ENABLED_YN CHAIN_ENABLED,C.AUTO_ENROLL_YN,U.ENABLED_YN CHAIN_USER FROM MP_MENU M JOIN MP_AUTH_CHAIN C ON C.CHAIN_CODE=M.CHAIN_CODE LEFT JOIN MP_USER_MENU_AUTH A ON A.MENU_ID=M.MENU_ID AND A.USERID=? LEFT JOIN MP_AUTH_USER_CHAIN U ON U.CHAIN_CODE=M.CHAIN_CODE AND U.USERID=? ORDER BY M.MENU_DEPTH,M.SORT_ORDER,M.MENU_ID",user,user)){
   if(!"Y".equals(row.get("ENABLED_YN")))continue;
   long id=((Number)row.get("MENU_ID")).longValue();String role=(String)row.get("ACCESS_ROLE"),override=(String)row.get("USER_ALLOW");
   boolean chain="Y".equals(row.get("CHAIN_ENABLED"))&&"Y".equals(row.get("CHAIN_USER")==null?row.get("AUTO_ENROLL_YN"):row.get("CHAIN_USER"));
   boolean base=managed?grants.contains(id):"MEMBER".equals(role)||("CHORD_ADMIN".equals(role)&&chord);
   boolean access=system||(!"SYSTEM_ADMIN".equals(role)&&chain&&(override==null?base:"Y".equals(override)));
   Number parent=(Number)row.get("PARENT_ID");if(access&&(parent==null||allowed.contains(parent.longValue())))allowed.add(id);
  }
  return allowed;
 }
 public boolean menuAllowed(String user,String code){if(user==null)return false;List<Long> ids=jdbc.queryForList("SELECT MENU_ID FROM MP_MENU WHERE MENU_CODE=?",Long.class,code);return !ids.isEmpty()&&allowedMenuIds(user).contains(ids.get(0));}
 public Map<String,Boolean> buttons(String user){
  Map<String,Boolean> result=new LinkedHashMap<String,Boolean>();Set<Long> menus=allowedMenuIds(user);boolean system=isSystemAdmin(user),managed=user!=null&&roleMode(user);Set<String> grants=managed?roleButtons(user):Collections.<String>emptySet();
  for(Map<String,Object> row:jdbc.queryForList("SELECT B.*,A.ALLOW_YN USER_ALLOW,F.ENABLED_YN FUNCTION_ENABLED FROM MP_BUTTON B LEFT JOIN MP_USER_BUTTON_AUTH A ON A.BUTTON_CODE=B.BUTTON_CODE AND A.USERID=? LEFT JOIN MP_AUTH_FUNCTION F ON F.FUNCTION_CODE=B.FUNCTION_CODE ORDER BY B.SORT_ORDER,B.BUTTON_CODE",user)){
   String code=(String)row.get("BUTTON_CODE"),override=(String)row.get("USER_ALLOW");boolean base=managed?grants.contains(code):"Y".equals(row.get("DEFAULT_YN"));
   boolean allow=user!=null&&"Y".equals(row.get("ENABLED_YN"))&&(row.get("FUNCTION_CODE")==null||"Y".equals(row.get("FUNCTION_ENABLED")))&&menus.contains(((Number)row.get("MENU_ID")).longValue())&&(system||(override==null?base:"Y".equals(override)));result.put(code,allow);
  }return result;
 }
 public boolean buttonAllowed(String user,String code){return Boolean.TRUE.equals(buttons(user).get(code));}
}
