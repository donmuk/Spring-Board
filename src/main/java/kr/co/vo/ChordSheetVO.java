package kr.co.vo;
public class ChordSheetVO {
 private Long id;
 public Long getId(){return id;}
 public void setId(Long value){id=value;}
 private String title;
 public String getTitle(){return title;}
 public void setTitle(String value){title=value;}
 private String artist;
 public String getArtist(){return artist;}
 public void setArtist(String value){artist=value;}
 private String originalKey;
 public String getOriginalKey(){return originalKey;}
 public void setOriginalKey(String value){originalKey=value;}
 private String keyMode;
 public String getKeyMode(){return keyMode;}
 public void setKeyMode(String value){keyMode=value;}
 private String chordContent;
 public String getChordContent(){return chordContent;}
 public void setChordContent(String value){chordContent=value;}
 private String sourceNote;
 public String getSourceNote(){return sourceNote;}
 public void setSourceNote(String value){sourceNote=value;}
 private String publishYn;
 public String getPublishYn(){return publishYn;}
 public void setPublishYn(String value){publishYn=value;}
 private String timeSignature;
 public String getTimeSignature(){return timeSignature;}
 public void setTimeSignature(String value){timeSignature=value;}
 private int versionNo;
 public int getVersionNo(){return versionNo;}
 public void setVersionNo(int value){versionNo=value;}
}
