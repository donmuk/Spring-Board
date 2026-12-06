import java.sql.*;
import java.util.*;
import org.springframework.jdbc.datasource.*;
import org.springframework.transaction.support.TransactionTemplate;
import kr.co.service.*;
public class CommonManagementCheck {
 static void check(boolean v,String m){if(!v)throw new IllegalStateException(m);}
 static Map<String,Object> map(Object...values){Map<String,Object> m=new LinkedHashMap<String,Object>();for(int i=0;i<values.length;i+=2)m.put((String)values[i],values[i+1]);return m;}
 static Map<String,Object> menu(String code,Object parent,String type){return map("code",code,"name",code,"parentId",parent,"type",type,"url","","role","MEMBER","enabled","Y","sortOrder",60,"description","롤백 검증");}
 public static void main(String[]args)throws Exception{
  try(Connection c=BoardSchemaTool.connect(args[0])){
   SingleConnectionDataSource ds=new SingleConnectionDataSource(c,true);AuthorizationService auth=new AuthorizationService(ds);CommonManagementService common=new CommonManagementService(ds,auth);
   String ordinary;try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT USERID FROM MP_MEMBER WHERE USERID NOT IN(SELECT USERID FROM MP_SYSTEM_ADMIN) AND ROWNUM=1")){check(r.next(),"Need an ordinary member for verification");ordinary=r.getString(1);}
   final String target=ordinary;new TransactionTemplate(new DataSourceTransactionManager(ds)).execute(status->{try{
    check(auth.isSystemAdmin("kodw"),"System admin seed missing");check(!auth.isSystemAdmin(target),"Ordinary member incorrectly admin");
    Map<String,Object>top=common.saveMenu(menu("ZZ_VERIFY_ROOT",null,"GROUP"),"kodw");Map<String,Object>child=common.saveMenu(menu("ZZ_VERIFY_CHILD",top.get("MENU_ID"),"GROUP"),"kodw");Map<String,Object>leaf=common.saveMenu(menu("ZZ_VERIFY_LEAF",child.get("MENU_ID"),"GROUP"),"kodw");check(((Number)leaf.get("MENU_DEPTH")).intValue()==3,"Third-level registration failed");
    boolean fourth=false;try{common.saveMenu(menu("ZZ_VERIFY_FOURTH",leaf.get("MENU_ID"),"PAGE"),"kodw");}catch(IllegalArgumentException e){fourth=true;}check(fourth,"Fourth menu level accepted");
    boolean denied=false;try{common.saveMenu(menu("ZZ_VERIFY_DENIED",null,"PAGE"),target);}catch(SecurityException e){denied=true;}check(denied,"Ordinary member registered a menu");
    Map<String,Object>rights=common.permissions(target);Object version=rights.get("versionNo");
    Map<String,Object>first=common.savePermissions(map("userId",target,"versionNo",version,"menus",Arrays.asList(map("menuId",90,"allow","Y"),map("menuId",1,"allow","N")),"buttons",Arrays.asList(map("buttonCode","MEMO_CREATE","allow","Y"))),"kodw");
    check(!auth.menuAllowed(target,"MEMO")&&!auth.buttonAllowed(target,"MEMO_CREATE"),"Denied menu still grants button");
    common.savePermissions(map("userId",target,"versionNo",first.get("versionNo"),"menus",Arrays.asList(map("menuId",1,"allow","Y")),"buttons",Arrays.asList(map("buttonCode","MEMO_CREATE","allow","N"))),"kodw");check(auth.menuAllowed(target,"MEMO")&&!auth.buttonAllowed(target,"MEMO_CREATE"),"Per-button deny failed");
    boolean stale=false;try{common.savePermissions(map("userId",target,"versionNo",version,"menus",Collections.emptyList(),"buttons",Collections.emptyList()),"kodw");}catch(ConcurrentModificationException e){stale=true;}check(stale,"Stale permission overwrite accepted");
    boolean system=false;try{common.savePermissions(map("userId","kodw","versionNo",0,"menus",Collections.emptyList(),"buttons",Collections.emptyList()),"kodw");}catch(IllegalArgumentException e){system=true;}check(system,"System admin could lock out itself");
    List<String>labels=new ArrayList<String>();List<String>values=new ArrayList<String>();for(int i=1;i<=10;i++){labels.add("검증항목"+i);values.add("검증값"+i);}
    Map<String,Object>group=common.saveCode(map("groupCode","ZZ_VERIFY_GROUP","name","검증그룹","description","롤백 대상","enabled","Y","attributes",labels,"isNew",true),"kodw",false);check("검증항목10".equals(group.get("ATTR_NAME10")),"Master labels not saved");
    Map<String,Object>d=common.saveCode(map("groupCode","ZZ_VERIFY_GROUP","detailCode","A","name","검증상세","sortOrder",10,"enabled","Y","attributes",values,"isNew",true),"kodw",true);check("검증값10".equals(d.get("ATTR10")),"Detail attributes not saved");
    check(common.details("ZZ_VERIFY_GROUP").size()==1,"Detail query failed");
    boolean duplicate=false;try{common.saveCode(map("groupCode","ZZ_VERIFY_GROUP","name","중복","description","","enabled","Y","attributes",labels,"isNew",true),"kodw",false);}catch(IllegalArgumentException e){duplicate=true;}check(duplicate,"Duplicate group accepted");
    System.out.println("PASSED_COMMON_INTEGRATION menu depth, system admin, user menu and button overrides, stale permissions, master/detail ten attributes, duplicate checks");
   }finally{status.setRollbackOnly();}return null;});
   try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT (SELECT COUNT(*) FROM MP_MENU WHERE MENU_CODE LIKE 'ZZ_VERIFY%')+(SELECT COUNT(*) FROM MP_CODE_MASTER WHERE GROUP_CODE='ZZ_VERIFY_GROUP') FROM DUAL")){r.next();check(r.getInt(1)==0,"Verification writes were not rolled back");}
   System.out.println("ALL_COMMON_TEST_WRITES_ROLLED_BACK");
  }
 }
}
