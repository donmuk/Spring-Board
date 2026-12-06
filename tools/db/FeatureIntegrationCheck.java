import java.sql.*;
import java.util.*;
import org.springframework.jdbc.datasource.SingleConnectionDataSource;
import kr.co.service.*;
import kr.co.vo.*;
public class FeatureIntegrationCheck {
 static void check(boolean ok,String message){if(!ok)throw new IllegalStateException(message);}
 public static void main(String[]args)throws Exception{
  try(Connection c=BoardSchemaTool.connect(args[0])){
   c.setAutoCommit(false);SingleConnectionDataSource ds=new SingleConnectionDataSource(c,true);
   ChordSheetService chords=new ChordSheetService(ds);NavigationMenuService menus=new NavigationMenuService(ds,chords);
   try{
    check(chords.isAdmin("kodw"),"Admin DB role missing");check(!chords.isAdmin("__not_a_member__"),"Unexpected admin role");
    Map<String,Object> result=chords.list("작은 아침",1,false);check(((Number)result.get("total")).intValue()==1,"Title search failed");
    @SuppressWarnings("unchecked")List<ChordSheetVO> rows=(List<ChordSheetVO>)result.get("items");ChordSheetVO original=chords.get(rows.get(0).getId(),true);
    check(original.getChordContent().contains("[G/B:2]"),"CLOB content failed");check("4/4".equals(original.getTimeSignature()),"Meter failed");
    check(((Number)chords.list("%",1,false).get("total")).intValue()==0,"Literal wildcard search failed");
    ChordSheetService.validate(original);original.setPublishYn("N");ChordSheetVO updated=chords.save(original,"kodw");
    check(chords.get(original.getId(),false)==null,"Private sheet visible publicly");check(updated.getVersionNo()==original.getVersionNo()+1,"Version not advanced");
    boolean conflict=false;try{chords.save(original,"kodw");}catch(ConcurrentModificationException e){conflict=true;}check(conflict,"Stale update accepted");
    original.setChordContent("| [C:4]첫 코드 [G:2]초과 |");boolean invalid=false;try{ChordSheetService.validate(original);}catch(IllegalArgumentException e){invalid=true;}check(invalid,"Invalid beat total accepted");
    ChordSheetVO fresh=new ChordSheetVO();fresh.setTitle("통합검증 롤백 대상");fresh.setArtist("검증");fresh.setOriginalKey("G");fresh.setKeyMode("MINOR");fresh.setTimeSignature("3/4");fresh.setPublishYn("N");fresh.setChordContent("| [Gm:2]검증 [D:1]본문 |");fresh.setSourceNote("검증 후 롤백");
    ChordSheetVO inserted=chords.save(fresh,"kodw");check(inserted.getId()!=null&&inserted.getVersionNo()==0,"Create failed");check(inserted.getChordContent().equals(fresh.getChordContent()),"Created CLOB differs");
    boolean denied=false;try{chords.save(fresh,"__not_a_member__");}catch(SecurityException e){denied=true;}check(denied,"Unauthorized save accepted");
    List<NavigationMenu> tree=menus.tree("kodw");check(tree.size()==6,"Root menu count failed");check(menus.find(tree,12)!=null,"Admin menu missing");check(menus.find(tree,22).getDepth()==3,"Third level missing");
    try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT USERID FROM MP_MEMBER WHERE USERID<>'kodw' AND ROWNUM=1")){if(r.next())check(menus.find(menus.tree(r.getString(1)),12)==null,"Admin menu visible to ordinary member");}
    check(!NavigationMenuService.safeUrl("//example.com/page")&&!NavigationMenuService.safeUrl("/../secret"),"Unsafe menu URL accepted");
    System.out.println("PASSED_DB_INTEGRATION search, literal wildcards, CLOB, create/update, publication, optimistic locking, beat validation, DB admin role, three-level menu permissions");
   }finally{c.rollback();}
   try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*) FROM MP_CHORD_SHEET WHERE TITLE='통합검증 롤백 대상'")){r.next();check(r.getInt(1)==0,"Test data not rolled back");}
   System.out.println("TEST_WRITES_ROLLED_BACK");
  }
 }
}
