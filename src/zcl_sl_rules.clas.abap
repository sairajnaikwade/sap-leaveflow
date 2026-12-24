CLASS zcl_sl_rules DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    CLASS-METHODS validate
      IMPORTING first TYPE d last TYPE d today TYPE d year TYPE zsl_account-leaveyear
                available TYPE i
      RETURNING VALUE(error) TYPE string.
    CLASS-METHODS overlaps
      IMPORTING first TYPE d last TYPE d existing_start TYPE d existing_end TYPE d
      RETURNING VALUE(found) TYPE abap_bool.
ENDCLASS.
CLASS zcl_sl_rules IMPLEMENTATION.
  METHOD validate.
    IF first IS INITIAL OR last IS INITIAL OR first < today OR last < first.
      error = 'Choose a valid date range starting today or later'.
    ELSEIF first(4) <> year OR last(4) <> year.
      error = 'Both dates must fall in the selected leave year'.
    ELSEIF last - first + 1 > available.
      error = 'Insufficient available days'.
    ENDIF.
  ENDMETHOD.
  METHOD overlaps.
    found = xsdbool( first <= existing_end AND last >= existing_start ).
  ENDMETHOD.
ENDCLASS.
