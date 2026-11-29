console.log((function run() {
const cutoff=396737;
const sieve=new Uint8Array(cutoff+400).fill(1,2);
for(let p=2;p*p<sieve.length;p++)if(sieve[p])for(let n=p*p;n<sieve.length;n+=p)sieve[n]=0;
const primes=[];
for(let n=2;n<sieve.length;n++)if(sieve[n])primes.push(n);
const limits=[100,1000,10000,100000,cutoff];
const gaps=limits.map(limit=>{
  let gap=0;
  for(let i=0;primes[i]<limit;i++)gap=Math.max(gap,primes[i+1]-primes[i]);
  return gap;
});
if(gaps.join()!=="8,20,36,72,112")throw Error("Wrong gap tiers");
const gcd=(a,b)=>b?gcd(b,a%b):a;
const allowed=Array.from({length:420},(_,r)=>gcd(r,420)===1);
const offsets=allowed.map((ok,r)=>Array.from({length:60},(_,i)=>2*i+2).filter(d=>ok&&allowed[(r+d)%420]));
const bits=new DataView(new ArrayBuffer(8));
function neighbor(x,upward){
  if(x===0)return upward?Number.MIN_VALUE:-Number.MIN_VALUE;
  bits.setFloat64(0,x);
  let high=bits.getUint32(0),low=bits.getUint32(4);
  if((x>0)===upward) {
    if(low===0xffffffff){high++;low=0;}else low++;
  } else if(low===0){high--;low=0xffffffff;}else low--;
  bits.setUint32(0,high);bits.setUint32(4,low);
  return bits.getFloat64(0);
}
const up=x=>neighbor(x,true),down=x=>neighbor(x,false),guard=2**-32;
function power(a,b,e){
  let x=a/b,y=1;
  while(e){if(e&1)y*=x;e>>=1;if(e)x*=x;}
  return y;
}
const lower=x=>down(x*(1-guard)),upper=x=>up(x*(1+guard));
function tail(j,e){return up(up(j/(2*(e-1)))*upper(power(j,j+121,e-1)));}
let checked=0,rivals=0,branches=0,least=Infinity,closest=null;
const failed=[];
for(let k=0;primes[k]<cutoff;k++){
  const p=primes[k],q=primes[k+1];
  if(p<13)continue;
  if(q*q<=q+120)throw Error("Oracle head includes composites");
  const e=Math.ceil(p/4),actualTail=tail(q,e);
  let zLo=down(1-actualTail),zHi=up(1+actualTail);
  for(let u=k+2;primes[u]<=q+120;u++){
    const w=power(q,primes[u],e);
    if((primes[u]-q)%4){zLo=down(zLo-upper(w));zHi=up(zHi-lower(w));}
    else {zLo=down(zLo+lower(w));zHi=up(zHi+upper(w));}
  }
  if(!(zLo>0)){failed.push({p,q,reason:"sign"});continue;}
  let okay=true;
  const B=p+gaps[limits.findIndex(limit=>p<limit)];
  for(let j=p+1;j<=B;j++){
    if(j===q||j%4!==q%4||!allowed[j%420])continue;
    rivals++;
    const y=power(q,j,e),loY=lower(y),hiY=upper(y),tj=tail(j,e);
    const allTail=up(up(j/(2*(e-1)))*upper(power(j,j+1,e-1)));
    if(up(hiY*up(1+allTail))<zLo)continue;
    const ds=offsets[j%420], lows=[], highs=[];
    const remainingLow=Array(ds.length+1).fill(0),remainingHigh=remainingLow.slice();
    remainingLow[ds.length]=-tj;
    remainingHigh[ds.length]=tj;
    for(let i=ds.length-1;i>=0;i--){
      const d=ds[i],x=power(j,j+d,e),l=lower(x),h=upper(x);
      lows[i]=d%4?-h:l;
      highs[i]=d%4?-l:h;
      remainingLow[i]=down(remainingLow[i+1]+Math.min(0,lows[i]));
      remainingHigh[i]=up(remainingHigh[i+1]+Math.max(0,highs[i]));
    }
    function exclude(i,l,h){
      branches++;
      const a=down(l+remainingLow[i]),b=up(h+remainingHigh[i]);
      const floor=down(a*(a>=0?loY:hiY)),ceiling=up(b*(b>=0?hiY:loY));
      const gap=Math.max(down(floor-zHi),down(zLo-ceiling));
      if(gap>0){
        if(gap<least){least=gap;closest={p,q,j,depth:i};}
        return true;
      }
      if(i===ds.length)return false;
      return exclude(i+1,l,h)&&exclude(i+1,down(l+lows[i]),up(h+highs[i]));
    }
    if(!exclude(0,1,1)){failed.push({p,q,j,reason:"overlap"});okay=false;break;}
  }
  if(okay)checked++;
}
return {gaps,checked,rivals,branches,least,closest,failed};
})());
