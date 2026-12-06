import java.sql.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
public class ProjectFeatureMigration {
 static boolean exists(Connection c,String sql,String name)throws Exception{try(PreparedStatement p=c.prepareStatement(sql)){p.setString(1,name);try(ResultSet r=p.executeQuery()){r.next();return r.getInt(1)>0;}}}
 static void schema(Connection c,String file)throws Exception{
  String text=new String(Files.readAllBytes(Paths.get(file)),StandardCharsets.UTF_8).replaceAll("(?m)^\\s*--[^\\r\\n]*","");
  for(String part:text.split(";\\s*(?:\\r?\\n|$)")){
   String sql=part.trim();if(sql.isEmpty())continue;String[] words=sql.split("\\s+");boolean skip=false;
   if(sql.startsWith("CREATE "))skip=exists(c,"SELECT COUNT(*) FROM USER_OBJECTS WHERE OBJECT_NAME=?",words[2]);
   if(sql.startsWith("ALTER TABLE MP_CHORD_SHEET ADD (TIME_SIGNATURE"))skip=exists(c,"SELECT COUNT(*) FROM USER_TAB_COLUMNS WHERE TABLE_NAME='MP_CHORD_SHEET' AND COLUMN_NAME=?","TIME_SIGNATURE");
   if(sql.startsWith("ALTER TABLE MP_CHORD_SHEET ADD (VERSION_NO"))skip=exists(c,"SELECT COUNT(*) FROM USER_TAB_COLUMNS WHERE TABLE_NAME='MP_CHORD_SHEET' AND COLUMN_NAME=?","VERSION_NO");
   if(sql.startsWith("ALTER TABLE MP_CHORD_SHEET ADD CONSTRAINT"))skip=exists(c,"SELECT COUNT(*) FROM USER_CONSTRAINTS WHERE CONSTRAINT_NAME=?",words[5]);
   if(!skip)try(Statement s=c.createStatement()){s.execute(sql);}
   System.out.println((skip?"EXISTS ":"APPLIED ")+words[0]+" "+words[1]+" "+words[2]);
  }
 }
 static void menu(Connection c,long id,Long parent,int depth,String code,String name,String type,String url,int order,String role,String desc)throws Exception{
  if(exists(c,"SELECT COUNT(*) FROM MP_MENU WHERE MENU_CODE=?",code))return;
  try(PreparedStatement p=c.prepareStatement("INSERT INTO MP_MENU(MENU_ID,PARENT_ID,PARENT_DEPTH,MENU_DEPTH,MENU_CODE,MENU_NAME,MENU_TYPE,MENU_URL,SORT_ORDER,ACCESS_ROLE,DESCRIPTION) VALUES(?,?,?,?,?,?,?,?,?,?,?)")){
   p.setLong(1,id);if(parent==null){p.setNull(2,Types.NUMERIC);p.setNull(3,Types.NUMERIC);}else{p.setLong(2,parent);p.setInt(3,depth-1);}p.setInt(4,depth);p.setString(5,code);p.setString(6,name);p.setString(7,type);p.setString(8,url);p.setInt(9,order);p.setString(10,role);p.setString(11,desc);p.executeUpdate();
  }
 }
 static void page(Connection c,long id,long parent,int depth,String code,String name,int order,String desc)throws Exception{menu(c,id,parent,depth,code,name,"PAGE","/workspace/menu/"+id,order,"MEMBER",desc);}
 static void seed(Connection c)throws Exception{
  menu(c,1,null,1,"MEMO","MEMO","PAGE","/board/list",10,"MEMBER","메모를 작성하고 검색하며 첨부파일과 댓글을 관리합니다.");
  menu(c,10,null,1,"MUSIC","악보관리","GROUP",null,20,"MEMBER","코드악보 검색과 관리자 등록·수정을 제공합니다.");
  menu(c,11,10L,2,"CHORD_LIST","코드악보 조회","PAGE","/chords",10,"MEMBER","공개 악보를 검색하고 팝업에서 키·박자·소절 표시를 조절합니다.");
  menu(c,12,10L,2,"CHORD_ADMIN","코드악보관리","PAGE","/chords/admin",20,"CHORD_ADMIN","코드악보를 등록·수정하고 공개 여부를 관리합니다.");
  menu(c,20,null,1,"STOCK","주식관리","GROUP",null,30,"MEMBER","보유종목, 매매기록과 관심종목을 관리할 메뉴입니다.");
  menu(c,21,20L,2,"STOCK_RECORDS","투자기록","GROUP",null,10,"MEMBER","보유 자산과 매수·매도 기록을 묶어 관리합니다.");
  page(c,22,21,3,"STOCK_HOLDINGS","보유종목",10,"보유 수량, 매입 단가와 종목별 투자 현황을 관리할 예정입니다.");
  page(c,23,21,3,"STOCK_TRADES","매매내역",20,"매수·매도 일자, 수량, 단가와 수수료를 기록할 예정입니다.");
  page(c,24,20,2,"STOCK_WATCH","관심종목",20,"관심 종목과 관찰 메모를 관리할 예정입니다.");
  menu(c,30,null,1,"SCHEDULE","일정관리","GROUP",null,40,"MEMBER","일정, 할 일과 반복 일정을 관리할 메뉴입니다.");
  page(c,31,30,2,"SCHEDULE_CALENDAR","일정조회",10,"달력에서 일정을 조회하고 일시·장소·내용을 관리할 예정입니다.");
  page(c,32,30,2,"SCHEDULE_TASKS","할 일",20,"완료 여부, 마감일과 우선순위를 가진 할 일을 관리할 예정입니다.");
  page(c,33,30,2,"SCHEDULE_REPEAT","반복일정",30,"매주·매월 반복하는 일정과 반복 주기를 관리할 예정입니다.");
  menu(c,40,null,1,"HOUSEHOLD","가계부 관리","GROUP",null,50,"MEMBER","수입·지출 내역과 월별 결산, 분류·계좌를 관리할 메뉴입니다.");
  menu(c,41,40L,2,"HOUSEHOLD_LEDGER","수입·지출","GROUP",null,10,"MEMBER","수입과 지출 기록을 구분하여 관리합니다.");
  page(c,42,41,3,"HOUSEHOLD_INCOME","수입내역",10,"수입 일자, 금액, 분류와 입금 계좌를 기록할 예정입니다.");
  page(c,43,41,3,"HOUSEHOLD_EXPENSE","지출내역",20,"지출 일자, 금액, 분류와 결제 수단을 기록할 예정입니다.");
  page(c,44,40,2,"HOUSEHOLD_MONTHLY","월별결산",20,"월별 수입·지출 합계와 분류별 지출을 비교할 예정입니다.");
  page(c,45,40,2,"HOUSEHOLD_CATEGORY","분류관리",30,"수입·지출 기록에 사용할 분류를 관리할 예정입니다.");
  page(c,46,40,2,"HOUSEHOLD_ACCOUNT","계좌관리",40,"가계부에서 사용할 계좌·현금·결제 수단을 관리할 예정입니다.");
  song(c,"작은 아침","C","4/4","{verse: 1절}\n| [C:2]창을 열고 [G/B:2]숨을 쉬면 | [Am7:2]오늘의 [F:2]연습이 시작돼 |\n\n{chorus: 후렴}\n| [C/E:2]한 걸음씩 [F:2]나아가요 | [Dm7:1]우리만의 [G7:2]리듬으로 [C:1] |");
  song(c,"느린 산책","G","3/4","{verse: 1절}\n| [G:2]천천히 [D/F#:1]걸어가요 | [Em7:2]마음에 [Cadd9:1]박자를 맞춰 |\n\n{chorus: 후렴}\n| [Am7:2]잠깐 쉬어도 [D7:1]괜찮아요 | [G:1]다시 한 번 [C:1]시작해 [G:1] |");
 }
 static void song(Connection c,String title,String key,String meter,String content)throws Exception{
  try(PreparedStatement p=c.prepareStatement("SELECT COUNT(*) FROM MP_CHORD_SHEET WHERE TITLE=? AND ARTIST='우리 연습실'")){p.setString(1,title);try(ResultSet r=p.executeQuery()){r.next();if(r.getInt(1)>0)return;}}
  try(PreparedStatement p=c.prepareStatement("INSERT INTO MP_CHORD_SHEET(SHEET_ID,TITLE,ARTIST,ORIGINAL_KEY,KEY_MODE,TIME_SIGNATURE,CHORD_CONTENT,SOURCE_NOTE,PUBLISH_YN,CREATED_BY,UPDATED_BY) VALUES(MP_CHORD_SHEET_SEQ.NEXTVAL,?,'우리 연습실',?,'MAJOR',?,?,?,'Y','kodw','kodw')")){
   p.setString(1,title);p.setString(2,key);p.setString(3,meter);p.setCharacterStream(4,new java.io.StringReader(content),content.length());p.setString(5,"화면 구성 시 직접 작성한 연습곡. 외부 사이트 악보를 수집하지 않음.");p.executeUpdate();
  }
 }
 static void verify(Connection c)throws Exception{
  try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*),MAX(MENU_DEPTH) FROM MP_MENU")){r.next();System.out.println("MENU_ROWS="+r.getInt(1)+" MAX_DEPTH="+r.getInt(2));if(r.getInt(1)<20||r.getInt(2)!=3)throw new IllegalStateException("Menu seed incomplete");}
  try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*) FROM USER_COL_COMMENTS WHERE TABLE_NAME='MP_MENU' AND COMMENTS IS NULL")){r.next();if(r.getInt(1)!=0)throw new IllegalStateException("Menu comments missing");}
  try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*) FROM MP_CHORD_SHEET WHERE ARTIST='우리 연습실' AND TITLE IN ('작은 아침','느린 산책') AND PUBLISH_YN='Y'")){r.next();if(r.getInt(1)!=2)throw new IllegalStateException("Song seed incomplete");}
  Savepoint save=c.setSavepoint();
  try{
   boolean rejected=false;try(Statement s=c.createStatement()){s.executeUpdate("INSERT INTO MP_MENU(MENU_ID,PARENT_ID,PARENT_DEPTH,MENU_DEPTH,MENU_CODE,MENU_NAME,MENU_TYPE,MENU_URL) VALUES(999999,22,3,4,'VERIFY_DEPTH4','검증','PAGE','/workspace/menu/999999')");}catch(SQLException e){if(e.getErrorCode()!=2290)throw e;rejected=true;}
   if(!rejected)throw new IllegalStateException("Fourth menu level accepted");
   System.out.println("DEPTH_4_REJECTED_AND_MENU_COMMENTS_OK");
  }finally{c.rollback(save);}
 }
 public static void main(String[]args)throws Exception{
  try(Connection c=BoardSchemaTool.connect(args[0])){c.setAutoCommit(false);try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT USER FROM DUAL")){r.next();if(!"BOARD".equals(r.getString(1)))throw new IllegalStateException("BOARD schema required");}
   Map<String,Long> before=BoardSchemaTool.counts(c);schema(c,args[1]);seed(c);c.commit();verify(c);c.commit();
   if(!before.equals(BoardSchemaTool.counts(c)))throw new IllegalStateException("Existing record counts changed");System.out.println("FEATURE_MIGRATION_SUCCESS_EXISTING_DATA_PRESERVED");
  }
 }
}
