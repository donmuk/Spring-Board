(function (root, factory) {
    'use strict';
    if (typeof module === 'object' && module.exports) module.exports = factory();
    else root.ChordSheetCore = factory();
}(typeof window === 'undefined' ? this : window, function () {
    'use strict';
    var meters = ['2/4','3/4','4/4','6/8','9/8','12/8'];
    var sharp = ['C','C#','D','D#','E','F','F#','G','G#','A','A#','B'];
    var flat = ['C','Db','D','Eb','E','F','Gb','G','Ab','A','Bb','B'];
    var pitch = {C:0,D:2,E:4,F:5,G:7,A:9,B:11};
    function transpose(chord, steps, useFlat) {
        var match = chord.match(/^([A-G])([#b♯♭]?)([^/\s:\[\]]*)(?:\/([A-G])([#b♯♭]?))?$/);
        if (!match || steps === 0) return chord;
        function note(root, accidental) {
            var delta = accidental === '#' || accidental === '♯' ? 1 : accidental === 'b' || accidental === '♭' ? -1 : 0;
            return (useFlat ? flat : sharp)[((pitch[root] + delta + steps) % 12 + 12) % 12];
        }
        return note(match[1],match[2]) + match[3] + (match[4] ? '/' + note(match[4],match[5]) : '');
    }
    function parse(content, meter) {
        var errors = [], blocks = [];
        if (meters.indexOf(meter) === -1) { errors.push('지원하는 박자를 선택해 주세요.'); meter = '4/4'; }
        var beats = Number(meter.split('/')[0]);
        String(content).replace(/\r\n?/g,'\n').split('\n').forEach(function (line,lineIndex) {
            var section = line.trim().match(/^\{(?:verse|chorus|bridge|intro|outro):\s*(.*?)\}$/i);
            if (section) { blocks.push({type:'section',title:section[1]}); return; }
            if (!line.trim()) { blocks.push({type:'space'}); return; }
            var parts = line.split('|');
            if (parts.length > 1) {
                if (!parts[0].trim()) parts.shift();
                if (parts.length && !parts[parts.length-1].trim()) parts.pop();
            }
            var measures = parts.map(function (part,measureIndex) {
                var pieces = part.trim().split(/\[([^\]]+)\]/g), tokens = [], specified = 0, unspecified = 0;
                for (var i=1;i<pieces.length;i+=2) {
                    var raw=pieces[i], colon=raw.lastIndexOf(':'), chord=colon===-1?raw:raw.substring(0,colon);
                    var duration=colon===-1?null:Number(raw.substring(colon+1));
                    if (duration !== null && (!Number.isFinite(duration) || duration <= 0 || duration > beats)) {
                        errors.push((lineIndex+1)+'번째 줄 '+(measureIndex+1)+'번째 소절: 박 수는 0보다 크고 한 소절의 박 수 이하여야 합니다.'); duration=null;
                    }
                    if (duration === null) unspecified++; else specified+=duration;
                    tokens.push({chord:chord,lyric:pieces[i+1]||'',duration:duration});
                }
                var invalid = specified > beats + 0.00001 || (unspecified > 0 && specified >= beats);
                if (invalid) errors.push((lineIndex+1)+'번째 줄 '+(measureIndex+1)+'번째 소절: 코드의 박 수 합계가 '+beats+'박을 초과합니다. 소절을 |로 나눠 주세요.');
                tokens.forEach(function (token) { if (invalid) token.duration=beats/tokens.length; else if (token.duration===null) token.duration=(beats-specified)/unspecified; });
                var total=tokens.reduce(function (sum,token) { return sum+token.duration; },0);
                return {prefix:pieces[0],tokens:tokens,remaining:Math.max(0,beats-total),beats:beats};
            });
            blocks.push({type:'line',measures:measures});
        });
        return {blocks:blocks,errors:errors,beats:beats,meter:meter};
    }
    return {parse:parse,transpose:transpose,meters:meters};
}));
