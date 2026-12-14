(()=>{
const data=DEPTHDATA, names=Object.keys(data), $=s=>document.getElementById(s), sel=$("choose");
for(const w of names){let op=new Option(w,w);sel.add(op)}
const vals=Object.values(data).flatMap(o=>o.rows.map(r=>+r.beta)),low=Math.floor((Math.min(...vals)-.0008)*1000/5)*.005,high=Math.ceil((Math.max(...vals)+.0008)*1000/5)*.005;
function redraw(){
 const name=sel.value,item=data[name],n=item.rows.length;
 $("coast").src=item.image;$("coast").alt=name+" exterior boundary after each doubling";
 const x=j=>78+299*j/(n-1),y=v=>222-181*(v-low)/(high-low);
 let chart='<text x="10" y="20" font-weight="650" font-family="system-ui" font-size="15" fill="#142f3f">Growth exponent by doubling</text>';
 let ticks=Math.round((high-low)/.005);
 for(let k=0;k<=ticks;k++){
  let num=low+.005*k;
  chart+='<text x="53" y="'+(y(num)+5)+'" font-family="system-ui" font-size="13" text-anchor="end" fill="#506573">'+num.toFixed(3)+'</text>';
  chart+='<path d="M61 '+y(num)+'h345" stroke="#d8e2e4"/>';
 }
 chart+='<path d="M61 '+y(2/3)+'h345" stroke="#a04021" stroke-width="1.8" stroke-dasharray="4 4"/>';
 for(let key of [...names.filter(w=>w!==name),name]){
  const rows=data[key].rows, focus=key===name;
  let points=rows.map((r,i)=>x(i)+','+y(r.beta));
  chart+='<polyline points="'+points.join(" ")+'" fill="none" stroke="'+(focus?"#153f60":"#a2b6c0")+'" stroke-width="'+(focus?2.9:1.05)+'" opacity="'+(focus?1:.64)+'"/>';
  for(let [i,r] of rows.entries()){
   chart+='<circle cx="'+x(i)+'" cy="'+y(r.beta)+'" r="'+(focus?5:2.15)+'" fill="'+(focus?"#153f60":"#91a6af")+'" stroke="'+(focus?"white":"none")+'"/>';
   if(focus)chart+='<text x="'+x(i)+'" y="252" font-size="14" font-family="system-ui" text-anchor="middle" fill="#183e55">'+r.horizon/2+'–'+r.horizon+'T</text>';
  }
 }
 $("slopes").innerHTML=chart;
 const fmt=v=>Number(v).toLocaleString('en-GB');
 let table='<table><thead><tr><th>Time</th><th>Sites</th><th>β</th><th>Fill</th></tr></thead><tbody>';
 for(const r of item.rows)table+='<tr><td>'+r.horizon+'T</td><td>'+fmt(r.area)+'</td><td>'+(+r.beta).toFixed(5)+'</td><td>'+(100*r.fill).toFixed(1)+'%</td></tr>';
 $("detail").innerHTML=table+'</tbody></table>';
}
sel.onchange=redraw;
redraw();
})();
