'use strict';
const assert=require('assert'),fs=require('fs'),vm=require('vm');
const source=fs.readFileSync(require.resolve('../../main/webapp/resources/js/common-management.js'),'utf8');
class Node {
 constructor(tag){this.tagName=tag.toUpperCase();this.children=[];this.listeners={};this.dataset={};this.attributes={};this.value='';this.className='';this.disabled=false;this.required=false;this.readOnly=false;this._text='';this.classList={add:c=>{this.classList.toggle(c,true);},toggle:(c,v)=>{let classes=new Set(this.className.split(/\s+/).filter(Boolean));if(v===undefined)v=!classes.has(c);if(v)classes.add(c);else classes.delete(c);this.className=Array.from(classes).join(' ');}};}
 set textContent(v){this._text=String(v);this.children=[];}
 get textContent(){return this._text+this.children.map(c=>c.textContent).join('');}
 appendChild(n){this.children.push(n);n.parentNode=this;return n;}
 setAttribute(k,v){this.attributes[k]=String(v);}
 addEventListener(name,fn){(this.listeners[name]||(this.listeners[name]=[])).push(fn);}
 fire(name,extras){const event=Object.assign({target:this,stopPropagation(){},preventDefault(){}},extras||{});(this.listeners[name]||[]).forEach(fn=>fn(event));}
 querySelectorAll(selector){let found=[];function visit(n){n.children.forEach(c=>{if(selector.split(',').some(s=>c.tagName===s.trim().toUpperCase()))found.push(c);visit(c);});}visit(this);return found;}
 querySelector(s){return this.querySelectorAll(s)[0]||null;}
 reportValidity(){return(!this.required||this.value!=='')&&(!this.pattern||new RegExp('^(?:'+this.pattern+')$').test(this.value));}
 focus(){}
}
async function tick(){for(let i=0;i<10;i++)await new Promise(resolve=>setImmediate(resolve));}
async function main(){
 const ids={};['common-app','common-status','common-title','common-description','group-grid-head','group-grid-rows','group-grid-status','detail-grid-head','detail-grid-rows','detail-grid-status','detail-grid-group','group-add','group-reload','detail-add','detail-reload'].forEach(id=>{ids[id]=new Node('div');});
 ids['common-app'].dataset={kind:'codes',base:'/common/api',csrf:'test-token'};
 let groups=[{GROUP_CODE:'A',GROUP_NAME:'그룹A',ENABLED_YN:'Y',VERSION_NO:0,ATTR_NAME01:'국가'},{GROUP_CODE:'B',GROUP_NAME:'그룹B',ENABLED_YN:'Y',VERSION_NO:0}],details={A:[{GROUP_CODE:'A',DETAIL_CODE:'A1',DETAIL_NAME:'상세A',SORT_ORDER:10,ENABLED_YN:'Y',VERSION_NO:0}],B:[{GROUP_CODE:'B',DETAIL_CODE:'B1',DETAIL_NAME:'상세B',SORT_ORDER:10,ENABLED_YN:'Y',VERSION_NO:0}]},calls=[],pending={},delay=false;
 const clone=v=>JSON.parse(JSON.stringify(v));
 const response=data=>({ok:true,json:async()=>clone(data)});
 async function fetch(url,options){calls.push({url,options});let path=url.replace('/common/api','');if(path==='/code/groups'&&!options.method)return response(groups);
  if(path.indexOf('/code/details?group=')===0){let group=decodeURIComponent(path.split('=')[1]);if(delay)return new Promise(resolve=>{pending[group]=()=>resolve(response(details[group]||[]));});return response(details[group]||[]);}
  const v=JSON.parse(options.body);assert.strictEqual(options.headers['X-Common-CSRF'],'test-token');assert.strictEqual(v.attributes.length,10);
  if(path==='/code/groups/save'){const old=groups.find(g=>g.GROUP_CODE===v.groupCode);let saved={GROUP_CODE:v.groupCode,GROUP_NAME:v.name,DESCRIPTION:v.description,ENABLED_YN:v.enabled,VERSION_NO:old?old.VERSION_NO+1:0};v.attributes.forEach((a,i)=>saved['ATTR_NAME'+String(i+1).padStart(2,'0')]=a);groups=groups.filter(g=>g.GROUP_CODE!==v.groupCode).concat([saved]);return response(saved);}
  if(path==='/code/details/save'){let saved={GROUP_CODE:v.groupCode,DETAIL_CODE:v.detailCode,DETAIL_NAME:v.name,SORT_ORDER:v.sortOrder,ENABLED_YN:v.enabled,VERSION_NO:v.isNew?0:v.versionNo+1};v.attributes.forEach((a,i)=>saved['ATTR'+String(i+1).padStart(2,'0')]=a);details[v.groupCode]=(details[v.groupCode]||[]).filter(d=>d.DETAIL_CODE!==v.detailCode).concat([saved]);return response(saved);}throw new Error('Unexpected request '+path);
 }
 const window={confirm:()=>true};window.parent=window;
 vm.runInNewContext(source,{document:{getElementById:id=>ids[id],createElement:tag=>new Node(tag)},window,fetch,Array,Object,String,Number,Error,encodeURIComponent});await tick();
 function rows(master){return ids[master?'group-grid-rows':'detail-grid-rows'].children.filter(r=>r.dataset.rowKey);}
 function input(row,field){return row.querySelectorAll('input,select').find(n=>n.dataset.field===field);}
 function group(code){return rows(true).find(r=>input(r,'GROUP_CODE').value===code);}
 function change(row,field,value){let n=input(row,field);n.value=value;n.fire(field==='ENABLED_YN'?'change':'input');}
 function save(row){row.querySelector('button').fire('click');}
 assert.strictEqual(rows(true).length,2);assert.strictEqual(rows(false).length,1);assert.strictEqual(input(rows(false)[0],'DETAIL_CODE').value,'A1');assert(input(group('A'),'GROUP_CODE').readOnly);
 group('B').fire('click');await tick();assert.strictEqual(input(rows(false)[0],'DETAIL_CODE').value,'B1');assert(group('B').className.includes('is-selected'));
 delay=true;group('A').fire('click');await tick();group('B').fire('click');await tick();pending.B();await tick();pending.A();await tick();assert.strictEqual(input(rows(false)[0],'DETAIL_CODE').value,'B1','Older detail response must not replace the selected master');delay=false;
 change(group('B'),'GROUP_NAME','수정한 그룹B');save(group('B'));await tick();assert.strictEqual(groups.find(g=>g.GROUP_CODE==='B').GROUP_NAME,'수정한 그룹B');assert.strictEqual(input(rows(false)[0],'DETAIL_CODE').value,'B1');
 change(rows(false)[0],'DETAIL_NAME','수정한 상세B');change(rows(false)[0],'ATTR10','열 번째 값');save(rows(false)[0]);await tick();assert.strictEqual(details.B[0].DETAIL_NAME,'수정한 상세B');assert.strictEqual(details.B[0].ATTR10,'열 번째 값');
 ids['group-add'].fire('click');await tick();const newGroup=rows(true).find(r=>!input(r,'GROUP_CODE').readOnly);assert(newGroup);assert(ids['detail-add'].disabled);change(newGroup,'GROUP_CODE','NEW_GROUP');change(newGroup,'GROUP_NAME','새 그룹');save(newGroup);await tick();assert(!ids['detail-add'].disabled);assert.strictEqual(rows(false).length,0);
 ids['detail-add'].fire('click');await tick();change(rows(false)[0],'DETAIL_CODE','NEW1');change(rows(false)[0],'DETAIL_NAME','새 상세');save(rows(false)[0]);await tick();assert.strictEqual(details.NEW_GROUP[0].DETAIL_CODE,'NEW1');
 assert(calls.some(c=>c.url==='/common/api/code/details?group=B'));console.log('Passed: master row selection, detail filtering, stale response protection, inline updates, ten attributes, new master/detail rows and CSRF headers.');
}
main().catch(error=>{console.error(error);process.exitCode=1;});
