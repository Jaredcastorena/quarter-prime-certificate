import Base

# Exact little-endian base-65536 unsigned integers. Numeric literals in the
# certificate are all U32; all large values are constructed by these routines.
def cons(h: U32,t: List<&2,U32>) -> List<&2,U32>:
  Con{h,t}

type Big is Data:
  Digits{xs: List<&2,U32>}

def zero() -> Big:
  Digits{Nil{}}

def raw(+x: U32) -> Big:
  Digits{cons(U32.mod(x,65536), cons(U32.div(x,65536), Nil{}))}

def trim_zero(z: Bool,x: U32) -> List<&2,U32>:
  match z:
    case True{}:
      Nil{}
    case False{}:
      cons(x,Nil{})

def trim_digit(+x: U32, xs: List<&2,U32>) -> List<&2,U32>:
  match xs:
    case Nil{}:
      trim_zero(U32.is_eq(x,0),x)
    case Con{h,t}:
      cons(x, cons(h,t))

def trim(xs: List<&2,U32>) -> List<&2,U32>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{h,t}:
      trim_digit(h, trim(t))

def norm(z: Big) -> Big:
  match z:
    case Digits{xs}:
      Digits{trim(xs)}

def small(x: U32) -> Big:
  norm(raw(x))

def digits(x: Big) -> List<&2,U32>:
  match x:
    case Digits{xs}:
      xs

def add1(bs: List<&2,U32>, a: U32, c: U32) -> List<&2,U32>:
  match bs:
    case Nil{}:
      +v = (a + c : U32)
      trim_digit(U32.mod(v,65536),trim_digit(U32.div(v,65536),Nil{}))
    case Con{b,t}:
      +v = (a + b + c : U32)
      cons(U32.mod(v,65536),add1(t,0,U32.div(v,65536)))

def addd(as: List<&2,U32>, bs: List<&2,U32>, c: U32) -> List<&2,U32>:
  match as bs:
    case Nil{} Nil{}:
      trim_digit(c, Nil{})
    case Nil{} Con{h,t}:
      add1(cons(h,t),0,c)
    case Con{h,t} Nil{}:
      add1(cons(h,t),0,c)
    case Con{a,at} Con{b,bt}:
      +v = (a + b + c : U32)
      cons(U32.mod(v,65536),addd(at,bt,U32.div(v,65536)))

def add(a: Big,b: Big) -> Big:
  Digits{addd(digits(a),digits(b),0)}

def cmp_step(c: Cmp, a: U32, b: U32) -> Cmp:
  match c:
    case LT{}:
      LT{}
    case EQ{}:
      U32.cmp(a,b)
    case GT{}:
      GT{}

def cmpd(as: List<&2,U32>, bs: List<&2,U32>) -> Cmp:
  match as bs:
    case Nil{} Nil{}:
      EQ{}
    case Nil{} Con{b,bt}:
      LT{}
    case Con{a,at} Nil{}:
      GT{}
    case Con{a,at} Con{b,bt}:
      cmp_step(cmpd(at,bt),a,b)

def cmp(a: Big,b: Big) -> Cmp:
  cmpd(digits(a),digits(b))

def gt(a: Big,b: Big) -> Bool:
  Cmp.is_gt(cmp(a,b))

def lt(a: Big,b: Big) -> Bool:
  Cmp.is_lt(cmp(a,b))

def subd(as: List<&2,U32>,bs: List<&2,U32>,c: U32) -> List<&2,U32>:
  match as bs:
    case Nil{} Nil{}:
      Nil{}
    case Nil{} Con{b,bt}:
      Nil{}
    case Con{a,at} Nil{}:
      +v = (65536 + a - c : U32)
      trim_digit(U32.mod(v,65536),subd(at,Nil{},(1 - U32.div(v,65536) : U32)))
    case Con{a,at} Con{b,bt}:
      +v = (65536 + a - b - c : U32)
      trim_digit(U32.mod(v,65536),subd(at,bt,(1 - U32.div(v,65536) : U32)))

# Only called with a >= b; comments at each algorithm state the invariant.
def sub(a: Big,b: Big) -> Big:
  Digits{subd(digits(a),digits(b),0)}

