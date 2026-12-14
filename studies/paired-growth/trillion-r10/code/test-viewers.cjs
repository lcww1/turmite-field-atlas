const fs=require('node:fs'),vm=require('node:vm');
const ctx=new Proxy({},{get(){return ()=>{}}});
function run(path,checks){
 const elements={},document={getElementById:id=>elements[id]??={setAttribute(){},getContext:()=>ctx,appendChild(){}},createElement:()=>({appendChild(){}})};
 const js=fs.readFileSync(path,'utf8').split('<script>')[1].split('</script>')[0];
 let cb;
 vm.runInNewContext(js+'\n'+checks,{window:{},location:{hash:""},document,console,setInterval:f=>{cb=f;return 1},clearInterval:()=>{cb=null},tick:()=>{if(cb)cb();return !!cb},ok:x=>{if(!x)throw Error('control or data mismatch')}},{timeout:30000});
}
run('crossings.html',`
for(const m of cases){
 get('case').onchange({target:{value:m.side}});ok(i===k-2&&q.side===m.side);
 ok(get('clock').textContent===fmt(q.t-2)&&q.writes[1].last_departure===q.t-2);
 get('approach').onclick();ok(i===0);
 get('next').onclick();ok(i===1);
 get('prev').onclick();ok(i===0);
 get('entry').onclick();ok(i===k);
 get('corner').onclick();ok(i===k+4*q.across);
 get('write').onclick();ok(i===k-2);
 get('play').onclick();let ticks=0;while(tick()){if(++ticks>end)throw Error('loop')}
 ok(i===end&&get('clock').textContent===fmt(q.t+q.gap));
 get('progress').oninput({target:{value:'3'}});ok(i===3);
 get('finish').onclick();ok(i===end);
}
console.log(cases.length+' crossings passed control and playback checks');
`);
run('replay.html',`
$('start').onclick();ok(i===0&&F[i].occupied===1);
$('next').onclick();ok(i===1);
$('prev').onclick();ok(i===0);
for (let j=0;j<=last;j++){
 $('range').oninput({target:{value:j}});
 ok(i===j&&$('clock').textContent===fmt(F[i].t));
 ok(data.field.filter(c=>c[3]>=0&&c[3]<=j).length===F[i].occupied);
 ok(data.field.filter(c=>c[2]||(c[3]>=0&&c[3]<=j)).length===F[i].visited);
}
$('end').onclick();ok(i===last&&F[i].t===T.horizon);
console.log(F.length+' checkpoints passed control and occupancy checks');
`);
