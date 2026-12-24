CLASS ltcl_rules DEFINITION FINAL FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.
  PRIVATE SECTION.
    METHODS exact_balance FOR TESTING.
    METHODS boundary_overlap FOR TESTING.
    METHODS invalid_period FOR TESTING.
    METHODS overdraw FOR TESTING.
ENDCLASS.
CLASS ltcl_rules IMPLEMENTATION.
  METHOD exact_balance.
    cl_abap_unit_assert=>assert_initial( zcl_sl_rules=>validate(
      first = '20280228' last = '20280301' today = '20280228' year = '2028' available = 3 ) ).
  ENDMETHOD.
  METHOD boundary_overlap.
    cl_abap_unit_assert=>assert_true( zcl_sl_rules=>overlaps(
      first = '20270103' last = '20270104' existing_start = '20270102' existing_end = '20270103' ) ).
  ENDMETHOD.
  METHOD invalid_period.
    cl_abap_unit_assert=>assert_not_initial( zcl_sl_rules=>validate(
      first = '20271231' last = '20280101' today = '20271201' year = '2027' available = 5 ) ).
  ENDMETHOD.
  METHOD overdraw.
    cl_abap_unit_assert=>assert_not_initial( zcl_sl_rules=>validate(
      first = '20270101' last = '20270102' today = '20270101' year = '2027' available = 1 ) ).
  ENDMETHOD.
ENDCLASS.
