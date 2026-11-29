import Base
import ../src/finite_arith.bend as A
import ../src/finite.bend as F

# A taut guess of the same value is not a separation. Sign and true-overlap
# controls use the same predicates as the checked scan.
def box() -> A.Box:
  A.with_sign(A.power(17,19,31),False{})

def well_apart() -> Bool:
  A.gap(box(),A.box_one())

def overlap() -> Bool:
  A.gap(box(),A.sum(box(),A.symmetric(A.unit())))

def wrong_sign() -> Bool:
  A.sless(A.Pos{A.zero()},A.lower(A.with_sign(A.power(17,19,31),True{})))

def branch_pts() -> F.Slots:
  F.Slot{A.with_sign(A.PB{A.one(),A.one()},False{}),
    A.Box{A.Pos{A.zero()},A.Pos{A.one()}},F.End{}}

def branch_work(actual: A.Box) -> F.PairBox:
  F.Work{actual,A.PB{A.one(),A.one()},False{}}

def zero_box() -> A.Box:
  A.Box{A.Pos{A.zero()},A.Pos{A.zero()}}

def actual_misses_branches() -> F.Branches:
  F.exclude(branch_pts(),zero_box(),A.box_one(),
    branch_work(A.with_sign(A.ratio(3,2),False{})),False{})

def actual_hits_branch() -> F.Branches:
  F.exclude(branch_pts(),zero_box(),A.box_one(),
    branch_work(A.with_sign(A.ratio(2,1),False{})),False{})

def exact_third() -> A.PositiveBox:
  # (Q - 1)/3 and (Q + 2)/3 in radix 4096.
  A.PB{A.Digits{1365,1365,1365,0},A.Digits{1366,1365,1365,0}}
