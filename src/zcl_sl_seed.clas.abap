CLASS zcl_sl_seed DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.
CLASS zcl_sl_seed IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(actor) = cl_abap_context_info=>get_user_technical_name( ).
    DATA(today) = cl_abap_context_info=>get_system_date( ).
    DATA manager TYPE zsl_account-manager VALUE 'DEMO_MGR'.
    out->write( actor ).
    IF manager = actor OR manager IS INITIAL.
      out->write( 'Set a separate manager' ).
      RETURN.
    ENDIF.
    GET TIME STAMP FIELD DATA(stamp).
    DATA(entry) = VALUE zsl_account( employee = actor manager = manager
      leaveyear = today(4) allowance = 20 changedat = stamp ).
    INSERT zsl_account FROM @entry.
    IF sy-subrc = 0.
      out->write( 'Created annual account' ).
    ELSE.
      out->write( 'Existing account preserved' ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
