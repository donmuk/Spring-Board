'use strict';
var assert = require('assert');
var policy = require('../../main/webapp/resources/js/workspace-tab-policy.js');
var origin = 'http://127.0.0.1:8080';
function page(url, context) { return policy.page(url, context || '', origin); }
var tabs = [];
['/board/list', '/board/writeView', '/chords', '/chords/admin', '/member/memberUpdateView', '/member/memberDeleteView', '/board/readView?bno=1', '/board/readView?bno=2', '/chords/view?id=morning', '/chords/view?id=walk'].forEach(function (url) {
    var next = page(url); assert.strictEqual(policy.decision(tabs,next),'create'); tabs.push(next);
});
assert.strictEqual(tabs.length,10);
assert.strictEqual(policy.decision(tabs,page('/')),'dashboard');
assert.strictEqual(policy.decision([],page('/')),'dashboard');
assert.strictEqual(policy.decision(tabs,page('/board/readView?bno=3')),'limit');
assert.strictEqual(policy.decision(tabs,page('/board/list?page=2&keyword=test')),'activate');
assert.strictEqual(policy.decision(tabs,page('/chords/admin')),'activate');
tabs.pop(); assert.strictEqual(policy.decision(tabs,page('/board/readView?bno=3')),'create');
assert.strictEqual(page('/board/readView?bno=1&page=3').key,page('/board/readView?bno=1&page=1').key);
assert.notStrictEqual(page('/board/readView?bno=1').key,page('/board/readView?bno=2').key);
['https://example.com/chords','javascript:alert(1)','//example.com/chords','/member/logout','/board/delete?bno=1','/resources/js/common.js','/board/readView?bno=invalid','http://user:secret@127.0.0.1:8080/chords'].forEach(function (url) { assert.strictEqual(page(url),null,url); });
assert.strictEqual(page('/other/chords','/study'),null);
assert.strictEqual(page('/study/chords','/study').title,'코드악보 조회');
assert.strictEqual(page('/study/','/study').key,'home');
assert.strictEqual(policy.decision(tabs,null),'invalid');
console.log('Passed: tab limit, duplicate reuse, close capacity, detail identities, URL validation, context path.');

assert.strictEqual(page('/workspace/menu/22').title,'업무 메뉴');
assert.strictEqual(page('/workspace/menu/nope'),null);
assert.strictEqual(page('/board/list').title,'MEMO');

assert.strictEqual(page('/common/menus').title,'메뉴관리');
assert.strictEqual(page('/common/permissions').title,'사용자별 권한관리');
assert.strictEqual(page('/common/codes').title,'공통코드관리');