def m1d(as: List<&2,U32>, +b: U32, c: U32) -> List<&2,U32>:
  match as:
    case Nil{}:
      trim_digit(c,Nil{})
    case Con{a,at}:
      # (65535^2)+65534 < 2^32; the carry stays <= 65534.
      +v = (a * b + c : U32)
      trim_digit(U32.mod(v,65536),m1d(at,b,U32.div(v,65536)))

def muld(as: List<&2,U32>,+bs: List<&2,U32>) -> List<&2,U32>:
  match as:
    case Nil{}:
      Nil{}
    case Con{a,at}:
      addd(m1d(bs,a,0),trim_digit(0,muld(at,bs)),0)

def mul(a: Big,b: Big) -> Big:
  Digits{muld(digits(a),digits(b))}

def pow10(e: Nat) -> Big:
  match e:
    case 0n:
      small(1)
    case 1n+p:
      Digits{m1d(digits(pow10(p)),10,0)}

type Quot is Data:
  QR{q: Big, r: Big}

def step_quot(+q: Big,+r: Big,+b: Big,c: Cmp) -> Quot:
  match c:
    case LT{}:
      QR{q,r}
    case EQ{}:
      QR{add(q,small(1)),sub(r,b)}
    case GT{}:
      QR{add(q,small(1)),sub(r,b)}

def step_bit(v: Quot,+b: Big,bit: U32) -> Quot:
  match v:
    case QR{q,r}:
      +t = {Digits{add1(m1d(digits(r),2,0),bit,0)} : Big}
      step_quot(Digits{m1d(digits(q),2,0)},t,b,cmp(t,b))

def div_bits(n: Nat, +x: U32, +mask: U32, +b: Big, v: Quot) -> Quot:
  match n:
    case 0n:
      v
    case 1n+p:
      div_bits(p,x,U32.div(mask,2),b,step_bit(v,b,U32.mod(U32.div(x,mask),2)))

def reverse_d(xs: List<&2,U32>, acc: List<&2,U32>) -> List<&2,U32>:
  match xs:
    case Nil{}:
      acc
    case Con{h,t}:
      reverse_d(t,cons(h,acc))

def divd(as: List<&2,U32>, +b: Big, v: Quot) -> Quot:
  match as:
    case Nil{}:
      v
    case Con{x,t}:
      divd(t,b,div_bits(16n,x,32768,b,v))

def divmod(a: Big,b: Big) -> Quot:
  divd(reverse_d(digits(a), Nil{}),b,QR{zero(),zero()})

def quot(v: Quot) -> Big:
  match v:
    case QR{q,r}:
      q

def fl(a: Big,b: Big) -> Big:
  quot(divmod(a,b))

def ceil_step(c: Cmp, q: Big) -> Big:
  match c:
    case EQ{}:
      q
    case LT{}:
      add(q,small(1))
    case GT{}:
      add(q,small(1))

def round_up(v: Quot) -> Big:
  match v:
    case QR{q,r}:
      ceil_step(cmp(r,zero()),q)

def ceil(a: Big,b: Big) -> Big:
  round_up(divmod(a,b))

def show_d(ds: List<&2,U32>) -> String:
  match ds:
    case Nil{}:
      ""
    case Con{h,t}:
      String.append(U32.show(h),String.append(" ",show_d(t)))


def qscale() -> Big:
  pow10(20n)

def tscale() -> Big:
  pow10(32n)

type Box is Data:
  Box{lo: Big, hi: Big}

def blo(b: Box) -> Big:
  match b:
    case Box{l,h}:
      l

def bhi(b: Box) -> Big:
  match b:
    case Box{l,h}:
      h

def bound_max(+a: Big,+b: Big,c: Cmp) -> Big:
  match c:
    case LT{}:
      b
    case EQ{}:
      a
    case GT{}:
      a

def vmax(+a: Big,+b: Big) -> Big:
  bound_max(a,b,cmp(a,b))

def vmin(+a: Big,+b: Big) -> Big:
  bound_max(b,a,cmp(a,b))

def exp_rec(n: Nat,+k: U32,+a: Big,+b: Big,lo: Big,hi: Big,smlo: Big,smhi: Big) -> Box:
  match n:
    case 0n:
      Box{smlo, add(smhi,mul(small(2),ceil(mul(hi,a),mul(b,small(129)))))}
    case 1n+p:
      +den = mul(b,small(k))
      +l = fl(mul(lo,a),den)
      +h = ceil(mul(hi,a),den)
      exp_rec(p,(k + 1 : U32),a,b,l,h,add(smlo,l),add(smhi,h))

