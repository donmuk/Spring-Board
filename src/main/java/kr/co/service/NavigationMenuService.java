package kr.co.service;
import java.sql.*;
import java.util.*;
import javax.inject.Inject;
import javax.sql.DataSource;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.*;
import kr.co.vo.NavigationMenu;
@Service
public class NavigationMenuService {
 private final JdbcTemplate jdbc;private final AuthorizationService auth;
 @Inject public NavigationMenuService(DataSource ds,AuthorizationService auth){this.jdbc=new kr.co.util.BoardJdbcTemplate(ds);this.auth=auth;}
 public NavigationMenuService(DataSource ds,ChordSheetService chords){this(ds,new AuthorizationService(ds));}
 public List<NavigationMenu> tree(String user){
  if(user==null)return Collections.emptyList();Set<Long> allowed=auth.allowedMenuIds(user);
  List<NavigationMenu> rows=jdbc.query("SELECT * FROM MP_MENU WHERE ENABLED_YN='Y' ORDER BY MENU_DEPTH,SORT_ORDER,MENU_ID",new RowMapper<NavigationMenu>(){public NavigationMenu mapRow(ResultSet r,int n)throws SQLException{
   NavigationMenu v=new NavigationMenu();v.setId(r.getLong("MENU_ID"));long parent=r.getLong("PARENT_ID");v.setParentId(r.wasNull()?null:parent);v.setDepth(r.getInt("MENU_DEPTH"));v.setCode(r.getString("MENU_CODE"));v.setName(r.getString("MENU_NAME"));v.setType(r.getString("MENU_TYPE"));v.setUrl(r.getString("MENU_URL"));v.setDescription(r.getString("DESCRIPTION"));return v;
  }});
  List<NavigationMenu> roots=new ArrayList<NavigationMenu>();Map<Long,NavigationMenu> byId=new HashMap<Long,NavigationMenu>();
  for(NavigationMenu row:rows){
   if(!allowed.contains(row.getId()))continue;
   if(row.getDepth()<1||row.getDepth()>3)continue;
   if("PAGE".equals(row.getType())&&!safeUrl(row.getUrl()))continue;
   if(row.getParentId()==null){if(row.getDepth()!=1)continue;roots.add(row);}
   else {NavigationMenu parent=byId.get(row.getParentId());if(parent==null||!"GROUP".equals(parent.getType())||parent.getDepth()+1!=row.getDepth())continue;parent.getChildren().add(row);}
   byId.put(row.getId(),row);
  }
  return roots;
 }
 public static boolean safeUrl(String url){return url!=null&&url.matches("/[A-Za-z0-9_/-]+")&&!url.startsWith("//")&&!url.contains("..");}
 public NavigationMenu find(List<NavigationMenu> tree,long id){for(NavigationMenu n:tree){if(n.getId()==id)return n;NavigationMenu child=find(n.getChildren(),id);if(child!=null)return child;}return null;}
}
