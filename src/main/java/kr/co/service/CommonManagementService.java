package kr.co.service;
import java.util.*;
import javax.inject.Inject;
import javax.sql.DataSource;
import org.springframework.stereotype.Service;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.DataSourceTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
@Service
public class CommonManagementService {
 private final JdbcTemplate jdbc;private final TransactionTemplate tx;private final AuthorizationService auth;
 @Inject public CommonManagementService(DataSource ds,AuthorizationService auth){jdbc=new kr.co.util.BoardJdbcTemplate(ds);tx=new TransactionTemplate(new DataSourceTransactionManager(ds));this.auth=auth;}
 public void requireAdmin(String user){if(!auth.isAccountActive(user)||!auth.isSystemAdmin(user))throw new SecurityException("시스템 관리자 권한이 필요합니다.");}
 static String text(Map<String,Object> v,String key,int max,boolean required){String s=v.get(key)==null?"":String.valueOf(v.get(key)).trim();if((required&&s.isEmpty())||s.length()>max)throw new IllegalArgumentException(key+" 입력값을 확인해 주세요. 최대 "+max+"자입니다.");return s;}
 static long number(Object v){if(v==null||"".equals(v))return 0;try{return Long.parseLong(String.valueOf(v));}catch(Exception e){throw new IllegalArgumentException("번호·버전 입력값을 확인해 주세요.");}}
 static int sort(Object v){long n=number(v);if(n<0||n>99999)throw new IllegalArgumentException("정렬 순서는 0~99999입니다.");return (int)n;}
 static String yn(Map<String,Object> v,String key){String s=text(v,key,1,true);if(!s.equals("Y")&&!s.equals("N"))throw new IllegalArgumentException("사용 여부를 확인해 주세요.");return s;}
 public List<Map<String,Object>> chains(){return jdbc.queryForList("SELECT * FROM MP_AUTH_CHAIN ORDER BY SORT_ORDER,CHAIN_CODE");}
 public List<Map<String,Object>> menus(){return jdbc.queryForList("SELECT * FROM MP_MENU ORDER BY MENU_DEPTH,SORT_ORDER,MENU_ID");}
 public List<Map<String,Object>> users(){return jdbc.queryForList("SELECT USERID,USERNAME FROM MP_MEMBER ORDER BY USERID");}
 public Map<String,Object> saveMenu(Map<String,Object> v,String user){requireAdmin(user);return tx.execute(status->{
  long id=number(v.get("id")),parentId=number(v.get("parentId")),version=number(v.get("versionNo"));
  String code=text(v,"code",50,true),name=text(v,"name",60,true),type=text(v,"type",5,true),url=text(v,"url",300,false),role=text(v,"role",12,true),enabled=yn(v,"enabled");
  if(!code.matches("[A-Z][A-Z0-9_]{0,49}"))throw new IllegalArgumentException("메뉴 코드는 영문 대문자·숫자·밑줄로 입력해 주세요.");
  if(!Arrays.asList("GROUP","PAGE").contains(type)||!Arrays.asList("MEMBER","CHORD_ADMIN","SYSTEM_ADMIN").contains(role))throw new IllegalArgumentException("메뉴 유형·기본 접근을 확인해 주세요.");
  String chain=text(v,"chain",20,false);if(chain.isEmpty()){List<String> existing=jdbc.queryForList("SELECT CHAIN_CODE FROM MP_MENU WHERE MENU_ID=?",String.class,id);chain=existing.isEmpty()?"TOY":existing.get(0);}if(jdbc.queryForObject("SELECT COUNT(*) FROM MP_AUTH_CHAIN WHERE CHAIN_CODE=?",Integer.class,chain)!=1)throw new IllegalArgumentException("업무체인을 선택하세요.");
  if(id>0&&jdbc.queryForObject("SELECT COUNT(*) FROM MP_MENU WHERE MENU_ID=? AND CHAIN_CODE=?",Integer.class,id,chain)!=1)throw new IllegalArgumentException("기존 메뉴의 체인은 변경할 수 없습니다. 해당 체인에 새 메뉴를 등록하세요.");
  if(parentId>0&&jdbc.queryForObject("SELECT COUNT(*) FROM MP_MENU WHERE MENU_ID=? AND CHAIN_CODE=?",Integer.class,parentId,chain)!=1)throw new IllegalArgumentException("상위 메뉴는 같은 업무체인이어야 합니다.");
  int depth=1;if(parentId>0){List<Map<String,Object>> parents=jdbc.queryForList("SELECT MENU_DEPTH,MENU_TYPE FROM MP_MENU WHERE MENU_ID=? FOR UPDATE",parentId);if(parents.isEmpty()||!"GROUP".equals(parents.get(0).get("MENU_TYPE"))||parentId==id)throw new IllegalArgumentException("상위 메뉴는 다른 그룹 메뉴여야 합니다.");depth=((Number)parents.get(0).get("MENU_DEPTH")).intValue()+1;}
  if(depth>3)throw new IllegalArgumentException("메뉴는 최대 3단계까지 등록할 수 있습니다.");
  if(id>0){List<Map<String,Object>> old=jdbc.queryForList("SELECT * FROM MP_MENU WHERE MENU_ID=? FOR UPDATE",id);if(old.isEmpty())throw new IllegalArgumentException("메뉴가 없습니다.");Map<String,Object> o=old.get(0);
   if(!code.equals(o.get("MENU_CODE")))throw new IllegalArgumentException("등록된 메뉴 코드는 변경할 수 없습니다.");
   int childCount=jdbc.queryForObject("SELECT COUNT(*) FROM MP_MENU WHERE PARENT_ID=?",Integer.class,id);
   if(childCount>0&&(!"GROUP".equals(type)||depth!=((Number)o.get("MENU_DEPTH")).intValue()))throw new IllegalArgumentException("하위 메뉴가 있는 그룹의 유형·단계를 바꾸려면 하위 메뉴를 먼저 이동해 주세요.");
   if(code.startsWith("COMMON_")&&(!enabled.equals("Y")||!role.equals("SYSTEM_ADMIN")||!type.equals(o.get("MENU_TYPE"))||parentId!=(o.get("PARENT_ID")==null?0:((Number)o.get("PARENT_ID")).longValue())||!url.equals(o.get("MENU_URL")==null?"":o.get("MENU_URL"))))throw new IllegalArgumentException("공통관리 기본 메뉴의 접근·위치·URL은 변경할 수 없습니다.");
  }else{if(code.startsWith("COMMON_"))throw new IllegalArgumentException("COMMON_은 시스템 기본 메뉴용 예약 코드입니다.");id=jdbc.queryForObject("SELECT nextval('mp_menu_seq')",Long.class);}
  if(type.equals("GROUP"))url="";else{if(url.isEmpty())url="/workspace/menu/"+id;if(!NavigationMenuService.safeUrl(url))throw new IllegalArgumentException("URL은 내부 경로만 입력할 수 있습니다.");if(jdbc.queryForObject("SELECT COUNT(*) FROM MP_MENU WHERE MENU_URL=? AND MENU_ID<>?",Integer.class,url,id)>0)throw new IllegalArgumentException("같은 화면 URL을 가진 메뉴가 이미 있습니다.");}
  List<Map<String,Object>> exists=jdbc.queryForList("SELECT MENU_ID FROM MP_MENU WHERE MENU_ID=?",id);Object parent=parentId==0?null:parentId,pdepth=parentId==0?null:depth-1;
  if(exists.isEmpty())jdbc.update("INSERT INTO MP_MENU(MENU_ID,PARENT_ID,PARENT_DEPTH,MENU_DEPTH,MENU_CODE,MENU_NAME,MENU_TYPE,MENU_URL,SORT_ORDER,ENABLED_YN,ACCESS_ROLE,DESCRIPTION,CHAIN_CODE) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?)",id,parent,pdepth,depth,code,name,type,url.isEmpty()?null:url,sort(v.get("sortOrder")),enabled,role,text(v,"description",1000,false),chain);
  else if(jdbc.update("UPDATE MP_MENU SET PARENT_ID=?,PARENT_DEPTH=?,MENU_DEPTH=?,MENU_NAME=?,MENU_TYPE=?,MENU_URL=?,SORT_ORDER=?,ENABLED_YN=?,ACCESS_ROLE=?,DESCRIPTION=?,UPDATED_AT=CURRENT_TIMESTAMP,VERSION_NO=VERSION_NO+1 WHERE MENU_ID=? AND VERSION_NO=?",parent,pdepth,depth,name,type,url.isEmpty()?null:url,sort(v.get("sortOrder")),enabled,role,text(v,"description",1000,false),id,version)!=1)throw new ConcurrentModificationException("다른 화면에서 메뉴가 수정되었습니다. 다시 조회해 주세요.");
  return jdbc.queryForMap("SELECT * FROM MP_MENU WHERE MENU_ID=?",id);
 });}
 public Map<String,Object> permissions(String target){
  if(jdbc.queryForObject("SELECT COUNT(*) FROM MP_MEMBER WHERE USERID=?",Integer.class,target)!=1)throw new IllegalArgumentException("회원을 선택해 주세요.");
  Map<String,Object> result=new LinkedHashMap<String,Object>();result.put("systemAdmin",auth.isSystemAdmin(target));result.put("allowedMenus",auth.allowedMenuIds(target));result.put("allowedButtons",auth.buttons(target));
  result.put("menus",jdbc.queryForList("SELECT M.*,A.ALLOW_YN USER_ALLOW FROM MP_MENU M LEFT JOIN MP_USER_MENU_AUTH A ON A.MENU_ID=M.MENU_ID AND A.USERID=? ORDER BY M.MENU_DEPTH,M.SORT_ORDER,M.MENU_ID",target));
  result.put("buttons",jdbc.queryForList("SELECT B.*,M.MENU_NAME,A.ALLOW_YN USER_ALLOW FROM MP_BUTTON B JOIN MP_MENU M ON M.MENU_ID=B.MENU_ID LEFT JOIN MP_USER_BUTTON_AUTH A ON A.BUTTON_CODE=B.BUTTON_CODE AND A.USERID=? ORDER BY M.MENU_DEPTH,M.SORT_ORDER,B.SORT_ORDER",target));
  List<Integer> versions=jdbc.queryForList("SELECT VERSION_NO FROM MP_USER_AUTH_STATE WHERE USERID=?",Integer.class,target);result.put("versionNo",versions.isEmpty()?0:versions.get(0));return result;
 }
 @SuppressWarnings("unchecked")public Map<String,Object> savePermissions(Map<String,Object> v,String actor){requireAdmin(actor);return tx.execute(status->{
  String target=text(v,"userId",40,true);if(auth.isSystemAdmin(target))throw new IllegalArgumentException("시스템 관리자는 전체 권한을 유지하므로 사용자별 재정의를 저장하지 않습니다.");
  if(jdbc.queryForList("SELECT USERID FROM MP_MEMBER WHERE USERID=? FOR UPDATE",target).isEmpty())throw new IllegalArgumentException("대상 회원이 없습니다.");
  long version=number(v.get("versionNo"));List<Integer>versions=jdbc.queryForList("SELECT VERSION_NO FROM MP_USER_AUTH_STATE WHERE USERID=?",Integer.class,target);int stored=versions.isEmpty()?0:versions.get(0);if(version!=stored)throw new ConcurrentModificationException("다른 화면에서 권한이 변경되었습니다. 다시 조회해 주세요.");
  for(String kind:Arrays.asList("menus","buttons")){
   Object raw=v.get(kind);if(!(raw instanceof List)||((List<?>)raw).size()>1000)throw new IllegalArgumentException("권한 목록을 확인해 주세요.");
   Set<String>keys=new HashSet<String>();for(Object item:(List<?>)raw){if(!(item instanceof Map))throw new IllegalArgumentException("권한 항목이 올바르지 않습니다.");Map<String,Object> entry=(Map<String,Object>)item;
    String allow=text(entry,"allow",7,true);if(!Arrays.asList("Y","N","DEFAULT").contains(allow))throw new IllegalArgumentException("권한은 기본·허용·거부 중 선택해 주세요.");
    boolean menu=kind.equals("menus");Object key=menu?number(entry.get("menuId")):text(entry,"buttonCode",50,true);if(!keys.add(String.valueOf(key)))throw new IllegalArgumentException("중복 권한 항목입니다.");
    if(menu){List<String>roles=jdbc.queryForList("SELECT ACCESS_ROLE FROM MP_MENU WHERE MENU_ID=?",String.class,key);if(roles.isEmpty())throw new IllegalArgumentException("존재하지 않는 메뉴입니다.");if(roles.get(0).equals("SYSTEM_ADMIN")&&!allow.equals("DEFAULT"))throw new IllegalArgumentException("시스템 관리자 전용 메뉴는 일반 회원에게 재정의할 수 없습니다.");}
    else if(jdbc.queryForObject("SELECT COUNT(*) FROM MP_BUTTON WHERE BUTTON_CODE=?",Integer.class,key)!=1)throw new IllegalArgumentException("존재하지 않는 버튼입니다.");
    String table=menu?"MP_USER_MENU_AUTH":"MP_USER_BUTTON_AUTH",column=menu?"MENU_ID":"BUTTON_CODE";
    if(allow.equals("DEFAULT"))jdbc.update("DELETE FROM "+table+" WHERE USERID=? AND "+column+"=?",target,key);
    else{int changed=jdbc.update("UPDATE "+table+" SET ALLOW_YN=?,UPDATED_BY=?,UPDATED_AT=CURRENT_TIMESTAMP WHERE USERID=? AND "+column+"=?",allow,actor,target,key);if(changed==0)jdbc.update("INSERT INTO "+table+"(USERID,"+column+",ALLOW_YN,UPDATED_BY) VALUES(?,?,?,?)",target,key,allow,actor);}
   }
  }
  if(versions.isEmpty())jdbc.update("INSERT INTO MP_USER_AUTH_STATE(USERID,VERSION_NO,UPDATED_BY) VALUES(?,1,?)",target,actor);else jdbc.update("UPDATE MP_USER_AUTH_STATE SET VERSION_NO=VERSION_NO+1,UPDATED_BY=?,UPDATED_AT=CURRENT_TIMESTAMP WHERE USERID=?",actor,target);
  return permissions(target);
 });}
 public List<Map<String,Object>> groups(){return jdbc.queryForList("SELECT * FROM MP_CODE_MASTER ORDER BY GROUP_CODE");}
 public List<Map<String,Object>> details(String group){return jdbc.queryForList("SELECT * FROM MP_CODE_DETAIL WHERE GROUP_CODE=? ORDER BY SORT_ORDER,DETAIL_CODE",group);}
 public Map<String,Object> saveCode(Map<String,Object> v,String actor,boolean detail){requireAdmin(actor);return tx.execute(status->{
  String group=text(v,"groupCode",40,true),code=detail?text(v,"detailCode",40,true):null;
  if(!group.matches("[A-Z][A-Z0-9_]{0,39}")||(detail&&!code.matches("[A-Z0-9_]{1,40}")))throw new IllegalArgumentException("코드 값은 영문 대문자·숫자·밑줄로 입력해 주세요.");
  if(detail&&jdbc.queryForObject("SELECT COUNT(*) FROM MP_CODE_MASTER WHERE GROUP_CODE=?",Integer.class,group)!=1)throw new IllegalArgumentException("코드 그룹을 먼저 등록해 주세요.");
  String table=detail?"MP_CODE_DETAIL":"MP_CODE_MASTER",where=detail?"GROUP_CODE=? AND DETAIL_CODE=?":"GROUP_CODE=?";Object[]keys=detail?new Object[]{group,code}:new Object[]{group};
  boolean exists=jdbc.queryForObject("SELECT COUNT(*) FROM "+table+" WHERE "+where,Integer.class,keys)>0,newItem=Boolean.TRUE.equals(v.get("isNew"));
  if(newItem&&exists)throw new IllegalArgumentException("이미 등록된 코드입니다. 목록에서 선택해 수정해 주세요.");if(!newItem&&!exists)throw new IllegalArgumentException("수정할 코드가 없습니다.");
  LinkedHashMap<String,Object>fields=new LinkedHashMap<String,Object>();fields.put(detail?"DETAIL_NAME":"GROUP_NAME",text(v,"name",100,true));if(detail)fields.put("SORT_ORDER",sort(v.get("sortOrder")));else fields.put("DESCRIPTION",text(v,"description",500,false));fields.put("ENABLED_YN",yn(v,"enabled"));
  Object attrs=v.get("attributes");if(!(attrs instanceof List)||((List<?>)attrs).size()!=10)throw new IllegalArgumentException("관리항목은 정확히 10개를 전달해 주세요.");
  for(int i=0;i<10;i++){Object value=((List<?>)attrs).get(i);String valueText=value==null?"":String.valueOf(value).trim();if(valueText.length()>(detail?200:60))throw new IllegalArgumentException("관리항목 "+(i+1)+"의 길이를 확인해 주세요.");fields.put(String.format(detail?"ATTR%02d":"ATTR_NAME%02d",i+1),valueText.isEmpty()?null:valueText);}
  fields.put("UPDATED_BY",actor);
  if(newItem){LinkedHashMap<String,Object>all=new LinkedHashMap<String,Object>();all.put("GROUP_CODE",group);if(detail)all.put("DETAIL_CODE",code);all.putAll(fields);all.put("CREATED_BY",actor);String columns=String.join(",",all.keySet()),placeholders=String.join(",",Collections.nCopies(all.size(),"?"));jdbc.update("INSERT INTO "+table+"("+columns+") VALUES("+placeholders+")",all.values().toArray());}
  else{List<String>assign=new ArrayList<String>();for(String field:fields.keySet())assign.add(field+"=?");List<Object>params=new ArrayList<Object>(fields.values());Collections.addAll(params,keys);params.add(number(v.get("versionNo")));if(jdbc.update("UPDATE "+table+" SET "+String.join(",",assign)+",UPDATED_AT=CURRENT_TIMESTAMP,VERSION_NO=VERSION_NO+1 WHERE "+where+" AND VERSION_NO=?",params.toArray())!=1)throw new ConcurrentModificationException("다른 화면에서 코드가 수정되었습니다. 다시 조회해 주세요.");}
  return jdbc.queryForMap("SELECT * FROM "+table+" WHERE "+where,keys);
 });}
}
