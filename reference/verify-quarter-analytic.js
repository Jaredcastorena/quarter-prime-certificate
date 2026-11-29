console.log((function run() {
const P0=396737n,Q=10n**20n,T=10n**32n;
const gcd=(a,b)=>b?gcd(b,a%b):a;
const ceil=(a,b)=>(a+b-1n)/b;
function expBox(x,y) {
  if(x>=32n*y)throw Error("Exponent limit");
  let lo=T,hi=T,termLo=T,termHi=T;
  for(let k=1n;k<=128n;k++){
    termLo=termLo*x/(y*k);
    termHi=ceil(termHi*x,y*k);
    lo+=termLo;hi+=termHi;
  }
  hi+=2n*ceil(termHi*x,129n*y);
  return [lo,hi];
}
const [,expLogFloor]=expBox(64n,5n);
if(expLogFloor>=T*396738n)throw Error("Dusart log bound");
if(4097n*P0+2n*4096n>=3n*2048n*(P0-4n))throw Error("Tail prefactor exceeds three");
const lower=[],upper=[];
for(let k=0n;k<=60n;k++){
  const [,a]=expBox(k*(2n*P0+6n),4n*P0); // s ≤ p/4+3/4 for odd p.
  const [b]=expBox(2048n*P0*k,4097n*P0+(2n+k)*4096n);
  lower.push(Q*T/a);
  upper.push(ceil(Q*T,b));
}
const [tailBound]=expBox(121n*(P0-4n)*2048n,2n*(4097n*P0+123n*4096n));
if(3n*T*10n**12n>=tailBound)throw Error("Tail budget");
const pad=Q/10n**12n;
const classes=Array.from({length:60},(_,r)=>r).filter(r=>gcd(r,60)===1);
const bands=new Map();
for(const r of classes){
  let tailLow=-pad,tailHigh=pad;
  let blocks=[[Q,Q]];
  for(let k=1;k<=60;k++){
    if(gcd(r+2*k,60)!==1)continue;
    const [lo,hi]=k%2?[-upper[k],-lower[k]]:[lower[k],upper[k]];
    if(k<=16)blocks=blocks.concat(blocks.map(([a,b])=>[a+lo,b+hi]));
    else if(k%2)tailLow+=lo;
    else tailHigh+=hi;
  }
  blocks=blocks.map(([a,b])=>[a+tailLow,b+tailHigh]).sort((a,b)=>a[0]<b[0]?-1:a[0]>b[0]?1:0);
  const merged=[];
  for(const block of blocks){
    const previous=merged.at(-1);
    if(previous&&block[0]<=previous[1]) {
      if(block[1]>previous[1])previous[1]=block[1];
    } else merged.push(block);
  }
  bands.set(r,merged);
}
let closest=null,worst=null,globalLow=Q,globalHigh=0n,comparisons=0;
for(const r of classes){
  const earlier=bands.get(r);
  if(earlier[0][0]<globalLow)globalLow=earlier[0][0];
  if(earlier.at(-1)[1]>globalHigh)globalHigh=earlier.at(-1)[1];
  for(let gap=4;gap<=60;gap+=4){
    const later=bands.get((r+gap)%60);
    if(!later)continue;
    const scaled=later.map(([lo,hi])=>[lo*lower[gap/2]/Q,ceil(hi*upper[gap/2],Q)]);
    for(let i=0,j=0;i<earlier.length&&j<scaled.length;){
      comparisons++;
      const a=earlier[i],b=scaled[j];
      const sep=a[0]>b[1]?a[0]-b[1]:b[0]-a[1];
      if(sep<=Q/1000000n)throw Error("Bands too close");
      if(closest===null||sep<closest){closest=sep;worst={r,gap};}
      if(a[1]<b[1])i++;else j++;
    }
  }
}
if(globalLow<=0n || globalLow-ceil(globalHigh*upper[30],Q)<=Q/1000000n)throw Error("Far bands too close");
return {compared:comparisons,closestUnits:String(closest),leastBandEndpointUnits:String(globalLow),maxBandCount:Math.max(...[...bands.values()].map(x=>x.length)),worst};

})());
