CLASS zcl_sl_notify DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.
CLASS zcl_sl_notify IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    "Private test tenant only. Empty addresses produce a dry run.
    CONSTANTS employee TYPE zsl_account-employee VALUE 'DEMO_EMP'.
    CONSTANTS manager TYPE zsl_account-manager VALUE 'DEMO_MGR'.
    CONSTANTS emp_inbox TYPE string VALUE ''.
    CONSTANTS mgr_inbox TYPE string VALUE ''.
    CONSTANTS sender TYPE string VALUE ''.
    SELECT FROM zi_slaudit FIELDS RequestId, EventType, Employee, Manager
      ORDER BY EventTime INTO TABLE @DATA(events).
    LOOP AT events INTO DATA(item).
      DATA(recipient) = COND string( WHEN item-EventType = 'SUBMITTED'
                                    THEN mgr_inbox ELSE emp_inbox ).
      DATA(body) = |Leave request { item-RequestId }: { item-EventType }. Open LeaveFlow for details.|.
      IF recipient IS INITIAL OR sender IS INITIAL OR item-Employee <> employee OR
         item-Manager <> manager OR employee = manager.
        out->write( |Preview only - { body }| ).
        CONTINUE.
      ENDIF.
      TRY.
          DATA(mail) = cl_bcs_mail_message=>create_instance( ).
          mail->set_sender( sender ).
          mail->add_recipient( recipient ).
          mail->set_subject( 'LeaveFlow update' ).
          mail->set_main( cl_bcs_mail_textpart=>create_instance(
            iv_content = body iv_content_type = 'text/plain' ) ).
          GET TIME STAMP FIELD DATA(stamp).
          DATA(receipt) = VALUE zsl_queue( requestid = item-RequestId
            eventtype = item-EventType queuedat = stamp ).
          INSERT zsl_queue FROM @receipt.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.
          mail->send_async( ).
          COMMIT WORK.
          out->write( 'Queued. Check Monitoring Email Transmissions.' ).
        CATCH cx_bcs_mail INTO DATA(problem).
          ROLLBACK WORK.
          out->write( problem->get_text( ) ).
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
