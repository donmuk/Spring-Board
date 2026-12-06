import java.sql.*;import java.util.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.*;
import org.springframework.transaction.support.TransactionTemplate;
import kr.co.service.*;
public class ScheduleCheck {
 static Map<String,Object>map(Object...kv){Map<String,Object>m=new HashMap<>();for(int i=0;i<kv.length;i+=2)m.put((String)kv[i],kv[i+1]);return m;}
 static void ok(boolean b,String text){if(!b)throw new IllegalStateException(text);}
 static Map<String,Object>event(String title,String kind,String start,String end){return map("title",title,"repeatKind",kind,"start",start,"end",end,"allDay","N","color","#187d70","interval",1,"until","","weekDays","1,3","description","검증","location","회의실");}
 static void rejected(Runnable f,String msg){boolean caught=false;try{f.run();}catch(IllegalArgumentException|SecurityException|ConcurrentModificationException e){caught=true;}ok(caught,msg);}
 public static void main(String[]args)throws Exception{try(Connection c=BoardSchemaTool.connect(args[0])){SingleConnectionDataSource ds=new SingleConnectionDataSource(c,true);JdbcTemplate db=new JdbcTemplate(ds);ScheduleService svc=new ScheduleService(ds);
 new TransactionTemplate(new DataSourceTransactionManager(ds)).execute(tx->{try{
  String u="ZZ_SC_VERIFY",other="ZZ_SC_OTHER";for(String user:Arrays.asList(u,other))db.update("INSERT INTO MP_MEMBER(USERID,USERPASS,USERNAME) VALUES(?,'not-a-login-password','일정 롤백 검증')",user);
  Map<String,Object>weekly=svc.saveEvent(u,event("주간","WEEKLY","2026-12-07T09:00","2026-12-07T10:00"),false);long id=((Number)weekly.get("EVENT_ID")).longValue();
  List<Map<String,Object>>list=svc.calendar(u,"2026-12-07","2026-12-14");ok(list.size()==2,"Weekly weekday expansion failed");ok(list.get(0).get("start").equals("2026-12-07T09:00")&&list.get(1).get("start").equals("2026-12-09T09:00"),"Weekly weekdays incorrect");
  svc.exclude(u,map("id",id,"versionNo",0,"date","2026-12-09"),false);ok(svc.calendar(u,"2026-12-07","2026-12-14").size()==1,"Occurrence cancellation failed");
  Map<String,Object>stale=event("stale","WEEKLY","2026-12-07T09:00","2026-12-07T10:00");stale.put("id",id);stale.put("versionNo",0);rejected(()->svc.saveEvent(u,stale,false),"Stale version accepted");
  rejected(()->svc.exclude(other,map("id",id,"versionNo",1,"date","2026-12-07"),false),"Other user cancelled event");ok(svc.calendar(other,"2026-12-01","2027-01-01").isEmpty(),"Events exposed to another user");
  svc.saveEvent(u,event("월말","MONTHLY","2026-01-31T09:00","2026-01-31T10:00"),true);ok(svc.calendar(u,"2026-02-01","2026-03-01").isEmpty(),"Nonexistent February 31 was clamped");ok(svc.calendar(u,"2026-03-01","2026-04-01").size()==1,"Monthly recurrence missing March 31");
  Map<String,Object>daily=event("격일","DAILY","2026-11-01T09:00","2026-11-01T10:00");daily.put("interval",2);daily.put("until","2026-11-05");svc.saveEvent(u,daily,false);ok(svc.calendar(u,"2026-11-01","2026-11-10").size()==3,"Daily interval or inclusive until failed");
  Map<String,Object>all=event("종일","NONE","2026-10-31T00:00","2026-11-02T00:00");all.put("allDay","Y");Map<String,Object>saved=svc.saveEvent(u,all,false);list=svc.calendar(u,"2026-11-01","2026-11-02");ok(list.size()==2,"Multiday crossing month not included");ok(svc.calendar(u,"2026-10-30","2026-10-31").isEmpty(),"Exclusive start-range boundary wrong");
  rejected(()->svc.calendar(u,"2026-01-01","2027-01-01"),"Unbounded expansion accepted");Map<String,Object>invalid=event("잘못된 시간","NONE","2026-12-01T11:00","2026-12-01T10:00");rejected(()->svc.saveEvent(u,invalid,false),"Negative duration accepted");
  long task=((Number)svc.saveTask(u,map("title","할 일","description","테스트","status","TODO","priority","HIGH","dueDate","2026-12-09")).get("id")).longValue();svc.saveTask(u,map("id",task,"versionNo",0,"title","할 일","description","테스트","status","DONE","priority","HIGH","dueDate","2026-12-09"));ok(svc.tasks(u).get(0).get("COMPLETED_AT")!=null,"Completion timestamp missing");svc.saveTask(u,map("id",task,"versionNo",1,"title","할 일","description","테스트","status","DOING","priority","NORMAL","dueDate",""));ok(svc.tasks(u).get(0).get("COMPLETED_AT")==null,"Reopen did not clear completion");rejected(()->svc.deleteTask(other,task,2),"Other user deleted task");
  svc.deleteEvent(u,id,1,true);ok(db.queryForObject("SELECT COUNT(*) FROM MP_SC_EXCEPTION WHERE EVENT_ID=?",Integer.class,id)==0,"Series delete left exceptions");
  System.out.println("PASS weekly weekdays, daily intervals/until, monthly missing-date handling, multiday overlap, exclusive boundaries, cancellation, stale versions, ownership, tasks completion/reopen, series cleanup");
 }finally{tx.setRollbackOnly();}return null;});ok(db.queryForObject("SELECT COUNT(*) FROM MP_MEMBER WHERE USERID IN('ZZ_SC_VERIFY','ZZ_SC_OTHER')",Integer.class)==0,"Test data remained");System.out.println("PASS all schedule test data rolled back");
 }}
}