def exp_box(a: Big,b: Big) -> Box:
  +t = tscale()
  exp_rec(128n,1,a,b,t,t,t,t)

type Terms is Data:
  EndTerms{}
  Term{k: U32, box: Box, more: Terms}

# All rational exp arguments are in [0,32); for k<=60 this is immediate
# from k*(2 * P0 + 6)/(4 * P0)<31 and from denominator >=4096 * P0.
def term_box(+k: U32) -> Box:
  +p = small(396737)
  +numerator = mul(qscale(),tscale())
  +a = mul(small(k),add(mul(small(2),p),small(6)))
  +b = mul(small(4),p)
  l = fl(numerator,bhi(exp_box(a,b)))
  +c = mul(mul(small(2048),p),small(k))
  d = add(mul(small(4097),p),mul(small((2 + k : U32)),small(4096)))
  Box{l,ceil(numerator,blo(exp_box(c,d)))}

def terms(n: Nat,+k: U32) -> Terms:
  match n:
    case 0n:
      EndTerms{}
    case 1n+p:
      Term{k,term_box(k),terms(p,(k + 1 : U32))}

def mod60_ok(+r: U32) -> Bool:
  Bool.and(U32.is_ne(U32.mod(r,2),0),Bool.and(U32.is_ne(U32.mod(r,3),0),U32.is_ne(U32.mod(r,5),0)))

type Bands is Data:
  Last{}
  Band{iv: Box, next: Bands}

def bands_len(xs: Bands, n: U32) -> U32:
  match xs:
    case Last{}:
      n
    case Band{a,t}:
      bands_len(t,(n + 1 : U32))

def bands_fuel(xs: Bands) -> Nat:
  match xs:
    case Last{}:
      0n
    case Band{a,t}:
      (1n + bands_fuel(t) : Nat)

def shift_box(b: Box, w: Box, neg: Bool) -> Box:
  match b w neg:
    case Box{l,h} Box{a,c} False{}:
      Box{add(l,a),add(h,c)}
    case Box{l,h} Box{a,c} True{}:
      # Bands are biased by 128 Q during construction; at most 60 terms, each <= Q.
      Box{sub(l,c),sub(h,a)}

def shift_bands(xs: Bands,+w: Box,+neg: Bool) -> Bands:
  match xs:
    case Last{}:
      Last{}
    case Band{a,t}:
      Band{shift_box(a,w,neg),shift_bands(t,w,neg)}

# List doubling below merges two sorted lists. A checked fuel equal to their
# total lengths suffices because each step removes exactly one head.
def choose_Bands(b: Bool, yes: Unit -> Bands, no: Unit -> Bands) -> Bands:
  match b:
    case True{}:
      yes(Unit{})
    case False{}:
      no(Unit{})


def merge(+n: Nat, xs: Bands, ys: Bands) -> Bands:
  match n xs ys:
    case 0n Last{} Last{}:
      Last{}
    case 0n Last{} Band{b,bt}:
      Band{b,bt}
    case 0n Band{a,at} Last{}:
      Band{a,at}
    case 0n Band{a,at} Band{b,bt}:
      Last{}
    case 1n+p Last{} Last{}:
      Last{}
    case 1n+p Last{} Band{b,bt}:
      Band{b,bt}
    case 1n+p Band{a,at} Last{}:
      Band{a,at}
    case 1n+p Band{+a,+at} Band{+b,+bt}:
      choose_Bands(lt(blo(b),blo(a)),
        _ =>
          Band{b,merge(p,Band{a,at},bt)},
        _ =>
          Band{a,merge(p,at,Band{b,bt})})

def double_bands(+xs: Bands,w: Box,neg: Bool) -> Bands:
  +n = bands_fuel(xs)
  merge(Nat.add(n,n),xs,shift_bands(xs,w,neg))

def coalesce(+xs: Bands, +a: Box) -> Bands:
  match xs:
    case Last{}:
      Band{a,Last{}}
    case Band{+b,t}:
      choose_Bands(gt(blo(b),bhi(a)),
        _ =>
          Band{a,coalesce(t,b)},
        _ =>
          coalesce(t,Box{blo(a),vmax(bhi(a),bhi(b))}))

