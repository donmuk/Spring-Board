(function(){
 'use strict';var app=document.getElementById('common-app');if(!app)return;
 var status=document.getElementById('common-status'),busy=false;
 function el(tag,text,cls){var n=document.createElement(tag);if(text!==undefined)n.textContent=text;if(cls)n.className=cls;return n;}
 function value(id){return document.getElementById(id).value;}
 function set(id,v){document.getElementById(id).value=v==null?'':v;}
 async function api(path,data){var options={credentials:'same-origin',headers:{Accept:'application/json'}};if(data){options.method='POST';options.headers['Content-Type']='application/json';options.headers['X-Common-CSRF']=app.dataset.csrf;options.body=JSON.stringify(data);}var response=await fetch(app.dataset.base+path,options);var result=await response.json().catch(function(){return {};});if(!response.ok)throw new Error(result.message||'요청을 처리할 수 없습니다. 로그인과 권한을 확인해 주세요.');return result;}
 async function run(fn){if(busy)return;busy=true;status.textContent='처리 중입니다.';try{await fn();}catch(error){status.textContent=error.message;}finally{busy=false;}}
 function button(text,fn){var b=el('button',text,'button button--small');b.type='button';b.addEventListener('click',function(){run(fn);});return b;}
 function rowValues(row,values){values.forEach(function(v){row.appendChild(el('td',v==null?'':String(v)));});}
 function notify(){if(window.parent!==window)window.parent.postMessage({type:'workspace:navigation-changed'},window.location.origin);}
 var kind=app.dataset.kind;
 if(kind==='menus'){
  document.getElementById('common-title').textContent='메뉴관리';document.getElementById('common-description').textContent='메뉴를 최대 3단계로 등록하고 표시 순서와 기본 접근을 관리합니다.';
  var menus=[],editing=null;var chainControl=document.getElementById('menu-chain');chainControl.addEventListener('change',parents);
  function parents(){var select=document.getElementById('menu-parent');select.textContent='';var top=el('option','최상위 메뉴');top.value='0';select.appendChild(top);menus.filter(function(m){return m.CHAIN_CODE===value('menu-chain')&&m.MENU_TYPE==='GROUP'&&m.MENU_DEPTH<3&&(!editing||m.MENU_ID!==editing.MENU_ID);}).forEach(function(m){var option=el('option',m.MENU_NAME+' ('+m.MENU_DEPTH+'단계)');option.value=m.MENU_ID;select.appendChild(option);});}
  function fill(m){editing=m;set('menu-chain',m?m.CHAIN_CODE:'TOY');chainControl.disabled=!!m;parents();set('menu-code',m?m.MENU_CODE:'');document.getElementById('menu-code').readOnly=!!m;set('menu-name',m?m.MENU_NAME:'');set('menu-parent',m&&m.PARENT_ID?m.PARENT_ID:0);set('menu-type',m?m.MENU_TYPE:'PAGE');set('menu-order',m?m.SORT_ORDER:60);set('menu-url',m?m.MENU_URL:'');set('menu-role',m?m.ACCESS_ROLE:'MEMBER');set('menu-enabled',m?m.ENABLED_YN:'Y');set('menu-description',m?m.DESCRIPTION:'');document.getElementById('menu-form-title').textContent=m?'메뉴 수정':'메뉴 등록';}
  async function load(){menus=await api('/menus');var body=document.getElementById('menu-rows');body.textContent='';var byParent={};menus.forEach(function(m){var key=m.PARENT_ID||0;(byParent[key]||(byParent[key]=[])).push(m);});function branch(parent){(byParent[parent]||[]).forEach(function(m){var row=el('tr');rowValues(row,[Array(m.MENU_DEPTH).join('　')+m.MENU_NAME,m.MENU_CODE,m.MENU_DEPTH]);var orderCell=el('td'),order=el('input',undefined,'input');order.type='number';order.min='0';order.max='99999';order.step='1';order.value=m.SORT_ORDER;order.setAttribute('aria-label',m.MENU_NAME+' 표시 순서');orderCell.appendChild(order);var orderSave=button('순서 저장',async function(){if(!(window.AppUI?AppUI.validate([order]):order.reportValidity()))return;await api('/menus/save',{id:m.MENU_ID,chain:m.CHAIN_CODE,versionNo:m.VERSION_NO,code:m.MENU_CODE,name:m.MENU_NAME,parentId:m.PARENT_ID||0,type:m.MENU_TYPE,sortOrder:order.value,url:m.MENU_URL||'',role:m.ACCESS_ROLE,enabled:m.ENABLED_YN,description:m.DESCRIPTION||''});await load();status.textContent=m.MENU_DEPTH+'단 메뉴 순서를 저장했습니다. 좌측 메뉴는 새로고침하면 반영됩니다.';notify();});orderSave.dataset.buttonCode='COMMON_MENU_SAVE';orderCell.appendChild(orderSave);row.appendChild(orderCell);rowValues(row,[m.ENABLED_YN==='Y'?'사용':'미사용']);var td=el('td');td.appendChild(button('수정',async function(){fill(m);status.textContent='선택한 메뉴를 수정하세요.';document.getElementById('menu-name').focus();}));row.appendChild(td);body.appendChild(row);branch(m.MENU_ID);});}branch(0);parents();}
  document.getElementById('menu-new').addEventListener('click',function(){fill(null);status.textContent='새 메뉴를 입력하세요.';});
  document.getElementById('menu-form').addEventListener('submit',function(event){event.preventDefault();run(async function(){var saved=await api('/menus/save',{id:editing?editing.MENU_ID:null,chain:value('menu-chain'),versionNo:editing?editing.VERSION_NO:0,code:value('menu-code'),name:value('menu-name'),parentId:value('menu-parent'),type:value('menu-type'),sortOrder:value('menu-order'),url:value('menu-url'),role:value('menu-role'),enabled:value('menu-enabled'),description:value('menu-description')});await load();fill(saved);status.textContent='메뉴를 저장했습니다. 좌측 메뉴는 다음 화면 갱신 시 반영됩니다.';notify();});});
  run(async function(){var chains=await api('/chains');chains.forEach(function(c){var o=el('option',c.CHAIN_NAME);o.value=c.CHAIN_CODE;chainControl.appendChild(o);});await load();fill(null);status.textContent='총 '+menus.length+'개 메뉴';});
 }else if(kind==='permissions'){
  document.getElementById('common-title').textContent='사용자별 권한관리';document.getElementById('common-description').textContent='사용자별 메뉴와 버튼의 기본·허용·거부 설정을 관리합니다.';
  var current=null,loadedUser=null,sequence=0;
  function overrideSelect(selected,disabled){var s=el('select',undefined,'select');[['DEFAULT','역할·기본 접근'],['Y','허용'],['N','거부']].forEach(function(pair){var o=el('option',pair[1]);o.value=pair[0];s.appendChild(o);});s.value=selected||'DEFAULT';s.disabled=disabled;return s;}
  function effective(row,allowed){row.appendChild(el('td',allowed?'허용':'차단','management-effective '+(allowed?'is-allowed':'is-denied')));}
  function render(data){current=data;var menuBody=document.getElementById('permission-menu-rows'),buttonBody=document.getElementById('permission-button-rows');menuBody.textContent='';buttonBody.textContent='';
   data.menus.forEach(function(m){var row=el('tr');rowValues(row,[m.MENU_NAME,m.MENU_DEPTH]);var cell=el('td'),select=overrideSelect(m.USER_ALLOW,data.systemAdmin||m.ACCESS_ROLE==='SYSTEM_ADMIN');select.dataset.menuId=m.MENU_ID;cell.appendChild(select);row.appendChild(cell);effective(row,data.allowedMenus.indexOf(m.MENU_ID)!==-1);menuBody.appendChild(row);});
   data.buttons.forEach(function(b){var row=el('tr');rowValues(row,[b.MENU_NAME+' / '+b.BUTTON_NAME]);var cell=el('td'),select=overrideSelect(b.USER_ALLOW,data.systemAdmin||b.BUTTON_CODE.indexOf('COMMON_')===0);select.dataset.buttonCode=b.BUTTON_CODE;cell.appendChild(select);row.appendChild(cell);effective(row,!!data.allowedButtons[b.BUTTON_CODE]);buttonBody.appendChild(row);});
   document.getElementById('permission-save').disabled=data.systemAdmin;status.textContent=data.systemAdmin?'시스템 관리자는 전체 권한을 유지합니다.':'설정을 변경한 뒤 사용자 권한 저장을 누르세요.';
  }
  async function load(){var user=value('permission-user'),request=++sequence;loadedUser=null;var data=await api('/permissions?userId='+encodeURIComponent(user));if(request!==sequence)return;loadedUser=user;render(data);}
  document.getElementById('permission-user').addEventListener('change',function(){load().catch(function(error){status.textContent=error.message;});});document.getElementById('permission-reload').addEventListener('click',function(){run(load);});
  document.getElementById('permission-save').addEventListener('click',function(){run(async function(){if(!current||loadedUser!==value('permission-user'))throw new Error('대상 사용자의 권한을 먼저 조회해 주세요.');var target=loadedUser;
   var menus=(window.AppUI?AppUI.controls('[data-menu-id]'):Array.from(document.querySelectorAll('[data-menu-id]'))).filter(function(s){return!s.disabled;}).map(function(s){return{menuId:Number(s.dataset.menuId),allow:s.value};});var buttons=(window.AppUI?AppUI.controls('select[data-button-code]'):Array.from(document.querySelectorAll('select[data-button-code]'))).filter(function(s){return!s.disabled;}).map(function(s){return{buttonCode:s.dataset.buttonCode,allow:s.value};});
   var data=await api('/permissions/save',{userId:target,versionNo:current.versionNo,menus:menus,buttons:buttons});if(value('permission-user')===target)render(data);status.textContent='사용자 권한을 저장했습니다. 다음 요청부터 적용됩니다.';notify();
  });});
  run(async function(){var users=await api('/users'),select=document.getElementById('permission-user');users.forEach(function(user){var option=el('option',user.USERID+' · '+user.USERNAME);option.value=user.USERID;select.appendChild(option);});if(users.length)await load();});

 }else{
  document.getElementById('common-title').textContent='공통코드관리';document.getElementById('common-description').textContent='master와 detail을 그리드에서 등록·수정합니다. master 행을 선택하면 상세 코드가 조회됩니다.';
  var masters=[],details=[],selected=null,serial=0,detailRequest=0;
  function makeRecord(data,isNew){return{data:Object.assign({},data),isNew:!!isNew,dirty:!!isNew,key:'code-row-'+(++serial)};}
  function hasDetailChanges(){return details.some(function(r){return r.dirty;});}
  function masterColumns(){var columns=[['GROUP_CODE','그룹 코드',40,true],['GROUP_NAME','그룹명',100,true],['DESCRIPTION','설명',500,false],['ENABLED_YN','사용',1,true]];for(var i=1;i<=10;i++)columns.push(['ATTR_NAME'+String(i).padStart(2,'0'),'관리항목 '+i+' 이름',60,false]);return columns;}
  function detailColumns(){var columns=[['DETAIL_CODE','상세 코드',40,true],['DETAIL_NAME','코드명',100,true],['SORT_ORDER','순서',5,true],['ENABLED_YN','사용',1,true]];for(var i=1;i<=10;i++)columns.push(['ATTR'+String(i).padStart(2,'0'),selected&&selected.data['ATTR_NAME'+String(i).padStart(2,'0')]||'관리항목 '+i,200,false]);return columns;}
  function buildHead(id,columns){var head=document.getElementById(id);head.textContent='';var row=el('tr');columns.forEach(function(c){var th=el('th',c[1]);th.scope='col';row.appendChild(th);});var th=el('th','저장');th.scope='col';th.className='code-grid-save-cell';row.appendChild(th);head.appendChild(row);}
  function field(record,column,master){
   var name=column[0],input;
   if(name==='ENABLED_YN'){input=el('select',undefined,'select');[['Y','사용'],['N','미사용']].forEach(function(pair){var option=el('option',pair[1]);option.value=pair[0];input.appendChild(option);});}
   else{input=el('input');input.className='input';input.maxLength=column[2];input.required=column[3];if(name==='SORT_ORDER'){input.type='number';input.min='0';input.max='99999';}else input.type='text';
    if(name==='GROUP_CODE'||name==='DETAIL_CODE'){input.readOnly=!record.isNew;input.pattern=name==='GROUP_CODE'?'[A-Z][A-Z0-9_]{0,39}':'[A-Z0-9_]{1,40}';}
   }
   input.value=record.data[name]==null?'':record.data[name];input.dataset.field=name;input.setAttribute('aria-label',(master?'master ':'detail ')+(record.data.GROUP_CODE||record.data.DETAIL_CODE||'새 행')+' '+column[1]);
   input.addEventListener(name==='ENABLED_YN'?'change':'input',function(){record.data[name]=input.value;record.dirty=true;record.element.classList.add('is-dirty');if(master&&selected===record)document.getElementById('detail-grid-group').textContent='선택 그룹: '+(record.data.GROUP_NAME||record.data.GROUP_CODE||'새 master')+(record.isNew?' · master를 먼저 저장해 주세요.':'');});return input;
  }
  function emptyRow(body,count,text){var row=el('tr'),cell=el('td',text,'code-grid-empty');cell.colSpan=count;row.appendChild(cell);body.appendChild(row);}
  function render(master){
   var rows=master?masters:details,columns=master?masterColumns():detailColumns(),body=document.getElementById(master?'group-grid-rows':'detail-grid-rows');body.textContent='';buildHead(master?'group-grid-head':'detail-grid-head',columns);
   rows.forEach(function(record){var row=el('tr');record.element=row;row.className='code-grid-row'+(record.dirty?' is-dirty':'')+(master&&selected===record?' is-selected':'');row.dataset.rowKey=record.key;
    if(master){row.tabIndex=0;row.setAttribute('aria-selected',String(selected===record));row.addEventListener('click',function(){choose(record).catch(function(error){status.textContent=error.message;});});row.addEventListener('keydown',function(event){if(event.target===row&&(event.key==='Enter'||event.key===' ')){event.preventDefault();choose(record).catch(function(error){status.textContent=error.message;});}});}
    columns.forEach(function(column){var cell=el('td');cell.appendChild(field(record,column,master));row.appendChild(cell);});var cell=el('td',undefined,'code-grid-save-cell'),save=el('button','저장','button button--primary button--small');save.type='button';save.dataset.buttonCode='COMMON_CODE_SAVE';save.setAttribute('aria-label',(master?'master':'detail')+' '+(record.data.GROUP_CODE||record.data.DETAIL_CODE||'새 행')+' 저장');save.addEventListener('click',function(event){event.stopPropagation();run(async function(){await saveRecord(record,master);});});cell.appendChild(save);row.appendChild(cell);record.controls=Array.from(row.querySelectorAll('input,select'));body.appendChild(row);
   });
   if(!rows.length)emptyRow(body,columns.length+1,master?'등록된 master가 없습니다. 행 추가로 등록하세요.':selected&&!selected.isNew?'상세 코드가 없습니다. 행 추가로 등록하세요.':'master 행을 먼저 선택해 주세요.');
   document.getElementById(master?'group-grid-status':'detail-grid-status').textContent=master?'총 '+masters.length+'개 그룹 · 변경된 행은 노란색으로 표시됩니다.':'상세 코드 '+details.length+'개';
  }
  function markSelection(){masters.forEach(function(record){if(record.element){record.element.classList.toggle('is-selected',record===selected);record.element.setAttribute('aria-selected',String(record===selected));}});}
  async function loadDetails(){
   var target=selected,request=++detailRequest;details=[];render(false);if(!target||target.isNew)return;
   document.getElementById('detail-grid-status').textContent='상세 코드를 조회하는 중입니다.';
   try{var rows=await api('/code/details?group='+encodeURIComponent(target.data.GROUP_CODE));if(request!==detailRequest||selected!==target)return;details=rows.map(function(data){return makeRecord(data,false);});render(false);}
   catch(error){if(request===detailRequest&&selected===target)document.getElementById('detail-grid-status').textContent=error.message;}
  }
  async function choose(record,force){
   if(selected===record&&!force)return true;
   if(!force&&hasDetailChanges()&&!window.confirm('저장하지 않은 상세 코드 변경을 버리고 다른 master를 조회할까요?'))return false;
   selected=record;markSelection();document.getElementById('detail-add').disabled=!record||record.isNew;document.getElementById('detail-reload').disabled=!record||record.isNew;
   document.getElementById('detail-grid-group').textContent=record?'선택 그룹: '+(record.data.GROUP_NAME||record.data.GROUP_CODE||'새 master')+(record.isNew?' · master를 먼저 저장해 주세요.':' ('+record.data.GROUP_CODE+')'):'master 행을 선택해 주세요.';
   await loadDetails();return true;
  }
  function values(record,master){var d=record.data,attributes=[];for(var i=1;i<=10;i++)attributes.push(d[(master?'ATTR_NAME':'ATTR')+String(i).padStart(2,'0')]||'');return{isNew:record.isNew,versionNo:d.VERSION_NO||0,groupCode:master?d.GROUP_CODE:selected.data.GROUP_CODE,detailCode:master?undefined:d.DETAIL_CODE,name:master?d.GROUP_NAME:d.DETAIL_NAME,description:master?d.DESCRIPTION:undefined,sortOrder:master?undefined:d.SORT_ORDER,enabled:d.ENABLED_YN,attributes:attributes};}
  async function saveRecord(record,master){
   var inputs=record.controls||Array.from(record.element.querySelectorAll('input,select'));for(var i=0;i<inputs.length;i++)if(!(window.AppUI?AppUI.validate([inputs[i]]):inputs[i].reportValidity())){status.textContent='필수 입력값과 코드 형식을 확인해 주세요.';return;}
   if(!master&&(!selected||selected.isNew))throw new Error('master를 먼저 저장해 주세요.');
   var wasNew=record.isNew,saved=await api(master?'/code/groups/save':'/code/details/save',values(record,master));record.data=saved;record.isNew=false;record.dirty=false;render(master);
   if(master&&selected===record){document.getElementById('detail-add').disabled=false;document.getElementById('detail-reload').disabled=false;document.getElementById('detail-grid-group').textContent='선택 그룹: '+saved.GROUP_NAME+' ('+saved.GROUP_CODE+')';if(wasNew)await loadDetails();else render(false);}
   status.textContent=master?'master 행을 저장했습니다.':'detail 행을 저장했습니다.';
  }
  async function loadMasters(){
   if((masters.some(function(r){return r.dirty;})||hasDetailChanges())&&!window.confirm('저장하지 않은 변경 내용을 버리고 다시 조회할까요?')){status.textContent='변경 내용을 유지했습니다.';return;}
   var previous=selected&&!selected.isNew?selected.data.GROUP_CODE:null,rows=await api('/code/groups');detailRequest++;details=[];selected=null;masters=rows.map(function(data){return makeRecord(data,false);});render(true);var next=masters.filter(function(r){return r.data.GROUP_CODE===previous;})[0]||masters[0]||null;await choose(next,true);status.textContent='master와 detail을 조회했습니다.';
  }
  document.getElementById('group-add').addEventListener('click',function(){run(async function(){var record=makeRecord({GROUP_CODE:'',GROUP_NAME:'',DESCRIPTION:'',ENABLED_YN:'Y'},true);masters.push(record);render(true);if(await choose(record,false)){if(window.AppUI)AppUI.focus(record.controls[0]);else record.element.querySelector('input').focus();}else{masters.splice(masters.indexOf(record),1);render(true);}status.textContent='새 master 행을 입력하고 저장하세요.';});});
  document.getElementById('group-reload').addEventListener('click',function(){run(loadMasters);});
  document.getElementById('detail-add').addEventListener('click',function(){if(!selected||selected.isNew)return;var record=makeRecord({DETAIL_CODE:'',DETAIL_NAME:'',SORT_ORDER:10,ENABLED_YN:'Y'},true);details.push(record);render(false);if(window.AppUI)AppUI.focus(record.controls[0]);else record.element.querySelector('input').focus();status.textContent='새 detail 행을 입력하고 저장하세요.';});
  document.getElementById('detail-reload').addEventListener('click',function(){run(async function(){if(hasDetailChanges()&&!window.confirm('저장하지 않은 상세 코드 변경을 버리고 다시 조회할까요?')){status.textContent='변경 내용을 유지했습니다.';return;}await loadDetails();status.textContent='detail을 다시 조회했습니다.';});});
  run(loadMasters);
 }
}());
