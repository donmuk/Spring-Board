import java.util.*;import java.sql.Connection;
import org.springframework.jdbc.datasource.*;import org.springframework.transaction.support.TransactionTemplate;
import kr.co.service.*;import kr.co.util.BoardJdbcTemplate;
/** Runs real PostgreSQL permission scenarios inside a transaction, then rolls everything back. */
public class PostgresPermissionCheck {
 static Map<String,Object> map(Object...a){Map<String,Object> m=new LinkedHashMap<String,Object>();for(int i=0;i<a.length;i+=2)m.put((String)a[i],a[i+1]);return m;}
 static void ok(boolean v,String m){if(!v)throw new AssertionError(m);}
 static void denied(Runnable r,String m){try{r.run();}catch(IllegalArgumentException|SecurityException|ConcurrentModificationException expected){return;}throw new AssertionError(m);}
 @SuppressWarnings("unchecked") public static void main(String[]a)throws Exception{
  if(a.length!=1)throw new IllegalArgumentException("Usage: PostgresPermissionCheck <existing-system-admin>");
  try(Connection c=PostgresMigration.target()){
   SingleConnectionDataSource ds=new SingleConnectionDataSource(c,true);BoardJdbcTemplate db=new BoardJdbcTemplate(ds);AuthorizationService auth=new AuthorizationService(ds);PermissionManagementService service=new PermissionManagementService(ds,auth);CommonManagementService common=new CommonManagementService(ds,auth);String actor=a[0],user="auth_check_"+Long.toHexString(System.nanoTime());long count=db.queryForObject("SELECT COUNT(*) FROM MP_MEMBER",Long.class);
   new TransactionTemplate(new DataSourceTransactionManager(ds)).execute(tx->{try{
    service.requireAdmin(actor);db.update("INSERT INTO MP_MEMBER(USERID,USERPASS,USERNAME) VALUES(?,'disabled-no-login','권한 검증 사용자')",user);
    ok(auth.menuAllowed(user,"CHORD_LIST"),"Legacy access must be preserved");denied(()->service.requireAdmin(user),"Ordinary member entered admin service");
    service.saveDefinition("roles",map("isNew",true,"chain","TOY","code","AUTH_CHECK","name","검증 역할","enabled","Y","sortOrder",10,"description",""),actor);
    long chord=db.queryForObject("SELECT MENU_ID FROM MP_MENU WHERE MENU_CODE='CHORD_LIST'",Long.class);
    Map<String,Object>rd=(Map<String,Object>)service.saveRole(map("chain","TOY","role","AUTH_CHECK","versionNo",0,"items",Arrays.asList(map("menuId",chord))),actor,false);
    ok(((List<?>)rd.get("menuIds")).size()==2,"Missing automatic ancestor grant");
    rd=(Map<String,Object>)service.saveRole(map("chain","TOY","role","AUTH_CHECK","versionNo",1,"items",Arrays.asList(map("buttonCode","CHORD_VIEW"))),actor,true);
    Map<String,Object>profile=map("userId",user,"versionNo",0,"userType","I","employeeNo","","department","","startDate","2020-01-01","endDate","9999-12-31","enabled","Y","permissionMode","ROLE","chains",Arrays.asList(map("chain","TOY","enabled","Y")),"roles",Arrays.asList(map("chain","TOY","role","AUTH_CHECK","startDate","2020-01-01","endDate","9999-12-31")));
    service.saveUser(profile,actor);ok(auth.menuAllowed(user,"CHORD_LIST")&&auth.buttonAllowed(user,"CHORD_VIEW"),"Role grant not effective");ok(!auth.menuAllowed(user,"MEMO")&&!auth.menuAllowed(user,"COMMON_MANAGEMENT"),"Unassigned menu leaked in role mode");
    service.saveFavorites(user,map("items",Arrays.asList(map("menuId",chord,"sortOrder",5))),actor);ok(service.favorites(user).size()==1,"Favorite not stored");
    db.update("INSERT INTO MP_USER_MENU_AUTH(USERID,MENU_ID,ALLOW_YN,UPDATED_BY) VALUES(?,?,'N',?)",user,chord,actor);ok(!auth.menuAllowed(user,"CHORD_LIST")&&!auth.buttonAllowed(user,"CHORD_VIEW")&&service.favorites(user).isEmpty(),"Explicit deny / favorite revocation failed");db.update("DELETE FROM MP_USER_MENU_AUTH WHERE USERID=?",user);
    db.update("INSERT INTO MP_USER_BUTTON_AUTH(USERID,BUTTON_CODE,ALLOW_YN,UPDATED_BY) VALUES(?,'CHORD_VIEW','N',?)",user,actor);ok(!auth.buttonAllowed(user,"CHORD_VIEW"),"Explicit button deny ignored");db.update("DELETE FROM MP_USER_BUTTON_AUTH WHERE USERID=?",user);
    db.update("UPDATE MP_AUTH_FUNCTION SET ENABLED_YN='N' WHERE FUNCTION_CODE='UPDATE'");ok(!auth.buttonAllowed(actor,"CHORD_EDIT"),"Disabled function executed");db.update("UPDATE MP_AUTH_FUNCTION SET ENABLED_YN='Y' WHERE FUNCTION_CODE='UPDATE'");
    db.update("UPDATE MP_AUTH_USER_ROLE SET END_DATE=DATE '2020-01-02' WHERE USERID=?",user);ok(!auth.menuAllowed(user,"CHORD_LIST"),"Expired role leaked access");db.update("UPDATE MP_AUTH_USER_ROLE SET END_DATE=DATE '9999-12-31' WHERE USERID=?",user);
    db.update("UPDATE MP_AUTH_USER_CHAIN SET ENABLED_YN='N' WHERE USERID=?",user);ok(auth.allowedMenuIds(user).isEmpty(),"Chain denial ignored");db.update("UPDATE MP_AUTH_USER_CHAIN SET ENABLED_YN='Y' WHERE USERID=?",user);
    db.update("UPDATE MP_AUTH_USER_PROFILE SET ENABLED_YN='N' WHERE USERID=?",user);ok(!auth.isAccountActive(user)&&auth.allowedMenuIds(user).isEmpty(),"Inactive account retained access");db.update("UPDATE MP_AUTH_USER_PROFILE SET ENABLED_YN='Y' WHERE USERID=?",user);
    final long admin=db.queryForObject("SELECT MENU_ID FROM MP_MENU WHERE MENU_CODE='COMMON_MANAGEMENT'",Long.class);denied(()->service.saveRole(map("chain","TOY","role","AUTH_CHECK","versionNo",2,"items",Arrays.asList(map("menuId",admin))),actor,false),"System-only menu assigned by role");
    denied(()->service.saveRole(map("chain","TOY","role","AUTH_CHECK","versionNo",0,"items",Collections.emptyList()),actor,false),"Stale role overwrite succeeded");
    denied(()->service.saveFavorites(user,map("items",Arrays.asList(map("menuId",admin,"sortOrder",10))),actor),"Forbidden favorite registered");
    service.saveDefinition("chains",map("isNew",true,"code","AUTH_CHAIN","name","검증 체인","enabled","Y","autoEnroll","N","sortOrder",80,"description",""),actor);
    Map<String,Object>parent=common.saveMenu(map("code","AUTH_TEST_GROUP","name","검증 그룹","chain","AUTH_CHAIN","type","GROUP","role","MEMBER","enabled","Y","sortOrder",10),actor);
    denied(()->common.saveMenu(map("code","AUTH_BAD_CHILD","name","오류 연결","chain","TOY","parentId",parent.get("MENU_ID"),"type","PAGE","role","MEMBER","enabled","Y","sortOrder",10),actor),"Cross-chain parent accepted");
    System.out.println("PASS legacy compatibility, role grants, ancestor expansion, menu/button deny, expiry, disabled account/function, chain isolation, favorites revocation, optimistic locking and administrator protection");
   }finally{tx.setRollbackOnly();}return null;});
   denied(()->service.saveButton(map("buttonCode","COMMON_AUTH_SAVE","functionCode","UPDATE","previousFunction","SAVE"),actor),"Administration lockout was allowed");
   String beforeFunction=db.queryForObject("SELECT FUNCTION_CODE FROM MP_BUTTON WHERE BUTTON_CODE='MEMO_UPDATE'",String.class);
   denied(()->service.saveButtons(map("items",Arrays.asList(map("buttonCode","MEMO_UPDATE","functionCode","DELETE","previousFunction",beforeFunction),map("buttonCode","CHORD_EDIT","functionCode","SAVE","previousFunction","STALE"))),actor),"Conflicting batch not rejected");
   ok(beforeFunction.equals(db.queryForObject("SELECT FUNCTION_CODE FROM MP_BUTTON WHERE BUTTON_CODE='MEMO_UPDATE'",String.class)),"Button mapping batch partially committed");
   System.out.println("PASS atomic button mapping rollback and protected administration save function");
   ok(db.queryForObject("SELECT COUNT(*) FROM MP_MEMBER",Long.class)==count,"Verification data not rolled back");System.out.println("PASS all permission verification data rolled back");
  }
 }
}