def union_all(xs: Bands) -> Bands:
  match xs:
    case Last{}:
      Last{}
    case Band{a,t}:
      coalesce(t,a)

# Apply signed tail padding and remove the artificial bias. Analytic band
# positivity is required before using unsigned values for later scaling.
def unbias(+xs: Bands,+bias: Big,+tl: Big,+th: Big) -> Bands:
  match xs:
    case Last{}:
      Last{}
    case Band{+b,t}:
      +lower = add(bias,tl)
      choose_Bands(gt(blo(b),lower),
        _ =>
          Band{Box{sub(blo(b),lower),sub(add(bhi(b),th),bias)},unbias(t,bias,tl,th)},
        _ =>
          Last{})

type Calc is Data:
  Built{ok: Bool, value: Bands}

def choose_Calc(b: Bool, yes: Unit -> Calc, no: Unit -> Calc) -> Calc:
  match b:
    case True{}:
      yes(Unit{})
    case False{}:
      no(Unit{})


def build(+ts: Terms,+r: U32,+xs: Bands,+tl: Big,+th: Big) -> Calc:
  match ts:
    case EndTerms{}:
      +clean = unbias(xs,mul(small(127),qscale()),tl,th)
      Built{U32.is_eq(bands_len(xs,0),bands_len(clean,0)),union_all(clean)}
    case Term{+k,+box,t}:
      choose_Calc(mod60_ok((r + 2 * k : U32)),
        _ =>
          choose_Calc(gt(bhi(box),qscale()),
            _ =>
              Built{False{},Last{}},
            _ =>
              +neg = U32.is_ne(U32.mod(k,2),0)
              choose_Calc(U32.is_le(k,16),
                _ =>
                  build(t,r,double_bands(xs,box,neg),tl,th),
                _ =>
                  choose_Calc(neg,
                    _ =>
                      build(t,r,xs,add(tl,bhi(box)),th),
                    _ =>
                      build(t,r,xs,tl,add(th,bhi(box)))))),
        _ =>
          build(t,r,xs,tl,th))

type Classes is Data:
  DoneClasses{}
  Row{r: U32, bands: Bands, rest: Classes}

type Table is Data:
  FailedTable{}
  Rows{cs: Classes}

def add_row(b: Calc,r: U32,cs: Table) -> Table:
  match b cs:
    case Built{False{},bands} FailedTable{}:
      FailedTable{}
    case Built{True{},bands} FailedTable{}:
      FailedTable{}
    case Built{False{},bands} Rows{rest}:
      FailedTable{}
    case Built{True{},bands} Rows{rest}:
      Rows{Row{r,bands,rest}}

def choose_Table(b: Bool, yes: Unit -> Table, no: Unit -> Table) -> Table:
  match b:
    case True{}:
      yes(Unit{})
    case False{}:
      no(Unit{})


def build_rows(+n: Nat,+r: U32,+ts: Terms) -> Table:
  match n:
    case 0n:
      Rows{DoneClasses{}}
    case 1n+p:
      choose_Table(mod60_ok(r),
        _ =>
          +q = qscale()
          +pad = fl(q,small(1000000000))
          # 10^20 / 10^12, exactly.
          +tail = fl(pad,small(1000))
          +center = mul(small(128),q)
          add_row(build(ts,r,Band{Box{center,center},Last{}},tail,tail),r,build_rows(p,(r + 1 : U32),ts)),
        _ =>
          build_rows(p,(r + 1 : U32),ts))

def get_class(+cs: Classes,+r: U32) -> Bands:
  match cs:
    case DoneClasses{}:
      Last{}
    case Row{s,b,t}:
      choose_Bands(U32.is_eq(s,r),
        _ =>
          b,
        _ =>
          get_class(t,r))

def choose_Box(b: Bool, yes: Unit -> Box, no: Unit -> Box) -> Box:
  match b:
    case True{}:
      yes(Unit{})
    case False{}:
      no(Unit{})


def get_term(+ts: Terms,+n: U32) -> Box:
  match ts:
    case EndTerms{}:
      Box{zero(),zero()}
    case Term{k,b,t}:
      choose_Box(U32.is_eq(k,n),
        _ =>
          b,
        _ =>
          get_term(t,n))

