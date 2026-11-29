import Base
import ../src/finite_arith.bend as A
import ../src/finite.bend as F
import ./finite_controls.bend as C

law ratio_brackets_one_third:
  {A.ratio(1,3) == C.exact_third() : A.PositiveBox}

law enclosure_is_strictly_apart:
  {C.well_apart() == True{} : Bool}

law sign_flip_is_not_positive:
  {C.wrong_sign() == False{} : Bool}

law enclosing_original_is_not_separation:
  {C.overlap() == False{} : Bool}

law both_branches_checked:
  {C.actual_misses_branches() == F.Br{True{},3} : F.Branches}

law overlap_of_one_branch_is_rejected:
  {C.actual_hits_branch() == F.Br{False{},3} : F.Branches}

law bridge_first_integer_is_composite:
  {(11 * 36067 : U32) == 396737 : U32}

law bridge_second_integer_is_composite:
  {(2 * 198369 : U32) == 396738 : U32}
