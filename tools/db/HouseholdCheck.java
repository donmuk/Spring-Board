import java.sql.*;
import java.util.*;
import java.math.BigDecimal;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.*;
import org.springframework.transaction.support.TransactionTemplate;
import kr.co.service.*;
public class HouseholdCheck {
 static void ok(boolean v,String m){if(!v)throw new IllegalStateException(m);}
 static Map<String,Object> map(Object...kv){Map<String,Object> m=new HashMap<>();for(int i=0;i<kv.length;i+=2)m.put((String)kv[i],kv[i+1]);return m;}
 static long key(Map<String,Object> v){return ((Number)v.get("id")).longValue();}
 static void rejected(Runnable fn,String message){boolean failed=false;try{fn.run();}catch(IllegalArgumentException|SecurityException|ConcurrentModificationException e){failed=true;}ok(failed,message);}
 @SuppressWarnings("unchecked")public static void main(String[]args)throws Exception{try(Connection c=BoardSchemaTool.connect(args[0])){SingleConnectionDataSource ds=new SingleConnectionDataSource(c,true);JdbcTemplate db=new JdbcTemplate(ds);HouseholdService h=new HouseholdService(ds);AuthorizationService auth=new AuthorizationService(ds);CommonManagementService cm=new CommonManagementService(ds,auth);
 new TransactionTemplate(new DataSourceTransactionManager(ds)).execute(status->{try{
  String u="ZZ_HH_VERIFY",other="ZZ_HH_OTHER";for(String name:Arrays.asList(u,other))db.update("INSERT INTO MP_MEMBER(USERID,USERPASS,USERNAME) VALUES(?,'not-a-login-password','가계부 롤백 검증')",name);
  h.initialize(u);h.initialize(u);h.initialize(other);ok(db.queryForObject("SELECT COUNT(*) FROM MP_HH_ACCOUNT WHERE USERID=?",Integer.class,u)==1,"Initialization not idempotent");
  long cash=db.queryForObject("SELECT ACCOUNT_ID FROM MP_HH_ACCOUNT WHERE USERID=?",Long.class,u),foreign=db.queryForObject("SELECT ACCOUNT_ID FROM MP_HH_ACCOUNT WHERE USERID=?",Long.class,other);
  long bank=key(h.save(u,"account",map("name","검증 은행","type","BANK","enabled","Y","openingBalance",10000)));
  long incomeCat=db.queryForObject("SELECT MIN(CATEGORY_ID) FROM MP_HH_CATEGORY WHERE USERID=? AND ENTRY_TYPE='INCOME'",Long.class,u),expenseCat=db.queryForObject("SELECT MIN(CATEGORY_ID) FROM MP_HH_CATEGORY WHERE USERID=? AND ENTRY_TYPE='EXPENSE'",Long.class,u);
  long income=key(h.save(u,"entry",map("type","INCOME","date","2026-12-08","accountId",bank,"categoryId",incomeCat,"amount",100000,"memo","급여")));
  long expense=key(h.save(u,"entry",map("type","EXPENSE","date","2026-12-08","accountId",bank,"categoryId",expenseCat,"amount",20000,"memo","식비")));
  h.save(u,"entry",map("type","TRANSFER","date","2026-12-09","accountId",bank,"toAccountId",cash,"amount",30000,"memo","현금 인출"));
  h.save(u,"budget",map("month","2026-12","categoryId",expenseCat,"amount",50000));
  Map<String,Object> result=h.data(u,"2026-12"),summary=(Map<String,Object>)result.get("summary");ok(((Number)summary.get("INCOME")).longValue()==100000,"Transfer inflated income");ok(((Number)summary.get("EXPENSE")).longValue()==20000,"Transfer inflated expense");
  List<Map<String,Object>>accounts=(List<Map<String,Object>>)result.get("accounts");for(Map<String,Object>a:accounts)ok(((Number)a.get("BALANCE")).longValue()==(((Number)a.get("ACCOUNT_ID")).longValue()==bank?60000:30000),"Balance calculation wrong");
  List<Map<String,Object>>budgets=(List<Map<String,Object>>)result.get("budgets");ok(((Number)budgets.get(0).get("SPENT")).longValue()==20000,"Budget actual wrong");ok(((List<?>)h.data(other,"2026-12").get("entries")).isEmpty(),"Other user sees entries");
  rejected(()->h.save(u,"entry",map("type","INCOME","date","2026-12-08","accountId",foreign,"categoryId",incomeCat,"amount",10)),"Cross-user account accepted");
  rejected(()->h.save(u,"entry",map("type","INCOME","date","2026-12-08","accountId",bank,"categoryId",expenseCat,"amount",10)),"Wrong category type accepted");
  rejected(()->h.save(u,"entry",map("type","TRANSFER","date","2026-12-08","accountId",bank,"toAccountId",bank,"amount",10)),"Self transfer accepted");
  rejected(()->h.save(u,"entry",map("type","EXPENSE","date","2026-12-08","accountId",bank,"categoryId",expenseCat,"amount",0)),"Zero amount accepted");
  h.save(u,"entry",map("id",expense,"versionNo",0,"type","EXPENSE","date","2026-12-08","accountId",bank,"categoryId",expenseCat,"amount",25000));
  rejected(()->h.save(u,"entry",map("id",expense,"versionNo",0,"type","EXPENSE","date","2026-12-08","accountId",bank,"categoryId",expenseCat,"amount",26000)),"Stale overwrite accepted");
  rejected(()->h.requireEntryType(u,income,"EXPENSE"),"Cross-type deletion accepted");rejected(()->h.delete(other,"entry",map("id",income,"versionNo",0)),"Other user deleted entry");
  Map<String,Object> root=cm.menus().stream().filter(m->m.get("PARENT_ID")==null).findFirst().get();long rootId=((Number)root.get("MENU_ID")).longValue();cm.saveMenu(map("id",rootId,"versionNo",root.get("VERSION_NO"),"code",root.get("MENU_CODE"),"name",root.get("MENU_NAME"),"parentId",0,"type",root.get("MENU_TYPE"),"sortOrder",987,"url",root.get("MENU_URL"),"role",root.get("ACCESS_ROLE"),"enabled",root.get("ENABLED_YN"),"description",root.get("DESCRIPTION")),"kodw");ok(db.queryForObject("SELECT SORT_ORDER FROM MP_MENU WHERE MENU_ID=?",Integer.class,rootId)==987,"Root menu ordering not saved");
  System.out.println("PASS initialization, income/expense/transfer balances, budget actual, user isolation, validation, stale versions, entry type, root menu ordering");
 }finally{status.setRollbackOnly();}return null;});
 ok(db.queryForObject("SELECT COUNT(*) FROM MP_MEMBER WHERE USERID IN ('ZZ_HH_VERIFY','ZZ_HH_OTHER')",Integer.class)==0,"Test data not rolled back");System.out.println("PASS all test data rolled back");
 }}
}