def scale(xs: Bands, +low: Big, +high: Big, +q: Big) -> Bands:
  match xs:
    case Last{}:
      Last{}
    case Band{Box{a,b},t}:
      Band{Box{fl(mul(a,low),q),ceil(mul(b,high),q)},scale(t,low,high,q)}

def scaled(xs: Bands,w: Box) -> Bands:
  match w:
    case Box{l,h}:
      scale(xs,l,h,qscale())

type Scan is Data:
  TooClose{r: U32, gap: U32}
  Scan{count: U32, closest: Big, r: U32, gap: U32}

def choose_Scan(b: Bool, yes: Unit -> Scan, no: Unit -> Scan) -> Scan:
  match b:
    case True{}:
      yes(Unit{})
    case False{}:
      no(Unit{})


def update(v: Scan,+d: Big,+r: U32,+g: U32) -> Scan:
  match v:
    case TooClose{a,b}:
      TooClose{a,b}
    case Scan{+c,+m,s,h}:
      choose_Scan(lt(d,m),
        _ =>
          Scan{(c + 1 : U32),d,r,g},
        _ =>
          Scan{(c + 1 : U32),m,s,h})

def choose_Big(b: Bool, yes: Unit -> Big, no: Unit -> Big) -> Big:
  match b:
    case True{}:
      yes(Unit{})
    case False{}:
      no(Unit{})


def step_sep(a: Box,b: Box) -> Big:
  match a b:
    case Box{+l,+h} Box{+lo,+hi}:
      choose_Big(gt(l,hi),
        _ =>
          sub(l,hi),
        _ =>
          choose_Big(gt(lo,h),
            _ =>
              sub(lo,h),
            _ =>
              zero()))

def between(+n: Nat, xs: Bands, ys: Bands, +r: U32,+gap: U32,+minsep: Big, +v: Scan) -> Scan:
  match n xs ys v:
    case 0n a b c:
      TooClose{r,gap}
    case 1n+p Last{} b c:
      c
    case 1n+p Band{a,at} Last{} c:
      c
    case 1n+p Band{+a,+at} Band{+b,+bt} TooClose{s,g}:
      TooClose{s,g}
    case 1n+p Band{+a,+at} Band{+b,+bt} Scan{+c,+m,+s,+g}:
      +sep = step_sep(a,b)
      choose_Scan(gt(sep,minsep),
        _ =>
          +next = update(Scan{c,m,s,g},sep,r,gap)
          choose_Scan(lt(bhi(a),bhi(b)),
            _ =>
              between(p,at,Band{b,bt},r,gap,minsep,next),
            _ =>
              between(p,Band{a,at},bt,r,gap,minsep,next)),
        _ =>
          TooClose{r,gap})

def compare_gap(+xs: Bands,+ys: Bands,r: U32,gap: U32,minsep: Big,v: Scan) -> Scan:
  between(Nat.add(1n,Nat.add(bands_fuel(xs),bands_fuel(ys))),xs,ys,r,gap,minsep,v)

def gaps(+n: Nat,+gap: U32,+r: U32,+xs: Bands,+cs: Classes,+ts: Terms,+minsep: Big,+v: Scan) -> Scan:
  match n:
    case 0n:
      v
    case 1n+p:
      +other = U32.mod((r + gap : U32),60)
      choose_Scan(mod60_ok(other),
        _ =>
          ys = scaled(get_class(cs,other),get_term(ts,U32.div(gap,2)))
          gaps(p,(gap + 4 : U32),r,xs,cs,ts,minsep,compare_gap(xs,ys,r,gap,minsep,v)),
        _ =>
          gaps(p,(gap + 4 : U32),r,xs,cs,ts,minsep,v))

def all_gaps(cs: Classes,+full: Classes,+ts: Terms,+minsep: Big,+v: Scan) -> Scan:
  match cs:
    case DoneClasses{}:
      v
    case Row{r,b,t}:
      all_gaps(t,full,ts,minsep,gaps(15n,4,r,b,full,ts,minsep,v))

type Extrema is Data:
  Ends{n: U32, lo: Big, hi: Big}

