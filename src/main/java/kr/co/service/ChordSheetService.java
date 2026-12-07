package kr.co.service;
import java.sql.*;
import java.io.StringReader;
import java.util.*;
import java.util.regex.*;
import javax.inject.Inject;
import javax.sql.DataSource;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.PreparedStatementSetter;
import kr.co.vo.ChordSheetVO;

@Service
public class ChordSheetService {
 private final JdbcTemplate jdbc;private final AuthorizationService auth;
 @Inject public ChordSheetService(DataSource ds){jdbc=new kr.co.util.BoardJdbcTemplate(ds);auth=new AuthorizationService(ds);}
 public boolean isAdmin(String user){return auth.menuAllowed(user,"CHORD_ADMIN");}
 private final RowMapper<ChordSheetVO> mapper=new RowMapper<ChordSheetVO>(){
  public ChordSheetVO mapRow(ResultSet r,int n)throws SQLException{
   ChordSheetVO v=new ChordSheetVO();v.setId(r.getLong("SHEET_ID"));v.setTitle(r.getString("TITLE"));v.setArtist(r.getString("ARTIST"));v.setOriginalKey(r.getString("ORIGINAL_KEY"));v.setKeyMode(r.getString("KEY_MODE"));v.setChordContent(r.getString("CHORD_CONTENT"));v.setSourceNote(r.getString("SOURCE_NOTE"));v.setPublishYn(r.getString("PUBLISH_YN"));v.setTimeSignature(r.getString("TIME_SIGNATURE"));v.setVersionNo(r.getInt("VERSION_NO"));return v;
  }
 };
 public Map<String,Object> list(String keyword,int requested,boolean admin){
  String q=keyword==null?"":keyword.trim();if(q.length()>100)throw new IllegalArgumentException("검색어는 100자 이내로 입력해 주세요.");
  String filter=" WHERE "+(admin?"1=1":"PUBLISH_YN='Y'")+" AND (LOWER(TITLE) LIKE ? ESCAPE '\\' OR LOWER(ARTIST) LIKE ? ESCAPE '\\')";
  String like="%"+q.toLowerCase(Locale.ROOT).replace("\\","\\\\").replace("%","\\%").replace("_","\\_")+"%";
  int total=jdbc.queryForObject("SELECT COUNT(*) FROM MP_CHORD_SHEET"+filter,Integer.class,like,like),size=20;
  int pages=Math.max(1,(total+size-1)/size),page=Math.max(1,Math.min(requested,pages));
  String columns="SHEET_ID,TITLE,ARTIST,ORIGINAL_KEY,KEY_MODE,NULL AS CHORD_CONTENT,SOURCE_NOTE,PUBLISH_YN,TIME_SIGNATURE,VERSION_NO";
  List<ChordSheetVO> items=jdbc.query("SELECT * FROM (SELECT "+columns+",ROW_NUMBER() OVER(ORDER BY CREATED_AT DESC,SHEET_ID DESC) RN FROM MP_CHORD_SHEET"+filter+") PAGE_ROWS WHERE RN BETWEEN ? AND ? ORDER BY RN",mapper,like,like,(page-1)*size+1,page*size);
  Map<String,Object> result=new LinkedHashMap<String,Object>();result.put("items",items);result.put("total",total);result.put("page",page);result.put("pageCount",pages);result.put("pageSize",size);return result;
 }
 public ChordSheetVO get(long id,boolean admin){
  List<ChordSheetVO> list=jdbc.query("SELECT * FROM MP_CHORD_SHEET WHERE SHEET_ID=?"+(admin?"":" AND PUBLISH_YN='Y'"),mapper,id);return list.isEmpty()?null:list.get(0);
 }
 public static void validate(ChordSheetVO v){
  v.setTitle(v.getTitle()==null?"":v.getTitle().trim());v.setArtist(v.getArtist()==null?"":v.getArtist().trim());
  if(v.getTitle().isEmpty()||v.getTitle().length()>100||v.getArtist().isEmpty()||v.getArtist().length()>100)throw new IllegalArgumentException("곡명과 아티스트는 필수이며 각각 100자 이내여야 합니다.");
  if(!Arrays.asList("C","C#","Db","D","D#","Eb","E","F","F#","Gb","G","G#","Ab","A","A#","Bb","B").contains(v.getOriginalKey()))throw new IllegalArgumentException("원키를 확인해 주세요.");
  if(!Arrays.asList("MAJOR","MINOR").contains(v.getKeyMode()))throw new IllegalArgumentException("조성을 확인해 주세요.");
  if(!Arrays.asList("2/4","3/4","4/4","6/8","9/8","12/8").contains(v.getTimeSignature()))throw new IllegalArgumentException("박자를 확인해 주세요.");
  if(!Arrays.asList("Y","N").contains(v.getPublishYn()))throw new IllegalArgumentException("공개 여부를 확인해 주세요.");
  String content=v.getChordContent();if(content==null||content.trim().isEmpty()||content.length()>20000)throw new IllegalArgumentException("코드악보는 필수이며 20000자 이내여야 합니다.");
  if(v.getSourceNote()!=null&&v.getSourceNote().length()>300)throw new IllegalArgumentException("출처 메모는 300자 이내로 입력해 주세요.");
  if(v.getId()!=null&&(v.getId()<=0||v.getVersionNo()<0))throw new IllegalArgumentException("악보 식별 정보를 확인해 주세요.");
  int beats=Integer.parseInt(v.getTimeSignature().split("/")[0]);
  Pattern token=Pattern.compile("\\[([^\\]]+)\\]");
  for(String line:content.split("\\r?\\n"))for(String measure:line.split("\\|")){
   double used=0;int unspecified=0;Matcher m=token.matcher(measure);
   while(m.find()){
    String raw=m.group(1);int colon=raw.lastIndexOf(':');
    if(colon<0){unspecified++;continue;}
    try{double length=Double.parseDouble(raw.substring(colon+1));if(Double.isNaN(length)||Double.isInfinite(length)||length<=0||length>beats)throw new NumberFormatException();used+=length;}
    catch(NumberFormatException e){throw new IllegalArgumentException("코드의 박 수는 0보다 크고 한 소절의 박 수 이하여야 합니다.");}
   }
   if(used>beats+0.00001||(unspecified>0&&used>=beats))throw new IllegalArgumentException("한 소절의 박 수가 초과되었습니다. |로 소절을 나눠 주세요.");
  }
 }
 public ChordSheetVO save(final ChordSheetVO v,final String user){
  if(!isAdmin(user)||!auth.buttonAllowed(user,"CHORD_SAVE"))throw new SecurityException("코드악보 관리자만 저장할 수 있습니다.");validate(v);
  final boolean create=v.getId()==null;
  final long id=create?jdbc.queryForObject("SELECT nextval('mp_chord_sheet_seq')",Long.class):v.getId();
  String sql=create?"INSERT INTO MP_CHORD_SHEET(TITLE,ARTIST,ORIGINAL_KEY,KEY_MODE,TIME_SIGNATURE,CHORD_CONTENT,SOURCE_NOTE,PUBLISH_YN,UPDATED_BY,UPDATED_AT,SHEET_ID,CREATED_BY) VALUES(?,?,?,?,?,?,?,?,?,CURRENT_TIMESTAMP,?,?)":"UPDATE MP_CHORD_SHEET SET TITLE=?,ARTIST=?,ORIGINAL_KEY=?,KEY_MODE=?,TIME_SIGNATURE=?,CHORD_CONTENT=?,SOURCE_NOTE=?,PUBLISH_YN=?,UPDATED_BY=?,UPDATED_AT=CURRENT_TIMESTAMP,VERSION_NO=VERSION_NO+1 WHERE SHEET_ID=? AND VERSION_NO=?";
  int changed=jdbc.update(sql,new PreparedStatementSetter(){public void setValues(PreparedStatement p)throws SQLException{
   p.setString(1,v.getTitle());p.setString(2,v.getArtist());p.setString(3,v.getOriginalKey());p.setString(4,v.getKeyMode());p.setString(5,v.getTimeSignature());p.setCharacterStream(6,new StringReader(v.getChordContent()),v.getChordContent().length());p.setString(7,v.getSourceNote());p.setString(8,v.getPublishYn());p.setString(9,user);p.setLong(10,id);if(create)p.setString(11,user);else p.setInt(11,v.getVersionNo());
  }});
  if(changed!=1)throw new java.util.ConcurrentModificationException("다른 화면에서 수정했거나 존재하지 않는 악보입니다. 목록에서 다시 불러와 주세요.");
  return get(id,true);
 }
}
