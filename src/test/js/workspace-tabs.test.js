'use strict';
const assert = require('assert');
const fs = require('fs');
const vm = require('vm');
const policy = require('../../main/webapp/resources/js/workspace-tab-policy.js');
const source = fs.readFileSync(require.resolve('../../main/webapp/resources/js/workspace-tabs.js'),'utf8');
class Element {
    constructor(tag) { this.tagName=tag; this.children=[]; this.attributes={}; this.listeners={}; this.dataset={}; this.hidden=false; this.classList={toggle:function(){},add:function(){}}; }
    appendChild(child) { if(child.parentNode) child.remove();this.children.push(child);child.parentNode=this;return child; }
    insertBefore(child,before) { this.children.splice(this.children.indexOf(before),0,child);child.parentNode=this; }
    remove() { if(this.parentNode){const p=this.parentNode;p.children.splice(p.children.indexOf(this),1);this.parentNode=null;} }
    setAttribute(k,v) { this.attributes[k]=v; }
    removeAttribute(k) { delete this.attributes[k]; }
    hasAttribute(k) { return k in this.attributes; }
    addEventListener(k,fn) { this.listeners[k]=fn; }
    scrollIntoView() {}
    focus() {}
    querySelector(tag) { return flatten(this).find(e=>e.tagName===tag); }
    closest() { return this; }
}
function flatten(root) { return root.children.flatMap(child=>[child].concat(flatten(child))); }
function setup(requested,initial) {
    const body=new Element('body'),main=new Element('main'),heading=new Element('h1');
    main.appendChild(heading);body.appendChild(main);
    const events={},storage=new Map(),key='spring-board.workspace.v1::test';
    if(initial)storage.set(key,JSON.stringify(initial));
    const location=new URL('http://localhost:8080/'+(requested?'?workspace='+encodeURIComponent(requested):''));
    const config={dataset:{context:'',user:'test'}};
    const document={body:body,getElementById:()=>config,querySelector:()=>main,querySelectorAll:()=>[],createElement:tag=>new Element(tag),addEventListener:(name,fn)=>{events[name]=fn;}};
    const window={location:location,WorkspaceTabPolicy:policy,addEventListener:function(){},history:{replaceState:(a,b,url)=>{location.href=new URL(url,location).href;}}};
    window.parent=window;
    vm.runInNewContext(source,{window,document,URL,URLSearchParams,sessionStorage:{setItem:(k,v)=>storage.set(k,v),getItem:k=>storage.get(k),removeItem:k=>storage.delete(k)}});
    events.DOMContentLoaded();
    function click(url) {const link=new Element('a');link.href=new URL(url,location).href;events.click({target:link,button:0,preventDefault:function(){}});}
    return {click,location,all:()=>flatten(body),tabs:()=>flatten(body).filter(e=>e.attributes.role==='tab'),state:()=>JSON.parse(storage.get(key)),home:()=>flatten(body).find(e=>e.className==='workspace-tab-panel workspace-home-panel')};
}
let app=setup();
assert.strictEqual(app.tabs().length,0);assert.strictEqual(app.home().hidden,false);
app.click('/chords');assert.strictEqual(app.tabs().length,1);assert.strictEqual(app.home().hidden,true);
app.click('/chords');assert.strictEqual(app.tabs().length,1);
app.click('/chords/admin');assert.strictEqual(app.tabs().length,2);
app.all().find(e=>e.className==='button button--small workspace-close-all').listeners.click();
assert.strictEqual(app.tabs().length,0);assert.strictEqual(app.home().hidden,false);
app.click('/chords');app.click('/chords/admin');
const detachedFrames=app.all().filter(e=>e.tagName==='iframe');
app.click('/');assert.strictEqual(app.tabs().length,0);assert.strictEqual(app.home().hidden,false);assert.deepStrictEqual(app.state().tabs,[]);assert.strictEqual(app.location.search,'');
detachedFrames.forEach(frame=>frame.listeners.load());assert.deepStrictEqual(app.state().tabs,[]);
for(let i=1;i<=10;i++)app.click('/board/readView?bno='+i);
assert.strictEqual(app.tabs().length,10);app.click('/board/readView?bno=11');assert.strictEqual(app.tabs().length,10);
assert.strictEqual(app.all().find(e=>e.className==='workspace-tab-notice').hidden,false);
app.click('/');assert.strictEqual(app.tabs().length,0);assert.strictEqual(app.home().hidden,false);
app.click('/chords');app.all().find(e=>e.attributes['aria-label']==='코드악보 조회 탭 닫기').listeners.click();
assert.strictEqual(app.tabs().length,0);assert.strictEqual(app.home().hidden,false);
let restored=setup('/chords/admin',{tabs:[{url:'/'},{url:'/chords'},{url:'/chords/admin'}],active:'/chords'});
assert.strictEqual(restored.tabs().length,2);assert.strictEqual(restored.state().active,'/chords/admin');assert.strictEqual(restored.home().hidden,true);
let dashboard=setup(null,{tabs:[{url:'/chords'}],active:'/chords'});
assert.strictEqual(dashboard.tabs().length,0);assert.deepStrictEqual(dashboard.state().tabs,[]);
console.log('Passed: dashboard reset, dashboard exclusion, duplicate reuse, 10 content tabs, last-tab close, stale frame loads, saved-tab migration.');
