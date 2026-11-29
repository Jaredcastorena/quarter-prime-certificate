import Base
import ./finite_arith.bend as A

def extent() -> U32:
  397137

def cutoff() -> U32:
  396737

# Native exact Eratosthenes sieve. Zero = initially unmarked.
def mark(fuel: Nat, arr: Array<U32>, +v: U32, +p: U32, more: Bool) -> Array<U32>:
  match fuel:
    case 0n:
      arr
    case 1n+f:
      match more:
        case False{}:
          arr
        case True{}:
          +n = (v + p : U32)
          mark(f,Array.set(U32,arr,v,1),n,p,U32.is_lt(n,extent()))

def run_mark(+p: U32, arr: Array<U32>, active: Bool) -> Array<U32>:
  match active:
    case False{}:
      arr
    case True{}:
      mark(198569n,arr,(p * p : U32),p,True{})

def maybe_mark(p: U32, r: Array<U32> & U32) -> Array<U32>:
  (arr,c) = r
  run_mark(p,arr,U32.is_eq(c,0))

def sieve_loop(fuel: Nat, +p: U32, arr: Array<U32>) -> Array<U32>:
  match fuel:
    case 0n:
      arr
    case 1n+f:
      sieve_loop(f,(p + 1 : U32),maybe_mark(p,Array.get(U32,arr,p)))

def prepend_if(p: U32, ps: List<&2,U32>, prime: Bool) -> List<&2,U32>:
  match prime:
    case True{}:
      p <> ps
    case False{}:
      ps

def to_primes(fuel: Nat, +n: U32, r: Array<U32> & U32, ps: List<&2,U32>) -> List<&2,U32>:
  match fuel:
    case 0n:
      ps
    case 1n+f:
      (arr,is_m) = r
      +v = (n - 1 : U32)
      to_primes(f,v,Array.get(U32,arr,v),prepend_if(n,ps,U32.is_eq(is_m,0)))

def extract(arr: Array<U32>) -> List<&2,U32>:
  to_primes(397135n,397136,Array.get(U32,arr,397136),Nil{})

def primes() -> List<&2,U32>:
  # Last attempted base is 630: 630^2 < extent <= 631^2.
  extract(sieve_loop(629n,2,[0 : U32^19n]))

def is_wheel(+n: U32) -> Bool:
  U32.is_ne(U32.mod(n,2),0) && U32.is_ne(U32.mod(n,3),0) &&
  U32.is_ne(U32.mod(n,5),0) && U32.is_ne(U32.mod(n,7),0)

def head_term(+q: U32, +e: U32, +v: U32, a: A.Box, within: Bool) -> A.Box:
  match within:
    case False{}:
      a
    case True{}:
      A.sum(a,A.with_sign(A.power(q,v,e),U32.is_ne(U32.mod((v - q : U32),4),0)))

def true_terms(ps: List<&2,U32>, +q: U32, +e: U32, a: A.Box, within: Bool) -> A.Box:
  match ps within:
    case Nil{} _:
      a
    case _ False{}:
      a
    case +v <> tail True{}:
      +inbound = U32.is_le(v,(q + 120 : U32))
      true_terms(tail,q,e,head_term(q,e,v,a,inbound),inbound)

type Slots is Data:
  End{}
  Slot{term: A.Box, envelope: A.Box, tail: Slots}

def optional(b: A.Box, is_neg: Bool) -> A.Box:
  match is_neg:
    case True{}:
      A.Box{A.lower(b),A.Pos{A.zero()}}
    case False{}:
      A.Box{A.Pos{A.zero()},A.upper(b)}

def slot_env(s: Slots, fallback: A.Box) -> A.Box:
  match s:
    case End{}:
      fallback
    case Slot{_,e,_}:
      e

def push_slot(+j: U32,+e: U32,+d: U32,+tail: A.Box,+xs: Slots, allowed: Bool) -> Slots:
  match allowed:
    case False{}:
      xs
    case True{}:
      +sgn = U32.is_ne(U32.mod(d,4),0)
      +term = A.with_sign(A.power(j,(j + d : U32),e),sgn)
      Slot{term,A.sum(optional(term,sgn),slot_env(xs,tail)),xs}

