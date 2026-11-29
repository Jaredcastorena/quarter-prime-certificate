import Base

# Directed fixed point; one unit is 1/32768. No host table.
type Box is Data:
  Enclose{lo: U32, hi: U32}

type Totals is Data:
  Sums{poslo: U32, poshi: U32, neglo: U32, neghi: U32}

type Rival is Data:
  Compared{count: U32, margin: U32}

type Seed is Data:
  Certified{p: U32, q: U32, e: U32, lo: U32, hi: U32, count: U32, margin: U32}

def unit() -> U32:
  32768

def gcd(+fuel: Nat, +a: U32, +b: U32) -> U32:
  match fuel:
    case 0n:
      a
    case 1n+k:
      +z = U32.is_zero(b)
      gcd(k,Bool.pick(U32,z,a,b),Bool.pick(U32,z,b,(a % U32.max(b,1) : U32)))

def upward(+n: U32, +d: U32) -> U32:
  ((n + d - 1) / d : U32)

# Exact when a^e <= cap; returns cap+1 otherwise, which suffices
# when dividing a positive numerator <= cap by the true power.
def bounded_pow(+a: U32, +n: Nat, +cap: U32, +acc: U32) -> U32:
  match n:
    case 0n:
      acc
    case 1n+k:
      +over = (acc > cap / a : U32)
      # If already over cap use an exact harmless product, then mark overflow.
      +product = (Bool.pick(U32,over,0,acc) * a : U32)
      bounded_pow(a,k,cap,Bool.pick(U32,over,(cap + 1 : U32),product))

def small_pow(+a: U32, +e: U32) -> U32:
  (a * a * Bool.pick(U32,U32.is_eq(e,2),1,a) : U32)

def ratio(+a: U32, +b: U32, +e: U32) -> Box:
  +n = (unit() * small_pow(a,e) : U32)
  +d = bounded_pow(b, U32.to_nat(e), n, 1)
  Enclose{(n / d : U32), upward(n, d)}

# Upper bound j^e/[2(e-1)(j+10001)^(e-1)], scaled by unit().
def tail(+j: U32, +e: U32) -> U32:
  +n = (unit() * small_pow(j,e) : U32)
  +c = (2 * (e - 1) : U32)
  +d = bounded_pow((j + 10001 : U32), U32.to_nat((e - 1 : U32)), (n / c : U32), 1)
  upward(n, (c * d : U32))

def add_term(+box: Box, +sums: Totals, +d: U32) -> Totals:
  match box sums:
    case Enclose{lo, hi} Sums{pl, ph, nl, nh}:
      +k = Bool.to_u32(U32.is_zero((d % 4 : U32)))
      Sums{(pl + k * lo : U32),(ph + k * hi : U32),(nl + (1 - k) * lo : U32),(nh + (1 - k) * hi : U32)}

def term_if(+okay: Bool, +j: U32, +d: U32, +e: U32, +acc: Totals) -> Totals:
  match okay:
    case True{}:
      add_term(ratio(j,(j + d : U32),e),acc,d)
    case False{}:
      acc

def head(+n: Nat, +j: U32, +wheel: U32, +e: U32, +d: U32, +acc: Totals) -> Totals:
  match n:
    case 0n:
      acc
    case 1n+k:
      +okay = U32.is_eq(gcd(24n,(j + d : U32),wheel),1)
      head(k,j,wheel,e,(d + 2 : U32),term_if(okay,j,d,e,acc))

def checked_box(+okay: Bool, +lo: U32, +hi: U32) -> Maybe<&2, Box>:
  match okay:
    case True{}:
      Some{Enclose{lo,hi}}
    case False{}:
      None{}

def safe_box(+lpos: U32, +lneg: U32, +hpos: U32, +hneg: U32) -> Maybe<&2, Box>:
  +okay = (lpos >= lneg : U32) && (hpos >= hneg : U32) && (hpos - hneg < 4 * unit() : U32)
  checked_box(okay,(lpos - lneg : U32),(hpos - hneg : U32))

def enclose(+s: Totals, +pad: U32, +actual: Bool) -> Maybe<&2, Box>:
  match s actual:
    case Sums{pl, ph, nl, nh} True{}:
      safe_box((unit() + pl : U32),(nh + pad : U32),(unit() + ph + pad : U32),nl)
    case Sums{_, ph, _, nh} False{}:
      # A candidate need only enclose its intersection with [0,inf):
      # the strictly positive true interval cannot meet the rest.
      safe_box(unit(),U32.min(unit(),(nh + pad : U32)),(unit() + ph + pad : U32),0)

def bands(+j: U32, +e: U32, +wheel: U32, +actual: Bool) -> Maybe<&2, Box>:
  enclose(head(5000n,j,wheel,e,2,Sums{0,0,0,0}),tail(j,e),actual)

def gap(+a: Box, +b: Box, +scale: Box) -> U32:
  match a b scale:
    case Enclose{a0,a1} Enclose{b0,b1} Enclose{c0,c1}:
      +l = (b0 * c0 / unit() : U32)
      +h = upward((b1 * c1 : U32),unit())
      U32.max((U32.max(l,a1) - a1 : U32),(U32.max(a0,h) - h : U32))

