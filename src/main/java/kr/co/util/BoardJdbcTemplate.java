package kr.co.util;
import java.util.Locale;
import java.util.Map;
import javax.sql.DataSource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.ColumnMapRowMapper;
import org.springframework.jdbc.core.RowMapper;
/** PostgreSQL folds unquoted labels to lower case; retain the existing JSON field contract. */
public class BoardJdbcTemplate extends JdbcTemplate {
 public BoardJdbcTemplate(DataSource source){super(source);}
 @Override protected RowMapper<Map<String,Object>> getColumnMapRowMapper(){return new ColumnMapRowMapper(){
  @Override protected String getColumnKey(String name){return name.toUpperCase(Locale.ROOT);}
 };}
}
