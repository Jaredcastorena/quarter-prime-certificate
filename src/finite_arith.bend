import Base

# A nonnegative fixed - point integer has 4 canonical radix - 4096 digits,
# little endian. Scale Q=4096^3=2^36.
type U is Data:
  Digits{d0: U32, d1: U32, d2: U32, d3: U32}

type Signed is Data:
  Pos{a: U}
  Neg{a: U}

type Box is Data:
  Box{low: Signed, high: Signed}

type PositiveBox is Data:
  PB{down: U, up: U}

def zero() -> U:
  Digits{0,0,0,0}

def one() -> U:
  Digits{0,0,0,1}

def unit() -> U:
  Digits{1,0,0,0}

def add(a: U, b: U) -> U:
  match a b:
    case Digits{a0,a1,a2,a3} Digits{b0,b1,b2,b3}:
      +v0 = (a0 + b0 : U32)
      +v1 = (a1 + b1 + U32.shrn(v0,12n) : U32)
      +v2 = (a2 + b2 + U32.shrn(v1,12n) : U32)
      Digits{U32.and(v0,4095),U32.and(v1,4095),U32.and(v2,4095),
          (a3 + b3 + U32.shrn(v2,12n) : U32)}

def sub(a: U, b: U) -> U:
  match a b:
    case Digits{a0,a1,a2,a3} Digits{b0,b1,b2,b3}:
      +v0 = (4096 + a0 - b0 : U32)
      +v1 = (4095 + a1 - b1 + U32.shrn(v0,12n) : U32)
      +v2 = (4095 + a2 - b2 + U32.shrn(v1,12n) : U32)
      Digits{U32.and(v0,4095),U32.and(v1,4095),U32.and(v2,4095),
          (a3 + U32.shrn(v2,12n) - b3 - 1 : U32)}

def less(a: U, b: U) -> Bool:
  match a b:
    case Digits{+a0,+a1,+a2,+a3} Digits{+b0,+b1,+b2,+b3}:
      U32.is_lt(a3,b3) || (U32.is_eq(a3,b3) &&
        (U32.is_lt(a2,b2) || (U32.is_eq(a2,b2) &&
        (U32.is_lt(a1,b1) || (U32.is_eq(a1,b1) && U32.is_lt(a0,b0))))))

def equal(+a: U, +b: U) -> Bool:
  Bool.not(less(a,b) || less(b,a))

def nonzero(a: U) -> Bool:
  match a:
    case Digits{a,b,c,d}:
      U32.is_ne(U32.or(U32.or(a,b),U32.or(c,d)),0)

def differ(a: U, b: U, flip: Bool) -> Signed:
  match flip:
    case False{}:
      Pos{sub(a,b)}
    case True{}:
      Neg{sub(b,a)}

def sadd(a: Signed, b: Signed) -> Signed:
  match a b:
    case Pos{x} Pos{y}:
      Pos{add(x,y)}
    case Neg{x} Neg{y}:
      Neg{add(x,y)}
    case Pos{+x} Neg{+y}:
      differ(x,y,less(x,y))
    case Neg{+x} Pos{+y}:
      differ(y,x,less(y,x))

def sminus(a: Signed) -> Signed:
  match a:
    case Pos{x}:
      Neg{x}
    case Neg{x}:
      Pos{x}

def sless(a: Signed, b: Signed) -> Bool:
  match a b:
    case Pos{x} Pos{y}:
      less(x,y)
    case Neg{x} Neg{y}:
      less(y,x)
    case Pos{_} Neg{_}:
      False{}
    case Neg{x} Pos{y}:
      nonzero(x) || nonzero(y)

def mul_parts(a: U, b: U) -> U & U32:
  match a b:
    case Digits{+a0,+a1,+a2,+a3} Digits{+b0,+b1,+b2,+b3}:
      +c0 = (a0 * b0 : U32)
      +c1 = (a0 * b1 + a1 * b0 + U32.shrn(c0,12n) : U32)
      +c2 = (a0 * b2 + a1 * b1 + a2 * b0 + U32.shrn(c1,12n) : U32)
      +c3 = (a0 * b3 + a1 * b2 + a2 * b1 + a3 * b0 + U32.shrn(c2,12n) : U32)
      +c4 = (a1 * b3 + a2 * b2 + a3 * b1 + U32.shrn(c3,12n) : U32)
      +c5 = (a2 * b3 + a3 * b2 + U32.shrn(c4,12n) : U32)
      +c6 = (a3 * b3 + U32.shrn(c5,12n) : U32)
      (Digits{U32.and(c3,4095),U32.and(c4,4095),U32.and(c5,4095),c6},
       U32.and(U32.or(U32.or(c0,c1),c2),4095))

