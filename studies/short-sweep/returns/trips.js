"use strict";
(async () => {
    const element = id => document.getElementById(id);
    const fmt = n => n.toLocaleString("en-GB");
    const canvas = element("trip"), ctx = canvas.getContext("2d");
    const rule = element("rule"), timer = element("time");
    const kind=element("trip-kind");
    const rows = async (name, folder="excursions/") => {
        const response = await fetch("../../../data/short-sweep/" + folder + name + ".csv");
        if (!response.ok) throw Error(response.status);
        const [fields, ...data] = (await response.text()).trim().split(/\r?\n/);
        const keys = fields.split(",");
        return data.map(line => {
            const parts = line.split(",");
            return Object.fromEntries(keys.map((k,i) => [k, isNaN(parts[i]) ? parts[i] : Number(parts[i])]));
        });
    };
    const [trips,bounds,early] = await Promise.all([
        rows("trips/trips"),rows("bounds"),rows("first","induction/six/")
    ]);
    for (const b of bounds) rule.add(new Option(b.rule,b.rule));
    let path, record, cumulative;
    const jumps = {depart:"departure",peak:"peak",finish:"return"};
    function show() {
        const r=record, t=Number(timer.value);
        const size=canvas.width=canvas.height=Math.max(600, Math.round(canvas.clientWidth*devicePixelRatio));
        const unit=.88*size/(2*r.radius);
        const X=x=>size/2+(x-r.x)*unit, Y=y=>size/2-(y-r.y)*unit;
        ctx.lineCap="round";
        ctx.lineJoin="round";
        ctx.strokeStyle="#bac9bc";
        ctx.lineWidth=size/700;
        ctx.setLineDash([size*.008,size*.008]);
        ctx.strokeRect(.06*size,.06*size,.88*size,.88*size);
        ctx.setLineDash([]);
        function line(a,b,colour) {
            ctx.strokeStyle=colour;
            ctx.lineWidth=unit*.29;
            ctx.beginPath();
            ctx.moveTo(X(path[a][0]),Y(path[a][1]));
            for(let j=a+1;j<=b;j++) ctx.lineTo(X(path[j][0]),Y(path[j][1]));
            ctx.stroke();
        }
        line(t,r.return,"#d0d9cd");
        line(r.departure,t,"#096857");
        const [x,y]=path[t], mark=.013*size;
        ctx.save();
        ctx.translate(X(r.peak_x),Y(r.peak_y));
        ctx.rotate(Math.PI/4);
        ctx.fillStyle="#142b32";
        ctx.fillRect(-mark,-mark,2*mark,2*mark);
        ctx.restore();
        ctx.fillStyle="#ac3d19";
        ctx.beginPath();ctx.arc(size/2,size/2,1.45*mark,0,2*Math.PI);ctx.fill();
        ctx.beginPath();ctx.arc(X(x),Y(y),1.95*mark,0,2*Math.PI);
        ctx.strokeStyle="#fffdf6";ctx.lineWidth=mark*.85;ctx.stroke();
        ctx.strokeStyle="#142b32";ctx.lineWidth=mark*.34;ctx.stroke();
        element("clock").textContent=fmt(t);
        element("position").textContent="Head at ("+x+", "+y+") · "+fmt(t-r.departure)+" moves since departure";
        if (!element("window").hidden) {
            const first=t-280, count=cumulative[t]-cumulative[first];
            element("sample").textContent=fmt(count)+" qualifying reads from move "+fmt(first)+" through "+fmt(t-1)+
                ". Each followed a trip of radius at least five.";
        }
        for (const [id,key] of Object.entries(jumps)) element(id).setAttribute("aria-pressed",String(r[key]===t));
    }
    function loadWord() {
        const w=rule.value;
        const b=bounds.find(row=>row.rule===w);
        const first=w==="LRL" && kind.value==="first";
        element("options").hidden=w!=="LRL";
        const r=record=first ? early.find(row=>row.rule===w) : trips.find(row=>row.rule===w && row.lo===0);
        path=[];
        let x=0,y=0,d=0,previous;
        const board=new Map(), last=new Map();
        element("window").hidden=w!=="LRL" || first;
        cumulative=[0];
        for(let i=0;i<=r.return;i++) {
            const key=x+","+y, c=board.get(key)||0;
            path.push([x,y]);
            if (w==="LRL") {
                let qualifies=0;
                if (c!==0) {
                    for(let j=i-1;j>last.get(key);j--) {
                        if (Math.max(Math.abs(path[j][0]-x),Math.abs(path[j][1]-y))>=5) {
                            qualifies=1;
                            break;
                        }
                    }
                }
                last.set(key,i);
                cumulative.push(cumulative[i]+qualifies);
                if (i>=279 && cumulative[i+1]===cumulative[i-279]) throw Error("Quiet-window mismatch");
            }
            if(i===r.return && (x!==r.x || y!==r.y || c!==r.colour || previous!==r.departure))
                throw Error("Return mismatch");
            if(x===r.x && y===r.y) previous=i;
            if(i===r.peak && (x!==r.peak_x || y!==r.peak_y)) throw Error("Peak mismatch");
            board.set(key,(c+1)%w.length);
            d=(d+(w[c]==="L"?3:1))%4;
            x+=[0,1,0,-1][d];y+=[1,0,-1,0][d];
        }
        timer.min=r.departure;
        timer.max=r.return;
        timer.value=r.return;
        element("headline").textContent=fmt(r.age)+" moves away";
        element("description").textContent=w+" leaves ("+r.x+", "+r.y+") at move "+fmt(r.departure)+
            ", reaches a radius of "+r.radius+" cells, then returns at move "+fmt(r.return)+" to read colour "+r.colour+".";
        element("bound").textContent="For "+w+", infinitely many nonzero reads are at least "+b.age+
            " moves old. Crossing each new band of "+b.age_slice+" columns forces one such read before the ant reaches the next band. "+
            "A separate guarantee forces a nonzero read after a trip of radius at least "+b.radius+
            " in each fresh band of "+b.radius_slice+" columns.";
        element("register").href="https://lcww1.github.io/turmite-highway-atlas/open-problems.html?bound="+w+"#short-bounds";
        element("inspector").hidden=false;
        show();
    }
    function select() {
        const w=location.hash.slice(1);
        kind.value=w==="LRL-first"?"first":"record";
        rule.value=bounds.some(row=>row.rule===w)?w:"LRL";
        loadWord();
    }
    for (const [id,key] of Object.entries(jumps))
        element(id).onclick=()=>{timer.value=record[key];show();};
    timer.addEventListener("input",show);
    rule.onchange=()=>{kind.value="record";history.replaceState(null,"","#"+rule.value);loadWord();};
    kind.onchange=()=>{
        history.replaceState(null,"",kind.value==="first"?"#LRL-first":"#LRL");
        loadWord();
    };
    window.addEventListener("hashchange",()=>{if(location.hash==="#LRL-first" || bounds.some(row=>row.rule===location.hash.slice(1))) {
            select();
            element("inspector").scrollIntoView();
        }});
    select();
})().catch(error => {
    element("inspector").hidden=false;
    element("inspector").textContent="The trace could not be loaded. Open the CSV in the Data link to inspect the recorded visits.";
    console.error(error);
});
