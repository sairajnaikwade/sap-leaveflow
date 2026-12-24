CLASS lhc_Account DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS authorize FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Account RESULT result.
    METHODS Apply FOR MODIFY IMPORTING keys FOR ACTION Account~Apply RESULT result.
ENDCLASS.

CLASS lhc_Account IMPLEMENTATION.
  METHOD authorize.
    DATA(actor) = cl_abap_context_info=>get_user_technical_name( ).
    READ ENTITIES OF zi_slaccount IN LOCAL MODE
      ENTITY Account ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(rows).
    LOOP AT rows INTO DATA(row).
      APPEND VALUE #( %tky = row-%tky
        %action-Apply = COND #( WHEN row-Employee = actor
          THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD Apply.
    DATA(actor) = cl_abap_context_info=>get_user_technical_name( ).
    DATA error TYPE string.
    LOOP AT keys INTO DATA(key).
      CLEAR error.
      READ ENTITIES OF zi_slaccount IN LOCAL MODE
        ENTITY Account ALL FIELDS WITH VALUE #( ( %tky = key-%tky ) ) RESULT DATA(rows).
      IF rows IS INITIAL.
        APPEND VALUE #( %tky = key-%tky %fail-cause = if_abap_behv=>cause-not_found ) TO failed-Account.
        CONTINUE.
      ENDIF.
      DATA(row) = rows[ 1 ].
      DATA(first) = key-%param-StartDate.
      DATA(last) = key-%param-EndDate.
      IF row-Employee <> actor OR row-Manager IS INITIAL OR row-Manager = actor.
        error = 'Only the employee can apply with a separate manager assigned'.
      ELSE.
        error = zcl_sl_rules=>validate(
          first = first last = last today = cl_abap_context_info=>get_system_date( )
          year = row-LeaveYear available = row-Allowance - row-ReservedDays - row-UsedDays ).
      ENDIF.
      IF error IS INITIAL.
        READ ENTITIES OF zi_slaccount IN LOCAL MODE
          ENTITY Account BY \_Requests ALL FIELDS WITH VALUE #( ( %tky = row-%tky ) )
          RESULT DATA(history) FAILED DATA(read_errors).
        IF read_errors IS NOT INITIAL.
          error = 'Unable to verify existing requests'.
        ENDIF.
        LOOP AT history INTO DATA(previous) WHERE State <> 'REJECTED'.
          IF zcl_sl_rules=>overlaps( first = first last = last
              existing_start = previous-StartDate existing_end = previous-EndDate ) = abap_true.
            error = 'Dates overlap a pending or approved request'.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.
      IF error IS INITIAL.
        DATA(days) = last - first + 1.
        GET TIME STAMP FIELD DATA(stamp).
        MODIFY ENTITIES OF zi_slaccount IN LOCAL MODE
          ENTITY Account UPDATE FIELDS ( ReservedDays )
            WITH VALUE #( ( %tky = row-%tky ReservedDays = row-ReservedDays + days ) )
          ENTITY Account CREATE BY \_Requests AUTO FILL CID
            FIELDS ( Manager StartDate EndDate DaysTaken State SubmittedAt )
            WITH VALUE #( ( %tky = row-%tky %target = VALUE #(
              ( Manager = row-Manager StartDate = first EndDate = last DaysTaken = days
                State = 'PENDING' SubmittedAt = stamp ) ) ) )
          FAILED DATA(changes_failed) REPORTED DATA(details).
      ENDIF.
      IF error IS NOT INITIAL.
        APPEND VALUE #( %tky = key-%tky ) TO failed-Account.
        APPEND VALUE #( %tky = key-%tky %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error text = error ) ) TO reported-Account.
      ELSEIF changes_failed IS NOT INITIAL.
        APPEND VALUE #( %tky = key-%tky ) TO failed-Account.
        APPEND LINES OF details-Account TO reported-Account.
        APPEND LINES OF details-Request TO reported-Request.
        APPEND VALUE #( %tky = key-%tky %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error text = 'Save failed. Roll back and refresh' ) ) TO reported-Account.
      ELSE.
        READ ENTITIES OF zi_slaccount IN LOCAL MODE
          ENTITY Account ALL FIELDS WITH VALUE #( ( %tky = key-%tky ) ) RESULT DATA(saved).
        APPEND VALUE #( %tky = key-%tky %param = saved[ 1 ] ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS lhc_Request DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS authorize FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Request RESULT result.
    METHODS Decide FOR MODIFY IMPORTING keys FOR ACTION Request~Decide RESULT result.