def ceiling(a: U, rem: Bool) -> U:
  match rem:
    case False{}:
      a
    case True{}:
      add(a,unit())

def floor_parts(pair: U & U32) -> U:
  (q,_) = pair
  q

def ceil_parts(pair: U & U32) -> U:
  (q,r) = pair
  ceiling(q,U32.is_ne(r,0))

def mul_floor(a: U,b: U) -> U:
  floor_parts(mul_parts(a,b))

def mul_ceil(a: U,b: U) -> U:
  ceil_parts(mul_parts(a,b))

def factor_l(a: Signed, f: PositiveBox) -> Signed:
  match a f:
    case Pos{x} PB{l,_}:
      Pos{mul_floor(x,l)}
    case Neg{x} PB{_,h}:
      Neg{mul_ceil(x,h)}

def factor_h(a: Signed, f: PositiveBox) -> Signed:
  match a f:
    case Pos{x} PB{_,h}:
      Pos{mul_ceil(x,h)}
    case Neg{x} PB{l,_}:
      Neg{mul_floor(x,l)}

def scale(z: Box, +f: PositiveBox) -> Box:
  match z:
    case Box{l,h}:
      Box{factor_l(l,f),factor_h(h,f)}

def sum(a: Box,b: Box) -> Box:
  match a b:
    case Box{l,h} Box{x,y}:
      Box{sadd(l,x),sadd(h,y)}

def lower(a: Box) -> Signed:
  match a:
    case Box{l,_}:
      l

def upper(a: Box) -> Signed:
  match a:
    case Box{_,h}:
      h

def box_one() -> Box:
  Box{Pos{one()},Pos{one()}}

def pmul(a: PositiveBox, b: PositiveBox) -> PositiveBox:
  match a b:
    case PB{l,h} PB{x,y}:
      PB{mul_floor(l,x),mul_ceil(h,y)}

def ratio(+a: U32,+b: U32) -> PositiveBox:
  +hi = U32.div(a,b)
  +r2 = (4096 * U32.mod(a,b) : U32)
  +r1 = (4096 * U32.mod(r2,b) : U32)
  +r0 = (4096 * U32.mod(r1,b) : U32)
  +q = {Digits{U32.div(r0,b),U32.div(r1,b),U32.div(r2,b),hi} : U}
  PB{q,ceiling(q,U32.is_ne(U32.mod(r0,b),0))}

def pow_use(+m: PositiveBox, a: PositiveBox, odd: Bool) -> PositiveBox:
  match odd:
    case False{}:
      a
    case True{}:
      pmul(a,m)

def powers(fuel: Nat, +e: U32, +p: PositiveBox, a: PositiveBox, more: Bool) -> PositiveBox:
  match fuel:
    case 0n:
      a
    case 1n+f:
      match more:
        case False{}:
          a
        case True{}:
          +next = U32.shr(e)
          powers(f,next,pmul(p,p),pow_use(p,a,U32.is_ne(U32.and(e,1),0)),U32.is_ne(next,0))

def power(a: U32, b: U32, +e: U32) -> PositiveBox:
  powers(18n,e,ratio(a,b),PB{one(),one()},U32.is_ne(e,0))

def p_hi(a: PositiveBox) -> U:
  match a:
    case PB{_,h}:
      h

def p_lo(a: PositiveBox) -> U:
  match a:
    case PB{l,_}:
      l

def tail_hi(+j: U32,+e: U32,d: U32) -> U:
  p_hi(pmul(ratio(j,(2 * (e - 1) : U32)),power(j,(j + d : U32),(e - 1 : U32))))

def symmetric(+v: U) -> Box:
  Box{Neg{v},Pos{v}}

def with_sign(i: PositiveBox, neg: Bool) -> Box:
  match i neg:
    case PB{l,h} True{}:
      Box{Neg{h},Neg{l}}
    case PB{l,h} False{}:
      Box{Pos{l},Pos{h}}

def gap(a: Box,b: Box) -> Bool:
  match a b:
    case Box{al,ah} Box{bl,bh}:
      sless(ah,bl) || sless(bh,al)