def build_slots(fuel: Nat, +j: U32, +e: U32, +d: U32, +tail: A.Box, xs: Slots) -> Slots:
  match fuel:
    case 0n:
      xs
    case 1n+f:
      build_slots(f,j,e,(d - 2 : U32),tail,push_slot(j,e,d,tail,xs,is_wheel((j + d : U32))))

type PairBox is Data:
  Work{z: A.Box, factor: A.PositiveBox, later: Bool}

def choose_work(+q: U32,+j: U32,+e: U32,+z: A.Box,later: Bool) -> PairBox:
  match later:
    case True{}:
      Work{z,A.power(q,j,e),True{}}
    case False{}:
      Work{A.scale(z,A.power(j,q,e)),A.PB{A.one(),A.one()},False{}}

def scaled_candidate(z: A.Box, m: A.PositiveBox, later: Bool) -> A.Box:
  match later:
    case False{}:
      z
    case True{}:
      A.scale(z,m)

def disjoint(candidate: A.Box, w: PairBox) -> Bool:
  match w:
    case Work{actual,factor,later}:
      A.gap(scaled_candidate(candidate,factor,later),actual)

def below(candidate: A.Box,w: PairBox) -> Bool:
  match w:
    case Work{actual,factor,later}:
      A.sless(A.upper(scaled_candidate(candidate,factor,later)),A.lower(actual))

type Branches is Data:
  Br{ok: Bool,count: U32}

def merge_br(x: Branches, y: Branches) -> Branches:
  match x y:
    case Br{r,m} Br{s,n}:
      Br{r && s,(m + n + 1 : U32)}

def exclude(s: Slots, +tail: A.Box, +pre: A.Box, +w: PairBox, excluded: Bool) -> Branches:
  match s excluded:
    case _ True{}:
      Br{True{},1}
    case End{} False{}:
      Br{False{},1}
    case Slot{term,_,+rest} False{}:
      +nil_sep = disjoint(A.sum(pre,slot_env(rest,tail)),w)
      +inc = A.sum(pre,term)
      +inc_sep = disjoint(A.sum(inc,slot_env(rest,tail)),w)
      merge_br(exclude(rest,tail,pre,w,nil_sep),exclude(rest,tail,inc,w,inc_sep))

def check_boxes(+j: U32,+e: U32,+w: PairBox, cheap: Bool) -> Branches:
  match cheap:
    case True{}:
      Br{True{},0}
    case False{}:
      +t = A.symmetric(A.tail_hi(j,e,121))
      +s = build_slots(60n,j,e,120,t,End{})
      +r = disjoint(A.sum(A.box_one(),slot_env(s,t)),w)
      exclude(s,t,A.box_one(),w,r)

def rival_boxes(+j: U32,+e: U32,+w: PairBox) -> Branches:
  check_boxes(j,e,w,below(A.sum(A.box_one(),A.symmetric(A.tail_hi(j,e,1))),w))

type Counts is Data:
  Counts{p: U32, q: U32, j: U32, checked: U32, rivals: U32, branches: U32, ok: Bool}

def fresh() -> Counts:
  Counts{0,0,0,0,0,0,True{}}

def fail(p: U32, q: U32, j: U32,c: Counts) -> Counts:
  match c:
    case Counts{_,_,_,d,r,b,_}:
      Counts{p,q,j,d,r,b,False{}}

def add_rivals(p: U32,q: U32,j: U32,c: Counts,br: Branches) -> Counts:
  match c br:
    case Counts{a,b,k,d,r,s,_} Br{True{},t}:
      Counts{a,b,k,d,(r + 1 : U32),(s + t : U32),True{}}
    case Counts{_,_,_,d,r,s,_} Br{False{},t}:
      Counts{p,q,j,d,(r + 1 : U32),(s + t : U32),False{}}

def is_ok(c: Counts) -> Bool:
  match c:
    case Counts{_,_,_,_,_,_,r}:
      r

def compare_rival(+p: U32,+q: U32,+j: U32,+e: U32,z: A.Box,c: Counts, use: Bool) -> Counts:
  match use:
    case False{}:
      c
    case True{}:
      add_rivals(p,q,j,c,rival_boxes(j,e,choose_work(q,j,e,z,U32.is_lt(q,j))))

