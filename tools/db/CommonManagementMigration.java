import java.sql.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
public class CommonManagementMigration {
 static boolean exists(Connection c,String sql,String key)throws Exception{return ProjectFeatureMigration.exists(c,sql,key);}
 static void apply(Connection c,String file)throws Exception{
  String text=new String(Files.readAllBytes(Paths.get(file)),StandardCharsets.UTF_8).replaceAll("(?m)^\\s*--[^\\r\\n]*","");
  for(String part:text.split(";\\s*(?:\\r?\\n|$)")){String q=part.trim();if(q.isEmpty())continue;String[] w=q.split("\\s+");boolean skip=false;
   if(q.startsWith("CREATE "))skip=exists(c,"SELECT COUNT(*) FROM USER_OBJECTS WHERE OBJECT_NAME=?",w[2]);
   if(q.startsWith("ALTER TABLE MP_MENU ADD (VERSION_NO"))skip=exists(c,"SELECT COUNT(*) FROM USER_TAB_COLUMNS WHERE TABLE_NAME='MP_MENU' AND COLUMN_NAME=?","VERSION_NO");
   if(q.startsWith("ALTER TABLE MP_MENU DROP CONSTRAINT"))skip=!exists(c,"SELECT COUNT(*) FROM USER_CONSTRAINTS WHERE CONSTRAINT_NAME=?",w[5]);
   if(!skip)try(Statement s=c.createStatement()){s.execute(q);}System.out.println((skip?"EXISTS ":"APPLIED ")+w[0]+" "+w[1]+" "+w[2]);
  }
 }
 static void button(Connection c,String code,long menu,String name,int sort)throws Exception{
  if(exists(c,"SELECT COUNT(*) FROM MP_BUTTON WHERE BUTTON_CODE=?",code))return;
  try(PreparedStatement p=c.prepareStatement("INSERT INTO MP_BUTTON(BUTTON_CODE,MENU_ID,BUTTON_NAME,SORT_ORDER) VALUES(?,?,?,?)")){p.setString(1,code);p.setLong(2,menu);p.setString(3,name);p.setInt(4,sort);p.executeUpdate();}
 }
 public static void main(String[]args)throws Exception{
  try(Connection c=BoardSchemaTool.connect(args[0])){c.setAutoCommit(false);try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT USER FROM DUAL")){r.next();if(!"BOARD".equals(r.getString(1)))throw new IllegalStateException("BOARD schema required");}
   Map<String,Long>before=BoardSchemaTool.counts(c);apply(c,args[1]);
   try(Statement s=c.createStatement()){s.executeUpdate("MERGE INTO MP_SYSTEM_ADMIN t USING (SELECT USERID FROM MP_MEMBER WHERE USERID='kodw') v ON (t.USERID=v.USERID) WHEN NOT MATCHED THEN INSERT(USERID) VALUES(v.USERID)");}
   ProjectFeatureMigration.menu(c,90,null,1,"BOARD_MANAGEMENT","게시판 관리","GROUP",null,900,"MEMBER","MEMO 게시판의 글과 첨부파일·댓글을 관리합니다.");
   ProjectFeatureMigration.menu(c,100,null,1,"COMMON_MANAGEMENT","공통관리","GROUP",null,1000,"SYSTEM_ADMIN","메뉴 등록, 사용자별 메뉴·버튼 권한과 공통코드를 관리합니다.");
   ProjectFeatureMigration.menu(c,101,100L,2,"COMMON_MENUS","메뉴관리","PAGE","/common/menus",10,"SYSTEM_ADMIN","최대 3단계 메뉴를 등록·수정합니다.");
   ProjectFeatureMigration.menu(c,102,100L,2,"COMMON_PERMISSIONS","사용자별 권한관리","PAGE","/common/permissions",20,"SYSTEM_ADMIN","회원별 메뉴·버튼 권한을 부여·회수합니다.");
   ProjectFeatureMigration.menu(c,103,100L,2,"COMMON_CODES","공통코드관리","PAGE","/common/codes",30,"SYSTEM_ADMIN","공통코드 master와 detail 및 관리항목 10개를 관리합니다.");
   try(Statement s=c.createStatement()){s.executeUpdate("UPDATE MP_MENU SET PARENT_ID=90,PARENT_DEPTH=1,MENU_DEPTH=2,SORT_ORDER=10,UPDATED_AT=SYSDATE WHERE MENU_CODE='MEMO' AND PARENT_ID IS NULL");s.executeUpdate("UPDATE MP_MENU SET SORT_ORDER=900 WHERE MENU_CODE='BOARD_MANAGEMENT'");s.executeUpdate("UPDATE MP_MENU SET SORT_ORDER=1000 WHERE MENU_CODE='COMMON_MANAGEMENT'");}
   String[]codes={"MEMO_CREATE","MEMO_UPDATE","MEMO_DELETE","MEMO_REPLY_CREATE","MEMO_REPLY_UPDATE","MEMO_REPLY_DELETE","MEMO_DOWNLOAD","CHORD_VIEW","CHORD_EDIT","CHORD_SAVE","COMMON_MENU_SAVE","COMMON_AUTH_SAVE","COMMON_CODE_SAVE"};
   String[]names={"글 작성","글 수정","글 삭제","댓글 작성","댓글 수정","댓글 삭제","첨부 다운로드","악보 보기","악보 불러오기·수정","악보 저장","메뉴 등록·수정","사용자 권한 저장","공통코드 저장"};
   long[]menus={1,1,1,1,1,1,1,11,12,12,101,102,103};for(int i=0;i<codes.length;i++)button(c,codes[i],menus[i],names[i],(i+1)*10);
   try(Statement s=c.createStatement()){
    s.executeUpdate("MERGE INTO MP_CODE_MASTER t USING (SELECT 'USE_YN' GROUP_CODE FROM DUAL) v ON (t.GROUP_CODE=v.GROUP_CODE) WHEN NOT MATCHED THEN INSERT(GROUP_CODE,GROUP_NAME,DESCRIPTION,CREATED_BY,UPDATED_BY) VALUES('USE_YN','사용 여부','Y=사용, N=미사용의 공통 구분','kodw','kodw')");
    s.executeUpdate("MERGE INTO MP_CODE_DETAIL t USING (SELECT 'USE_YN' GROUP_CODE,'Y' DETAIL_CODE FROM DUAL) v ON(t.GROUP_CODE=v.GROUP_CODE AND t.DETAIL_CODE=v.DETAIL_CODE) WHEN NOT MATCHED THEN INSERT(GROUP_CODE,DETAIL_CODE,DETAIL_NAME,SORT_ORDER,CREATED_BY,UPDATED_BY) VALUES('USE_YN','Y','사용',10,'kodw','kodw')");
    s.executeUpdate("MERGE INTO MP_CODE_DETAIL t USING (SELECT 'USE_YN' GROUP_CODE,'N' DETAIL_CODE FROM DUAL) v ON(t.GROUP_CODE=v.GROUP_CODE AND t.DETAIL_CODE=v.DETAIL_CODE) WHEN NOT MATCHED THEN INSERT(GROUP_CODE,DETAIL_CODE,DETAIL_NAME,SORT_ORDER,CREATED_BY,UPDATED_BY) VALUES('USE_YN','N','미사용',20,'kodw','kodw')");
   }
   c.commit();
   try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT TABLE_NAME,COUNT(*),SUM(CASE WHEN COMMENTS IS NULL THEN 1 ELSE 0 END) FROM USER_COL_COMMENTS WHERE TABLE_NAME IN ('MP_SYSTEM_ADMIN','MP_USER_MENU_AUTH','MP_BUTTON','MP_USER_BUTTON_AUTH','MP_USER_AUTH_STATE','MP_CODE_MASTER','MP_CODE_DETAIL') GROUP BY TABLE_NAME")){int count=0;while(r.next()){count++;if(r.getInt(3)!=0)throw new IllegalStateException("Missing column comments");System.out.println("COMMENTS_OK "+r.getString(1)+" columns="+r.getInt(2));}if(count!=7)throw new IllegalStateException("Missing tables");}
   if(!before.equals(BoardSchemaTool.counts(c)))throw new IllegalStateException("Existing data changed");
   try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT MENU_CODE FROM MP_MENU WHERE PARENT_ID IS NULL ORDER BY SORT_ORDER,MENU_ID")){List<String>order=new ArrayList<String>();while(r.next())order.add(r.getString(1));if(!order.get(order.size()-2).equals("BOARD_MANAGEMENT"))throw new IllegalStateException("Board group order wrong");System.out.println("ROOT_MENU_ORDER="+order);}
   System.out.println("COMMON_SCHEMA_SUCCESS_EXISTING_DATA_PRESERVED");
  }
 }
}
