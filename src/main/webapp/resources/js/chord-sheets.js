(function () {
    'use strict';
    var app=document.getElementById('chord-app');
    if (!app) return;
    var core=window.ChordSheetCore;
    function request(path,options) {
        return fetch(app.dataset.base+path,Object.assign({credentials:'same-origin',headers:{'Accept':'application/json'}},options||{})).then(function(response) {
            return response.json().catch(function(){return {};}).then(function(data){if(!response.ok)throw new Error(data.message||'요청을 처리할 수 없습니다. 로그인과 연결 상태를 확인해 주세요.');return data;});
        });
    }
    function normalize(v) {return {id:v.id,title:v.title,artist:v.artist,key:v.originalKey,mode:v.keyMode==='MINOR'?'m':'',meter:v.timeSignature,content:v.chordContent||'',sourceNote:v.sourceNote||'',publishYn:v.publishYn,versionNo:v.versionNo};}
    var active=null, shift=0;
    function el(tag,classes,text) { var node=document.createElement(tag); if(classes)node.className=classes;if(text!==undefined)node.textContent=text;return node; }
    function transpose(chord) { return core.transpose(chord,shift,document.getElementById('accidental').value==='flat'); }
    function render() {
        if(!active)return;
        var content=document.getElementById('sheet-content'),parsed=core.parse(active.content,active.meter);
        var wrap=document.getElementById('measure-break'),beats=document.getElementById('show-beats');
        content.textContent='';
        content.classList.toggle('is-measure-break',!wrap||wrap.checked);
        content.classList.toggle('is-beat-hidden',beats&&!beats.checked);
        parsed.blocks.forEach(function(block) {
            if(block.type==='section') {content.appendChild(el('h3','chord-section',block.title));return;}
            if(block.type==='space') {content.appendChild(el('div','chord-spacer'));return;}
            var row=el('div','chord-line');
            block.measures.forEach(function(measure) {
                var bar=el('div','chord-measure');
                var beatRow=el('div','chord-beat-grid');beatRow.style.setProperty('--beat-count',String(parsed.beats));
                beatRow.setAttribute('aria-label',parsed.meter+' 박자 번호');
                for(var beat=1;beat<=parsed.beats;beat++)beatRow.appendChild(el('span','',String(beat)));
                bar.appendChild(beatRow);
                if(measure.prefix)bar.appendChild(el('div','chord-measure-prefix',measure.prefix));
                var body=el('div','chord-measure-body');
                measure.tokens.forEach(function(token) {
                    var cell=el('span','chord-syllable');cell.style.flex=String(token.duration)+' 1 0';
                    cell.appendChild(el('strong','chord-symbol',transpose(token.chord)));
                    cell.appendChild(el('span','chord-lyric',token.lyric||'\u00a0'));body.appendChild(cell);
                });
                if(measure.tokens.length&&measure.remaining>0) {var rest=el('span','chord-measure-rest');rest.style.flex=String(measure.remaining)+' 1 0';body.appendChild(rest);}
                if(!measure.tokens.length&&!measure.prefix)body.appendChild(el('span','chord-rest-label','쉼'));
                bar.appendChild(body);row.appendChild(bar);
            });
            content.appendChild(row);
        });
        document.getElementById('current-key').textContent=transpose(active.key)+active.mode;
        document.getElementById('shift-label').textContent=shift===0?'원키':(shift>0?'+':'')+shift+' 반음';
        var time=document.getElementById('sheet-time');time.textContent='박자 '+active.meter;time.hidden=!!(beats&&!beats.checked);
    }
    function selectSheet(sheet) {
        active=sheet;shift=0;
        document.getElementById('sheet-title').textContent=sheet.title;
        var artist=document.getElementById('sheet-artist');if(artist)artist.textContent=sheet.artist;
        document.getElementById('sheet-meta').textContent='원키 '+sheet.key+sheet.mode;
        render();
    }
    document.querySelectorAll('[data-shift]').forEach(function(button) {button.addEventListener('click',function(){shift=Math.max(-12,Math.min(12,shift+Number(button.dataset.shift)));render();});});
    if(document.getElementById('reset-key')) {
        document.getElementById('reset-key').addEventListener('click',function(){shift=0;render();});
        ['accidental','measure-break','show-beats'].forEach(function(id){document.getElementById(id).addEventListener('change',render);});
        document.getElementById('sheet-size').addEventListener('change',function(event){document.getElementById('sheet-content').style.fontSize=event.target.value+'px';});
    }
    var search=document.getElementById('chord-search');
    if(search) {
        function openSheet(sheet) {
            if(app.dataset.canView==='false'){document.getElementById('chord-api-status').textContent='악보 보기 권한이 없습니다.';return;}
            var url=app.dataset.base+'/view?id='+encodeURIComponent(sheet.id);
            if(window.parent!==window)window.parent.postMessage({type:'workspace:open',url:url},window.location.origin);
            else window.location.href=app.dataset.base.replace(/\/chords$/,'')+'/?workspace='+encodeURIComponent(url);
        }
        var publicPage=1,publicPages=1,requestNumber=0;
        async function searchSheets(page) {
            var number=++requestNumber,status=document.getElementById('chord-api-status');status.textContent='악보를 불러오는 중입니다.';
            try {
                var keyword=document.getElementById('chord-keyword').value.trim();
                var data=await request('/api/sheets?keyword='+encodeURIComponent(keyword)+'&page='+(page||1));
                if(number!==requestNumber)return;
                var results=document.getElementById('chord-results');results.textContent='';
                data.items.map(normalize).forEach(function(sheet,index){
                    var row=el('tr','chord-table-row');row.tabIndex=0;row.setAttribute('aria-label',sheet.title+' 코드악보 보기');
                    row.appendChild(el('td','chord-table-number',String((data.page-1)*data.pageSize+index+1)));
                    row.appendChild(el('td','chord-table-title',sheet.title));row.appendChild(el('td','',sheet.artist));
                    row.appendChild(el('td','',sheet.key+sheet.mode));row.appendChild(el('td','',sheet.meter));
                    var action=el('td',''),button=el('button','button button--primary button--small','보기');button.type='button';button.dataset.buttonCode='CHORD_VIEW';button.setAttribute('aria-label',sheet.title+' 코드악보 보기');
                    button.addEventListener('click',function(event){event.stopPropagation();openSheet(sheet,button);});action.appendChild(button);row.appendChild(action);
                    row.addEventListener('click',function(){openSheet(sheet,row);});
                    row.addEventListener('keydown',function(event){if(event.target===row&&(event.key==='Enter'||event.key===' ')){event.preventDefault();openSheet(sheet,row);}});results.appendChild(row);
                });
                publicPage=data.page;publicPages=data.pageCount;status.textContent='';
                document.getElementById('result-count').textContent='총 '+data.total+'곡';
                document.getElementById('chord-empty').hidden=data.total!==0;document.getElementById('chord-table-panel').hidden=data.total===0;
                document.getElementById('chord-page').textContent=publicPage+' / '+publicPages;
                document.getElementById('chord-prev').disabled=publicPage<=1;document.getElementById('chord-next').disabled=publicPage>=publicPages;
            } catch(error) {if(number===requestNumber){status.textContent=error.message;document.getElementById('chord-table-panel').hidden=true;}}
        }
        document.getElementById('chord-prev').addEventListener('click',function(){searchSheets(publicPage-1);});
        document.getElementById('chord-next').addEventListener('click',function(){searchSheets(publicPage+1);});
        window.addEventListener('message',function(event){if(event.origin===window.location.origin&&event.source===window.parent&&event.data&&event.data.type==='chords:refresh')searchSheets(publicPage);});
        search.addEventListener('submit',function(event){event.preventDefault();searchSheets();});
        ['clear-search','empty-reset'].forEach(function(id){document.getElementById(id).addEventListener('click',function(){document.getElementById('chord-keyword').value='';searchSheets();});});
        searchSheets();
    }
    if(document.getElementById('sheet-detail')) {
        var id=new URLSearchParams(window.location.search).get('id');
        request('/api/sheets/'+encodeURIComponent(id||'0')).then(function(sheet){selectSheet(normalize(sheet));}).catch(function(error){
            document.getElementById('sheet-detail').hidden=true;var missing=document.getElementById('sheet-missing');missing.hidden=false;missing.querySelector('p').textContent=error.message;
        });
    }
    var editor=document.getElementById('chord-editor');
    if(editor) {
        var source=document.getElementById('edit-content'),meter=document.getElementById('edit-time'),editing=null,adminPage=1,adminPages=1,adminRequest=0,saving=false;
        var editorStatus=document.getElementById('editor-status'),saveState=document.getElementById('editor-save-state');
        function validate(){var errors=core.parse(source.value,meter.value).errors;source.setCustomValidity(errors.length?errors[0]:'');return errors.length===0;}
        function values(){return {id:editing?editing.id:null,versionNo:editing?editing.versionNo:0,title:document.getElementById('edit-title').value.trim(),artist:document.getElementById('edit-artist').value.trim(),originalKey:document.getElementById('edit-key').value,keyMode:document.getElementById('edit-mode').value==='m'?'MINOR':'MAJOR',timeSignature:meter.value,chordContent:source.value,sourceNote:document.getElementById('edit-source').value,publishYn:document.getElementById('edit-published').value};}
        function preview(){validate();if(!editor.reportValidity())return false;selectSheet(normalize(values()));return true;}
        function fill(v){
            editing=v;document.getElementById('edit-title').value=v.title;document.getElementById('edit-artist').value=v.artist;document.getElementById('edit-key').value=v.originalKey;document.getElementById('edit-mode').value=v.keyMode==='MINOR'?'m':'';meter.value=v.timeSignature;source.value=v.chordContent;document.getElementById('edit-source').value=v.sourceNote||'';document.getElementById('edit-published').value=v.publishYn;validate();selectSheet(normalize(v));saveState.textContent='저장됨 #'+v.id;
        }
        async function adminList(page){
            var number=++adminRequest,status=document.getElementById('admin-list-status');status.textContent='목록을 불러오는 중입니다.';
            try{var data=await request('/api/admin/sheets?keyword='+encodeURIComponent(document.getElementById('admin-keyword').value)+'&page='+(page||1));if(number!==adminRequest)return;
                var rows=document.getElementById('admin-sheet-results');rows.textContent='';
                data.items.forEach(function(v){var row=el('tr','');[v.title,v.artist,v.originalKey+(v.keyMode==='MINOR'?'m':''),v.timeSignature,v.publishYn==='Y'?'공개':'비공개'].forEach(function(text){row.appendChild(el('td','',text));});
                    var cell=el('td',''),button=el('button','button button--primary button--small','수정');button.type='button';button.dataset.buttonCode='CHORD_EDIT';button.setAttribute('aria-label',v.title+' 수정');button.addEventListener('click',async function(){try{fill(await request('/api/admin/sheets/'+v.id));editorStatus.textContent='악보를 불러왔습니다. 수정 후 저장해 주세요.';document.getElementById('edit-title').focus();}catch(error){editorStatus.textContent=error.message;}});cell.appendChild(button);row.appendChild(cell);rows.appendChild(row);
                });adminPage=data.page;adminPages=data.pageCount;status.textContent='총 '+data.total+'곡';document.getElementById('admin-page').textContent=adminPage+' / '+adminPages;document.getElementById('admin-prev').disabled=adminPage<=1;document.getElementById('admin-next').disabled=adminPage>=adminPages;
            }catch(error){if(number===adminRequest)status.textContent=error.message;}
        }
        source.addEventListener('input',validate);meter.addEventListener('change',validate);
        editor.addEventListener('input',function(){saveState.textContent='저장 전';});editor.addEventListener('change',function(){saveState.textContent='저장 전';});
        document.getElementById('preview-sheet').addEventListener('click',function(){if(preview())editorStatus.textContent='미리보기를 적용했습니다. 변경 내용은 저장 버튼으로 저장하세요.';});
        document.getElementById('new-sheet').addEventListener('click',function(){if(saveState.textContent==='저장 전'&&!window.confirm('저장하지 않은 내용을 지우고 새 악보를 작성할까요?'))return;editor.reset();editing=null;source.setCustomValidity('');active=null;document.getElementById('sheet-content').textContent='새 악보를 입력해 주세요.';document.getElementById('sheet-title').textContent='새 코드악보';document.getElementById('sheet-artist').textContent='';saveState.textContent='새 악보';editorStatus.textContent='새 악보를 작성하고 저장해 주세요.';document.getElementById('edit-title').focus();});
        editor.addEventListener('submit',async function(event){event.preventDefault();if(saving||!preview())return;saving=true;var button=document.getElementById('save-sheet');button.disabled=true;
            try{var saved=await request('/api/admin/save',{method:'POST',headers:{'Accept':'application/json','Content-Type':'application/json','X-Chord-CSRF':app.dataset.csrf},body:JSON.stringify(values())});fill(saved);editorStatus.textContent='DB에 저장했습니다.';await adminList(adminPage);if(window.parent!==window)window.parent.postMessage({type:'workspace:chords-changed'},window.location.origin);}
            catch(error){editorStatus.textContent=error.message;}finally{saving=false;button.disabled=false;}
        });
        document.getElementById('admin-sheet-search').addEventListener('submit',function(event){event.preventDefault();adminList(1);});document.getElementById('admin-prev').addEventListener('click',function(){adminList(adminPage-1);});document.getElementById('admin-next').addEventListener('click',function(){adminList(adminPage+1);});adminList(1);
    }
}());