def compare_band(+candidate: Maybe<&2, Box>, +actual: Box, +scale: Box) -> U32:
  match candidate:
    case None{}:
      0
    case Some{ival}:
      gap(actual,ival,scale)

def update_rival(+cannot: Bool, +eligible: Bool, +j: U32, +q: U32, +e: U32, +wheel: U32, +actual: Box, +count: U32, +min_gap: U32) -> Rival:
  match cannot eligible:
    case True{} _:
      Compared{count,min_gap}
    case False{} False{}:
      Compared{(count + 1 : U32),0}
    case False{} True{}:
      +margin = compare_band(bands(j,e,wheel,False{}),actual,ratio(q,j,e))
      Compared{(count + 1 : U32),U32.min(min_gap,margin)}

def contenders(+n: Nat, +j: U32, +q: U32, +e: U32, +wheel: U32, +actual: Box, +mutate: Bool, +r: Rival) -> Rival:
  match n r:
    case 0n _:
      r
    case 1n+k Compared{count, min_gap}:
      +skip = (U32.is_eq(j,q) && Bool.not(mutate)) || U32.is_ne((j % 4 : U32),(q % 4 : U32)) || U32.is_ne(gcd(24n,j,wheel),1)
      +next = update_rival(skip,(j >= q : U32),j,q,e,wheel,actual,count,min_gap)
      contenders(k,(j + 1 : U32),q,e,wheel,actual,mutate,next)

def prime(+n: U32) -> Bool:
  # All invocations satisfy 2<=n<=19, so only 2 and 3 can be prime divisors <=sqrt(n).
  U32.is_eq(n,2) || U32.is_eq(n,3) || (U32.is_ne((n % 2 : U32),0) && U32.is_ne((n % 3 : U32),0))

def first_hit(+a: U32, +b: U32) -> U32:
  Bool.pick(U32,U32.is_zero(a),b,a)

def next_prime(+remaining: Nat, +start: U32) -> U32:
  match remaining:
    case 0n:
      0
    case 1n+k:
      first_hit(Bool.pick(U32,prime(start),start,0),next_prime(k,(start + 1 : U32)))

def prefix_product(+n: Nat, +j: U32, +acc: U32) -> U32:
  match n:
    case 0n:
      acc
    case 1n+k:
      prefix_product(k,(j + 1 : U32),(acc * Bool.pick(U32,prime(j),j,1) : U32))

def done(+r: Rival, +actual: Box, +p: U32, +q: U32, +e: U32) -> Seed:
  match r actual:
    case Compared{count, margin} Enclose{lo, hi}:
      Certified{p,q,e,lo,hi,count,margin}

def certify(+actual: Maybe<&2, Box>, +p: U32, +q: U32, +e: U32, +wheel: U32, +mutate: Bool) -> Seed:
  match actual:
    case None{}:
      Certified{p,q,e,0,0,0,0}
    case Some{Enclose{lo,hi}}:
      +x = {Enclose{lo,hi} : Box}
      done(contenders(8n,(p + 1 : U32),q,e,wheel,x,mutate,Compared{0,lo}),x,p,q,e)

def run_seed(+valid: Bool, +p: U32, +q: U32, +e: U32, +wheel: U32, +mutate: Bool) -> Seed:
  match valid:
    case True{}:
      certify(bands(q,e,wheel,True{}),p,q,e,wheel,mutate)
    case False{}:
      Certified{p,q,e,0,0,0,0}

def seed(+p: U32, +mutate: Bool) -> Seed:
  +q = next_prime(8n,(p + 1 : U32))
  +e = ((p + 3) / 4 : U32)
  +wheel = prefix_product(U32.to_nat((p - 1 : U32)),2,1)
  +valid = (q > p : U32) && (q <= p + 8 : U32) && (U32.is_eq(e,2) || U32.is_eq(e,3))
  run_seed(valid,p,q,e,wheel,mutate)

def show_seed(+s: Seed) -> String:
  match s:
    case Certified{p,q,e,lo,hi,count,margin}:
      "p=" ++ U32.show(p) ++ " q=" ++ U32.show(q) ++ " e=" ++ U32.show(e) ++
      " lo=" ++ U32.show(lo) ++ " hi=" ++ U32.show(hi) ++ " rivals=" ++ U32.show(count) ++
      " min_margin=" ++ U32.show(margin)

def passes(+s: Seed) -> Bool:
  match s:
    case Certified{_,_,_,_,_,_,m}:
      (m * 1000 > unit() : U32)

def finish(+okay: Bool) -> IO(Unit):
  match okay:
    case True{}:
      IO.print("PASS seed certificate: 3 seeds, overlap mutation rejected")
    case False{}:
      IO.die(Unit,1,"Seed certificate failed or accepted the overlap mutation")

def check(+a: Seed, +b: Seed, +c: Seed, +negative: Seed) -> IO(Unit):
  do IO<Unit>:
    IO.print(show_seed(a))
    IO.print(show_seed(b))
    IO.print(show_seed(c))
    IO.print("overlap mutation: " ++ show_seed(negative))
    finish(passes(a) && passes(b) && passes(c) && Bool.not(passes(negative)))

def main() -> IO(Unit):
  check(seed(5,False{}),seed(7,False{}),seed(11,False{}),seed(5,True{}))