ENDCLASS.

CLASS lhc_Request IMPLEMENTATION.
  METHOD authorize.
    DATA(actor) = cl_abap_context_info=>get_user_technical_name( ).
    READ ENTITIES OF zi_slaccount IN LOCAL MODE
      ENTITY Request ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(rows).
    LOOP AT rows INTO DATA(row).
      APPEND VALUE #( %tky = row-%tky
        %action-Decide = COND #( WHEN row-Manager = actor AND row-Employee <> actor
          THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ) ) TO result.
    ENDLOOP.
  ENDMETHOD.

  METHOD Decide.
    DATA(actor) = cl_abap_context_info=>get_user_technical_name( ).
    DATA error TYPE string.
    LOOP AT keys INTO DATA(key).
      CLEAR error.
      READ ENTITIES OF zi_slaccount IN LOCAL MODE
        ENTITY Request ALL FIELDS WITH VALUE #( ( %tky = key-%tky ) ) RESULT DATA(rows).
      IF rows IS INITIAL.
        APPEND VALUE #( %tky = key-%tky %fail-cause = if_abap_behv=>cause-not_found ) TO failed-Request.
        CONTINUE.
      ENDIF.
      DATA(row) = rows[ 1 ].
      DATA(choice) = to_upper( key-%param-Outcome ).
      READ ENTITIES OF zi_slaccount IN LOCAL MODE
        ENTITY Request BY \_Account ALL FIELDS WITH VALUE #( ( %tky = row-%tky ) )
        RESULT DATA(accounts).
      IF lines( accounts ) <> 1.
        error = 'Account unavailable'.
      ELSE.
        DATA(acc) = accounts[ 1 ].
        IF row-Manager <> actor OR acc-Manager <> actor OR row-Employee = actor.
          error = 'Only the assigned manager may decide'.
        ELSEIF row-State <> 'PENDING'.
          error = 'Request already decided'.
        ELSEIF choice <> 'APPROVE' AND choice <> 'REJECT'.
          error = 'Enter APPROVE or REJECT'.
        ELSEIF row-DaysTaken <= 0 OR acc-ReservedDays < row-DaysTaken.
          error = 'Inconsistent balance. Contact the administrator'.
        ENDIF.
      ENDIF.
      IF error IS INITIAL.
        DATA(used) = acc-UsedDays + COND i( WHEN choice = 'APPROVE' THEN row-DaysTaken ELSE 0 ).
        GET TIME STAMP FIELD DATA(stamp).
        MODIFY ENTITIES OF zi_slaccount IN LOCAL MODE
          ENTITY Account UPDATE FIELDS ( ReservedDays UsedDays )
            WITH VALUE #( ( %tky = acc-%tky ReservedDays = acc-ReservedDays - row-DaysTaken UsedDays = used ) )
          ENTITY Request UPDATE FIELDS ( State DecidedBy DecidedAt )
            WITH VALUE #( ( %tky = row-%tky DecidedBy = actor DecidedAt = stamp
              State = COND #( WHEN choice = 'APPROVE' THEN 'APPROVED' ELSE 'REJECTED' ) ) )
          FAILED DATA(changes_failed) REPORTED DATA(details).
      ENDIF.
      IF error IS NOT INITIAL.
        APPEND VALUE #( %tky = key-%tky ) TO failed-Request.
        APPEND VALUE #( %tky = key-%tky %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error text = error ) ) TO reported-Request.
      ELSEIF changes_failed IS NOT INITIAL.
        APPEND VALUE #( %tky = key-%tky ) TO failed-Request.
        APPEND LINES OF details-Account TO reported-Account.
        APPEND LINES OF details-Request TO reported-Request.
        APPEND VALUE #( %tky = key-%tky %msg = new_message_with_text(
          severity = if_abap_behv_message=>severity-error text = 'Save failed. Roll back and refresh' ) ) TO reported-Request.
      ELSE.
        READ ENTITIES OF zi_slaccount IN LOCAL MODE
          ENTITY Request ALL FIELDS WITH VALUE #( ( %tky = key-%tky ) ) RESULT DATA(saved).
        APPEND VALUE #( %tky = key-%tky %param = saved[ 1 ] ) TO result.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

