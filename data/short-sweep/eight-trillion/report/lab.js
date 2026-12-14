(()=>{
const $=s=>document.getElementById(s), seeds=FAMILYSEEDS, turns=FAMILYTURNS;
let pts, seed, k, t, box, p;
const word="LLRLRRLR", pos=$("clock"), slider=$("bands"), grid=$("walk");
const key=(x,y)=>1000*x+y;
function redraw(){
 k=+slider.value; seed=seeds[k]; p=272+64*k; t=p;
 $("count").textContent=k; pos.max=p;pos.value=p;
 let x=0,y=0,d=0,cells=new Map(seed.map(([i,j,c])=>[key(i,j),c]));
 pts=[];
 for(let i=0;i<=p;i++){
   const c=cells.get(key(x,y))||0;
   pts.push({x,y,d,c});
   if(i===p)break;
   if(word[c]!==turns[k][i])throw Error("Construction changed a read");
   d=(d+(word[c]==='L'?3:1))%4;
   cells.set(key(x,y),(c+1)%8);
   x+=[0,1,0,-1][d];y+=[1,0,-1,0][d];
 }
 if(x!==-2||y!==2||d!==0||pts[p].c!==pts[0].c)throw Error("Endpoint mismatch");
 const X=pts.map(v=>v.x).concat(seed.map(a=>a[0])),Y=pts.map(v=>v.y).concat(seed.map(a=>a[1]));
 box=[Math.min(...X),Math.min(...Y),Math.max(...X),Math.max(...Y)];
 $("identity").textContent=seed.length+" initially marked cells. Least period "+p+".";
 paint();
}
function paint(){
 t=+pos.value;
 $("position").textContent=t+" / "+p;
 $("start").disabled=$("back").disabled=t===0;
 $("finish").disabled=$("next").disabled=t===p;
 let {x,y,d,c}=pts[t];
 $("readout").textContent="Head ("+x+", "+y+") facing "+["north","east","south","west"][d]+". Colour "+c+" turns "+(word[c]==="L"?"left.":"right.");
 const [l,b,r,u]=box, step=Math.min(380/(r-l+2),406/(u-b+2)),
 X=i=>210+step*(i-(l+r)/2),Y=j=>225-step*(j-(b+u)/2);
 const colours=$("layer").value==="colours";
 let out='<title>Physical step '+t+' of '+p+'. '+$("readout").textContent+'</title>';
 out+='<text x="12" y="22" font-family="system-ui" font-size="13" fill="#375663">↑ N</text><text x="409" y="441" text-anchor="end" font-size="13" font-family="system-ui" fill="#375663">E →</text>';
 let board=new Map(seed.map(([i,j,z])=>[key(i,j),z]));
 for(let i=0;i<t;i++){const a=pts[i];board.set(key(a.x,a.y),(a.c+1)%8)}
 for(let j=b;j<=u;j++)for(let i=l;i<=r;i++){
   let mark=board.get(key(i,j))||0,h=i+j;
   if(colours&&mark){
    out+='<rect x="'+X(i-.45)+'" y="'+Y(j+.45)+'" width="'+.90*step+'" height="'+.90*step+'" rx="2" fill="#185966" fill-opacity="'+(.13+mark*.11)+'"/>';
    out+='<text text-anchor="middle" x="'+X(i)+'" y="'+(Y(j)+step*.17)+'" font-size="'+step*.57+'" font-family="system-ui" fill="'+(mark>=4?"white":"#173440")+'">'+mark+'</text>'
   } else {
    if(!colours&&h>5&&h<=5+4*k)out+='<rect x="'+X(i-.5)+'" y="'+Y(j+.5)+'" width="'+(step+.1)+'" height="'+(step+.1)+'" fill="'+(Math.floor((h-6)/4)%2?'#e0ede7':'#cce3dc')+'"/>';
    out+='<circle cx="'+X(i)+'" cy="'+Y(j)+'" r="1" fill="#adbfbe"/>'
   }
 }
 if(!colours){
  for(let i=0;i<=k;i++){
   let h=5.5+i*4,a=Math.max(l-.6,h-u-.6),z=Math.min(r+.6,h-b+.6);
   out+='<line x1="'+X(a)+'" y1="'+Y(h-a)+'" x2="'+X(z)+'" y2="'+Y(h-z)+'" stroke="#5f8983" stroke-dasharray="4 3" />'
  }
  const line=(a,z,colour,width)=>'<polyline points="'+pts.slice(a,z+1).map(v=>X(v.x)+','+Y(v.y)).join(" ")+'" fill="none" stroke="'+colour+'" stroke-width="'+width+'" stroke-linejoin="round" stroke-linecap="round"/>';
  out+=line(0,p,'#c2d1d4',step*.14)+line(0,t,'#183e55',step*.15);
  if(t>0)out+=line(Math.max(t-12,0),t,'#b44920',step*.18);
  out+='<circle cx="'+X(0)+'" cy="'+Y(0)+'" r="'+.19*step+'" stroke="#fff" stroke-width="1.3" fill="#008074"/>';
 }
 out+='<path d="M 0 -6 L 5 5 L 0 3 L -5 5 Z" transform="translate('+X(x)+' '+Y(y)+') rotate('+(90*d)+') scale('+Math.max(.98,.084*step)+')" stroke="white" stroke-width=".9" fill="#ba4013"/>';
 grid.innerHTML=out;
 $("legend").textContent=colours?"Numbers give the colour before the next move. An unlabelled site is zero. Each departure increments the colour modulo eight.":"The green dot marks the start, and the arrow gives the current heading. Orange traces the last twelve moves. Dashed lines mark the joins. The shaded cells form the inserted strips.";
}
slider.oninput=redraw;pos.oninput=paint;$("layer").onchange=paint;
for(const [id,f] of [["start",()=>0],["back",()=>t-1],["next",()=>t+1],["finish",()=>p]]){
 $(id).onclick=()=>{pos.value=f();paint()}
}
redraw();
})();