def choose_U32(b: Bool, yes: Unit -> U32, no: Unit -> U32) -> U32:
  match b:
    case True{}:
      yes(Unit{})
    case False{}:
      no(Unit{})


def max32(+a: U32,+b: U32) -> U32:
  choose_U32(U32.is_lt(a,b),
    _ =>
      b,
    _ =>
      a)

def band_extrema(xs: Bands, +n: U32, +lo: Big, +hi: Big) -> Extrema:
  match xs:
    case Last{}:
      Ends{n,lo,hi}
    case Band{Box{l,h},t}:
      band_extrema(t,(n + 1 : U32),vmin(l,lo),vmax(h,hi))

def comb_ext(a: Extrema,b: Extrema) -> Extrema:
  match a b:
    case Ends{n,l,h} Ends{m,p,q}:
      Ends{max32(n,m),vmin(l,p),vmax(h,q)}

def geo_ext(cs: Classes, v: Extrema) -> Extrema:
  match cs:
    case DoneClasses{}:
      v
    case Row{r,b,t}:
      geo_ext(t,comb_ext(band_extrema(b,0,qscale(),zero()),v))

def report(v: Scan,u: Extrema) -> String:
  match v u:
    case TooClose{r,g} Ends{n,l,h}:
      String.concat(["FAIL overlap r=",U32.show(r)," gap=",U32.show(g)])
    case Scan{n,m,r,g} Ends{k,l,h}:
      String.concat(["PASS analytic comparisons=",U32.show(n)," maxBandCount=",U32.show(k)," worst r=",U32.show(r)," gap=",U32.show(g),"\nclosestUnits(base65536 low-first)=",show_d(digits(m)),"\nleastBandEndpointUnits(base65536 low-first)=",show_d(digits(l))])

def choose_String(b: Bool, yes: Unit -> String, no: Unit -> String) -> String:
  match b:
    case True{}:
      yes(Unit{})
    case False{}:
      no(Unit{})


def far_gate(+e: Extrema,+cs: Classes,+ts: Terms,+budget: Big) -> String:
  match e:
    case Ends{+n,+l,+h}:
      biggest = ceil(mul(h,bhi(get_term(ts,30))),qscale())
      choose_String(gt(l,add(biggest,budget)),
        _ =>
          report(all_gaps(cs,cs,ts,budget,Scan{0,qscale(),0,0}),Ends{n,l,h}),
        _ =>
          "FAIL far bands")

def table_gate(t: Table,+ts: Terms,+budget: Big) -> String:
  match t:
    case FailedTable{}:
      "FAIL nonpositive band or forbidden bound"
    case Rows{+cs}:
      far_gate(geo_ext(cs,Ends{0,qscale(),zero()}),cs,ts,budget)

def prerequisites() -> Bool:
  +p = small(396737)
  dusart = lt(bhi(exp_box(small(64),small(5))),mul(tscale(),small(396738)))
  pref = lt(add(mul(small(4097),p),small(8192)),mul(small(6144),sub(p,small(4))))
  +a = mul(small((121 * 2048 : U32)),sub(p,small(4)))
  +b = mul(small(2),add(mul(small(4097),p),small((123 * 4096 : U32))))
  +r = mul(small(4097),p)
  exp_domain = Bool.and(
    lt(mul(small(60),add(mul(small(2),p),small(6))),mul(small(128),p)),
    Bool.and(lt(mul(small(122880),p),mul(small(32),r)),lt(a,mul(small(32),b))))
  tail = gt(blo(exp_box(a,b)),mul(small(3),mul(tscale(),pow10(12n))))
  endpoint = U32.is_eq((11 * 36067 : U32),396737)
  Bool.and(endpoint,Bool.and(exp_domain,Bool.and(dusart,Bool.and(pref,tail))))

def verify(budget_divisor: U32) -> String:
  choose_String(prerequisites(),
    _ =>
      +ts = terms(60n,1)
      table_gate(build_rows(60n,0,ts),ts,fl(qscale(),small(budget_divisor))),
    _ =>
      "FAIL cutoff, exponent domain, log, prefactor, or analytic tail prerequisite")

def main() -> String:
  verify(1000000)

# A deliberately oversized required margin: some actual band pairs are
# closer than 10^-3 (the certificate only requires >10^-6).
def analytic_mutation() -> String:
  verify(1000)
