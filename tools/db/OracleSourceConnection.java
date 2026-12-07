import java.sql.*;
import javax.xml.parsers.DocumentBuilderFactory;
import org.w3c.dom.*;
/** Only used by the optional one-time Oracle import; never logs credentials. */
public final class OracleSourceConnection {
 private OracleSourceConnection(){}
 public static Connection open(String file)throws Exception{DocumentBuilderFactory f=DocumentBuilderFactory.newInstance();f.setFeature("http://apache.org/xml/features/disallow-doctype-decl",true);f.setFeature("http://xml.org/sax/features/external-general-entities",false);f.setFeature("http://xml.org/sax/features/external-parameter-entities",false);Document d=f.newDocumentBuilder().parse(file);NodeList beans=d.getElementsByTagName("bean");for(int i=0;i<beans.getLength();i++){Element b=(Element)beans.item(i);if(!b.getAttribute("id").equals("dataSource"))continue;java.util.Properties p=new java.util.Properties();NodeList props=b.getElementsByTagName("property");for(int j=0;j<props.getLength();j++){Element e=(Element)props.item(j);p.setProperty(e.getAttribute("name"),e.getAttribute("value"));}String url=p.getProperty("url","").replace("jdbc:log4jdbc:","jdbc:");if(!url.startsWith("jdbc:oracle:"))throw new IllegalArgumentException("A private legacy Oracle configuration is required");Class.forName("oracle.jdbc.OracleDriver");return DriverManager.getConnection(url,p.getProperty("username"),p.getProperty("password"));}throw new IllegalArgumentException("No Oracle datasource in the private configuration");}
}
