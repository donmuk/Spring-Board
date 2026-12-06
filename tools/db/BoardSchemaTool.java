import java.sql.*;
import java.nio.file.*;
import java.nio.charset.StandardCharsets;
import javax.xml.parsers.DocumentBuilderFactory;
import org.w3c.dom.*;
import java.util.*;

/** Local migration helper. Reads the existing datasource; never prints credentials. */
public class BoardSchemaTool {
    static String property(Element bean, String name) {
        NodeList list = bean.getElementsByTagName("property");
        for (int i=0;i<list.getLength();i++) {
            Element e=(Element)list.item(i);
            if (name.equals(e.getAttribute("name"))) return e.getAttribute("value");
        }
        throw new IllegalArgumentException("Missing datasource property: " + name);
    }
    static Connection connect(String config) throws Exception {
        DocumentBuilderFactory f=DocumentBuilderFactory.newInstance();
        f.setFeature("http://apache.org/xml/features/disallow-doctype-decl",true);
        Document doc=f.newDocumentBuilder().parse(config);
        NodeList beans=doc.getElementsByTagName("bean");
        for(int i=0;i<beans.getLength();i++) {
            Element b=(Element)beans.item(i);
            if("dataSource".equals(b.getAttribute("id"))) {
                Class.forName("oracle.jdbc.OracleDriver");
                return DriverManager.getConnection(property(b,"url").replace("jdbc:log4jdbc:","jdbc:"),property(b,"username"),property(b,"password"));
            }
        }
        throw new IllegalStateException("Datasource not found");
    }
    static void inspect(Connection c) throws Exception {
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT USER FROM DUAL")) {r.next();System.out.println("CONNECTED_SCHEMA="+r.getString(1));}
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT t.TABLE_NAME,c.COLUMN_NAME,c.DATA_TYPE,c.DATA_LENGTH,c.CHAR_LENGTH,c.NULLABLE,cc.COMMENTS FROM USER_TABLES t JOIN USER_TAB_COLUMNS c ON c.TABLE_NAME=t.TABLE_NAME LEFT JOIN USER_COL_COMMENTS cc ON cc.TABLE_NAME=c.TABLE_NAME AND cc.COLUMN_NAME=c.COLUMN_NAME WHERE t.TABLE_NAME LIKE 'MP_%' ORDER BY t.TABLE_NAME,c.COLUMN_ID")) {
            while(r.next()) System.out.println(r.getString(1)+"."+r.getString(2)+" "+r.getString(3)+" bytes="+r.getInt(4)+" chars="+r.getInt(5)+" nullable="+r.getString(6)+" comment="+r.getString(7));
        }
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT TABLE_NAME,CONSTRAINT_NAME,CONSTRAINT_TYPE,STATUS FROM USER_CONSTRAINTS WHERE TABLE_NAME LIKE 'MP_%' ORDER BY TABLE_NAME,CONSTRAINT_TYPE")) {while(r.next())System.out.println("CONSTRAINT "+r.getString(1)+" "+r.getString(2)+" "+r.getString(3)+" "+r.getString(4));}
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT SEQUENCE_NAME FROM USER_SEQUENCES ORDER BY SEQUENCE_NAME")) {while(r.next())System.out.println("SEQUENCE "+r.getString(1));}
        for(String table:new String[]{"MP_MEMBER","MP_BOARD","MP_REPLY","MP_FILE"}) {
            try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*) FROM "+table)) {r.next();System.out.println("ROW_COUNT "+table+"="+r.getLong(1));}
        }
        try(PreparedStatement s=c.prepareStatement("SELECT COUNT(*) FROM MP_MEMBER WHERE USERID=?")) {s.setString(1,"kodw");try(ResultSet r=s.executeQuery()){r.next();System.out.println("KODW_EXISTS="+(r.getInt(1)==1));}}
    }
    static Map<String,Long> counts(Connection c) throws Exception {
        Map<String,Long> result=new LinkedHashMap<String,Long>();
        for(String t:new String[]{"MP_MEMBER","MP_BOARD","MP_REPLY","MP_FILE"}) {
            try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*) FROM "+t)) {r.next();result.put(t,r.getLong(1));}
        }
        return result;
    }
    static void apply(Connection c,String file) throws Exception {
        String sql=new String(Files.readAllBytes(Paths.get(file)),StandardCharsets.UTF_8).replaceAll("(?m)^\\s*--[^\\r\\n]*","");
        for(String chunk:sql.split(";\\s*(?:\\r?\\n|$)")) {
            String statement=chunk.trim();if(statement.isEmpty())continue;
            String[] words=statement.split("\\s+");
            if(statement.startsWith("CREATE ")) {
                String type=words[1],name=words[2];
                try(PreparedStatement s=c.prepareStatement("SELECT OBJECT_TYPE FROM USER_OBJECTS WHERE OBJECT_NAME=?")) {
                    s.setString(1,name);try(ResultSet r=s.executeQuery()) {
                        if(r.next()) {
                            if(!type.equals(r.getString(1)))throw new IllegalStateException("Object type collision: "+name);
                            System.out.println("SKIPPED_EXISTING "+type+" "+name);continue;
                        }
                    }
                }
            }
            try(Statement s=c.createStatement()){s.execute(statement);}
            System.out.println("APPLIED "+words[0]+" "+(statement.startsWith("COMMENT")?words[2]+" "+words[3]:words[1]+" "+words[2]));
        }
        c.commit();
    }
    static void verify(Connection c) throws Exception {
        String tables="'MP_MEMBER','MP_BOARD','MP_REPLY','MP_FILE','MP_CHORD_ADMIN','MP_CHORD_SHEET'";
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT TABLE_NAME,COMMENTS FROM USER_TAB_COMMENTS WHERE TABLE_NAME IN ("+tables+") ORDER BY TABLE_NAME")) {
            int n=0;while(r.next()){n++;if(r.getString(2)==null)throw new IllegalStateException("Missing table comment: "+r.getString(1));System.out.println("TABLE_COMMENT_OK "+r.getString(1));}if(n!=6)throw new IllegalStateException("Expected six tables");
        }
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT TABLE_NAME,COUNT(*),SUM(CASE WHEN COMMENTS IS NULL THEN 1 ELSE 0 END) FROM USER_COL_COMMENTS WHERE TABLE_NAME IN ("+tables+") GROUP BY TABLE_NAME ORDER BY TABLE_NAME")) {
            while(r.next()){if(r.getInt(3)!=0)throw new IllegalStateException("Missing column comments");System.out.println("COLUMN_COMMENTS_OK "+r.getString(1)+"="+r.getInt(2));}
        }
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT CONSTRAINT_NAME,STATUS,VALIDATED FROM USER_CONSTRAINTS WHERE TABLE_NAME IN ('MP_CHORD_ADMIN','MP_CHORD_SHEET') ORDER BY CONSTRAINT_NAME")) {while(r.next()){if(!"ENABLED".equals(r.getString(2))||!"VALIDATED".equals(r.getString(3)))throw new IllegalStateException("Invalid constraint");System.out.println("CONSTRAINT_OK "+r.getString(1));}}
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT INDEX_NAME,STATUS FROM USER_INDEXES WHERE TABLE_NAME IN ('MP_CHORD_ADMIN','MP_CHORD_SHEET') ORDER BY INDEX_NAME")) {while(r.next()){if(!"VALID".equals(r.getString(2)))throw new IllegalStateException("Invalid index");System.out.println("INDEX_OK "+r.getString(1));}}
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*) FROM USER_SEQUENCES WHERE SEQUENCE_NAME='MP_CHORD_SHEET_SEQ'")){r.next();if(r.getInt(1)!=1)throw new IllegalStateException("Missing sequence");}
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*) FROM MP_CHORD_ADMIN WHERE USERID='kodw'")){r.next();if(r.getInt(1)!=1)throw new IllegalStateException("Missing kodw assignment");}
        long testId=999999999999999990L;
        try(PreparedStatement s=c.prepareStatement("SELECT COUNT(*) FROM MP_CHORD_SHEET WHERE SHEET_ID=?")){s.setLong(1,testId);try(ResultSet r=s.executeQuery()){r.next();if(r.getInt(1)!=0)throw new IllegalStateException("Verification ID already occupied");}}
        String content="{verse: 테스트}\n[C]검증용 [G/B]코드";
        try {
            try(PreparedStatement s=c.prepareStatement("INSERT INTO MP_CHORD_SHEET(SHEET_ID,TITLE,ARTIST,ORIGINAL_KEY,CHORD_CONTENT,CREATED_BY) VALUES(?,?,?,?,?,?)")) {
                s.setLong(1,testId);s.setString(2,"롤백 검증용 악보");s.setString(3,"테스트");s.setString(4,"C");s.setCharacterStream(5,new java.io.StringReader(content),content.length());s.setString(6,"kodw");s.executeUpdate();
            }
            try(PreparedStatement s=c.prepareStatement("SELECT KEY_MODE,PUBLISH_YN,DBMS_LOB.SUBSTR(CHORD_CONTENT,2000,1) FROM MP_CHORD_SHEET WHERE SHEET_ID=?")){s.setLong(1,testId);try(ResultSet r=s.executeQuery()){if(!r.next()||!"MAJOR".equals(r.getString(1))||!"N".equals(r.getString(2))||!content.equals(r.getString(3)))throw new IllegalStateException("Default or CLOB verification failed");}}
            String[] invalid={"ORIGINAL_KEY='H'","KEY_MODE='OTHER'","PUBLISH_YN='X'","TITLE='   '","CREATED_BY='__missing_chord_admin__'"};
            for(String change:invalid) {
                boolean rejected=false;
                try(Statement s=c.createStatement()){s.executeUpdate("UPDATE MP_CHORD_SHEET SET "+change+" WHERE SHEET_ID="+testId);}
                catch(SQLException e){if(e.getErrorCode()!=2290&&e.getErrorCode()!=2291)throw e;rejected=true;}
                if(!rejected)throw new IllegalStateException("Constraint accepted invalid value: "+change);
            }
            System.out.println("WRITE_VALIDATION_OK unicode CLOB, defaults, key/mode/publication/title checks, member FK");
        } finally {c.rollback();}
        try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT COUNT(*) FROM MP_CHORD_SHEET")){r.next();System.out.println("CHORD_SHEET_ROWS="+r.getLong(1));}
    }
    public static void main(String[] args) throws Exception {
        try(Connection c=connect(args[0])) {
            if(args.length==1) {inspect(c);return;}
            c.setAutoCommit(false);
            if("--verify".equals(args[1])){verify(c);return;}
            try(Statement s=c.createStatement();ResultSet r=s.executeQuery("SELECT USER FROM DUAL")){r.next();if(!"BOARD".equals(r.getString(1)))throw new IllegalStateException("Migration requires BOARD schema");}
            Map<String,Long> before=counts(c);
            apply(c,args[1]);verify(c);
            Map<String,Long> after=counts(c);
            if(!before.equals(after))throw new IllegalStateException("Existing row counts changed: "+before+" / "+after);
            System.out.println("EXISTING_ROW_COUNTS_UNCHANGED="+after);
            System.out.println("MIGRATION_AND_VERIFICATION_SUCCESS");
        }
    }
}
