package kr.co.vo;
import java.util.*;
public class NavigationMenu {
 private long id;
 public long getId(){return id;}
 public void setId(long value){id=value;}
 private Long parentId;
 public Long getParentId(){return parentId;}
 public void setParentId(Long value){parentId=value;}
 private int depth;
 public int getDepth(){return depth;}
 public void setDepth(int value){depth=value;}
 private String code;
 public String getCode(){return code;}
 public void setCode(String value){code=value;}
 private String name;
 public String getName(){return name;}
 public void setName(String value){name=value;}
 private String type;
 public String getType(){return type;}
 public void setType(String value){type=value;}
 private String url;
 public String getUrl(){return url;}
 public void setUrl(String value){url=value;}
 private String description;
 public String getDescription(){return description;}
 public void setDescription(String value){description=value;}
 private final List<NavigationMenu> children=new ArrayList<NavigationMenu>();
 public List<NavigationMenu> getChildren(){return children;}
}
