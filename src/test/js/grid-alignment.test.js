'use strict';
const assert=require('assert');const alignment=require('../../main/webapp/resources/js/grid-alignment.js');
assert.equal(alignment.infer('금액',[100,10000]),'right');
assert.equal(alignment.infer('value',['100','2,000','-20']),'right');
assert.equal(alignment.infer('사용률',['10%','100%']),'right');
assert.equal(alignment.infer('DAY_TEXT',['2026-12-01','2026-12-12']),'center');
assert.equal(alignment.infer('이름',['가나다','라마바']),'center');
assert.equal(alignment.infer('이름',['가나다','라마바 사']),'left');
assert.equal(alignment.infer('메모',['메모 내용']),'left');
assert.equal(alignment.infer('GROUP_CODE',['A','LONG_CODE']),'left');
assert.equal(alignment.infer('기타',[]),'left');
assert.equal(alignment.infer('개수',[0,10,null]),'right');
console.log('Passed: numeric right, fixed format/equal lengths centered, variable text left, empty/null data.');

assert.equal(alignment.infer('GROUP_CODE',['001','002']),'right');
assert.equal(alignment.infer('GROUP_CODE',['AA','BB']),'center');