def rivals(fuel: Nat,+p: U32,+q: U32,+j: U32,+bound: U32,+e: U32,+z: A.Box,+c: Counts,more: Bool) -> Counts:
  match fuel:
    case 0n:
      c
    case 1n+f:
      match more:
        case False{}:
          c
        case True{}:
          +jp = (j + 4 : U32)
          +new = compare_rival(p,q,j,e,z,c,U32.is_ne(j,q) && is_wheel(j))
          rivals(f,p,q,jp,bound,e,z,new,is_ok(new) && U32.is_le(jp,bound))

def count_step(c: Counts) -> Counts:
  match c:
    case Counts{p,q,j,d,r,b,True{}}:
      Counts{p,q,j,(d + 1 : U32),r,b,True{}}
    case Counts{p,q,j,d,r,b,False{}}:
      Counts{p,q,j,d,r,b,False{}}

def check_sign(+p: U32,+q: U32,+e: U32,+z: A.Box,c: Counts,+bound: U32,good: Bool) -> Counts:
  match good:
    case False{}:
      fail(p,q,q,c)
    case True{}:
      +delta = (1 + U32.mod((q - p - 1 : U32),4) : U32)
      +j = (p + delta : U32)
      count_step(rivals(29n,p,q,j,bound,e,z,c,U32.is_le(j,bound)))

def one_step(+p: U32,+q: U32,ps: List<&2,U32>,c: Counts,bound: U32) -> Counts:
  +e = U32.div((p + 3 : U32),4)
  +z = true_terms(ps,q,e,A.sum(A.box_one(),A.symmetric(A.tail_hi(q,e,121))),True{})
  check_sign(p,q,e,z,c,bound,
    A.sless(A.Pos{A.zero()},A.lower(z)) &&
    U32.is_lt(U32.div((q + 120 : U32),q),q) && is_wheel(q))

def select_step(+p: U32,q: U32,ps: List<&2,U32>,c: Counts,b: U32,doit: Bool) -> Counts:
  match doit:
    case False{}:
      c
    case True{}:
      one_step(p,q,ps,c,(p + b : U32))

def tier(l: Bool, m: Bool, n: Bool, o: Bool) -> U32:
  match l m n o:
    case True{} _ _ _:
      8
    case _ True{} _ _:
      20
    case _ _ True{} _:
      36
    case _ _ _ True{}:
      72
    case _ _ _ _:
      112

def choose_bound(+p: U32) -> U32:
  tier(U32.is_lt(p,100),U32.is_lt(p,1000),U32.is_lt(p,10000),U32.is_lt(p,100000))

def check_prev(+p: U32,+q: U32,ps: List<&2,U32>,+c: Counts,+bound: U32,good: Bool) -> Counts:
  match good:
    case False{}:
      fail(p,q,0,c)
    case True{}:
      select_step(p,q,ps,c,bound,U32.is_ge(p,13))

def scan(ps: List<&2,U32>,+p: U32,+c: Counts,+stop: U32,more: Bool) -> Counts:
  match ps more:
    case _ False{}:
      c
    case Nil{} True{}:
      fail(p,0,0,c)
    case +q <> +tail True{}:
      +bound = choose_bound(p)
      +z = check_prev(p,q,tail,c,bound,U32.is_le((q - p : U32),bound))
      scan(tail,q,z,stop,is_ok(z) && U32.is_lt(q,stop))

def run(ps: List<&2,U32>,stop: U32) -> Counts:
  match ps:
    case Nil{}:
      fail(0,0,0,fresh())
    case p <> tail:
      scan(tail,p,fresh(),stop,True{})

def show(c: Counts) -> IO(Unit):
  match c:
    case Counts{_,_,_,d,r,b,True{}}:
      do IO<Unit>:
        IO.print("Finite certificate accepted: " ++ U32.show(d) ++ " predecessors, " ++ U32.show(r) ++ " rivals, " ++ U32.show(b) ++ " branch nodes.")
    case Counts{p,q,j,d,r,b,False{}}:
      IO.die(Unit,1,"Finite certificate rejected at p/q/j=" ++ U32.show(p) ++ "/" ++ U32.show(q) ++ "/" ++ U32.show(j) ++
        " with completed / rivals / branches " ++ U32.show(d) ++ "/" ++ U32.show(r) ++ "/" ++ U32.show(b))

def main() -> IO(Unit):
  show(run(primes(),cutoff()))
