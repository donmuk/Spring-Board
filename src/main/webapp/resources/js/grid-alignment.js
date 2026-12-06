(function(root,factory){if(typeof module==='object'&&module.exports)module.exports=factory();else root.GridAlignment=factory();}(typeof window==='undefined'?this:window,function(){
 'use strict';
 function infer(name,values){var items=(values||[]).filter(function(v){return v!==null&&v!==undefined&&String(v).trim()!=='';});var numeric=/AMOUNT|BALANCE|SPENT|REMAINING|SORT_ORDER|INCOME|EXPENSE|RATE|COUNT|QUANTITY|PRICE|금액|잔액|예산|사용액|사용률|수량|단가|순서|번호|단계/i.test(name);if(numeric)return 'right';
  if(items.length&&items.every(function(v){return typeof v==='number'||/^[+-]?(?:\d+|\d{1,3}(?:,\d{3})+)(?:\.\d+)?(?:%|원)?$/.test(String(v).trim());}))return 'right';
  if(/DATE|DAY_TEXT|DUE_TEXT|MONTH|TIME|일자|날짜|거래일|마감일|등록일|작성일|수정일|시작|종료|시간|예산 월/i.test(name))return 'center';
  var same=items.length&&items.every(function(v){return Array.from(String(v).trim()).length===Array.from(String(items[0]).trim()).length;});
  if(same&&(items.length>1||/CODE|STATUS|TYPE_TEXT|REPEAT_TEXT|PRIORITY_TEXT|WEEK_DAYS|USE_TEXT|ENABLED|ALLOW|코드|상태|유형|반복 주기|요일|박자|원키/i.test(name)))return 'center';return 'left';
 }
 return {infer:infer};
}));
