import java.sql.*;
import java.util.*;
public class HouseholdMigration {
 public static void main(String[]args)throws Exception{try(Connection c=BoardSchemaTool.connect(args[0])){Map<String,Long> before=BoardSchemaTool.counts(c);BoardSchemaTool.apply(c,args[1]);c.setAutoCommit(false);
  String[][] pages={{"HOUSEHOLD_INCOME","수입내역","income"},{"HOUSEHOLD_EXPENSE","지출내역","expense"},{"HOUSEHOLD_MONTHLY","월별결산","monthly"},{"HOUSEHOLD_CATEGORY","분류관리","category"},{"HOUSEHOLD_ACCOUNT","계좌관리","account"}};
  for(String[]p:pages)try(PreparedStatement s=c.prepareStatement("UPDATE MP_MENU SET MENU_URL=?,DESCRIPTION=?,VERSION_NO=VERSION_NO+1,UPDATED_AT=SYSDATE WHERE MENU_CODE=?")){s.setString(1,"/household/"+p[2]);s.setString(2,"사용자별 가계부 "+p[1]+" 관리");s.setString(3,p[0]);s.executeUpdate();}
  long root=lookup(c,"HOUSEHOLD"),ledger=lookup(c,"HOUSEHOLD_LEDGER");
  add(c,"HOUSEHOLD_TRANSFER","계좌이체","transfer",ledger,3,30);add(c,"HOUSEHOLD_BUDGET","월별예산","budget",root,2,25);
  for(String page:new String[]{"income","expense","transfer","account","category","budget"}){String code="HH_"+page.toUpperCase(Locale.ROOT)+"_SAVE";if(!ProjectFeatureMigration.exists(c,"SELECT COUNT(*) FROM MP_BUTTON WHERE BUTTON_CODE=?",code))try(PreparedStatement s=c.prepareStatement("INSERT INTO MP_BUTTON(BUTTON_CODE,MENU_ID,BUTTON_NAME,SORT_ORDER,DEFAULT_YN,ENABLED_YN) VALUES(?,?,?,10,'Y','Y')")){s.setString(1,code);s.setLong(2,lookup(c,"HOUSEHOLD_"+page.toUpperCase(Locale.ROOT)));s.setString(3,"가계부 등록·수정·삭제");s.executeUpdate();}}
  c.commit();
  try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT TABLE_NAME,COUNT(*),SUM(CASE WHEN COMMENTS IS NULL THEN 1 ELSE 0 END) FROM USER_COL_COMMENTS WHERE TABLE_NAME LIKE 'MP_HH_%' GROUP BY TABLE_NAME")){int n=0;while(r.next()){n++;if(r.getInt(3)>0)throw new Exception("Missing column comments");System.out.println("COMMENTS_OK "+r.getString(1)+" "+r.getInt(2));}if(n!=4)throw new Exception("Missing household tables");}
  if(!before.equals(BoardSchemaTool.counts(c)))throw new Exception("Existing board data changed");System.out.println("HOUSEHOLD_SCHEMA_MENU_BUTTONS_OK_EXISTING_DATA_PRESERVED");
 }}
 static long lookup(Connection c,String code)throws Exception{try(PreparedStatement p=c.prepareStatement("SELECT MENU_ID FROM MP_MENU WHERE MENU_CODE=?")){p.setString(1,code);try(ResultSet r=p.executeQuery()){if(!r.next())throw new Exception("Menu missing: "+code);return r.getLong(1);}}}
 static void add(Connection c,String code,String name,String path,long parent,int depth,int order)throws Exception{if(ProjectFeatureMigration.exists(c,"SELECT COUNT(*) FROM MP_MENU WHERE MENU_CODE=?",code))return;long id;try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT MP_MENU_SEQ.NEXTVAL FROM DUAL")){r.next();id=r.getLong(1);}ProjectFeatureMigration.menu(c,id,parent,depth,code,name,"PAGE","/household/"+path,order,"MEMBER","사용자별 가계부 "+name+" 관리");}
}
