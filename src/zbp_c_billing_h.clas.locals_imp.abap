CLASS lhc_zr_billing_h DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zr_billing_h RESULT result.
*       METHODS get_instance_features FOR INSTANCE AUTHORIZATION
*      IMPORTING keys REQUEST requested_authorizations FOR zr_billing_h RESULT result.

    METHODS cancel_eway FOR MODIFY
      IMPORTING keys FOR ACTION zr_billing_h~cancel_eway RESULT result.

    METHODS cancel_irn FOR MODIFY
      IMPORTING keys FOR ACTION zr_billing_h~cancel_irn RESULT result.

    METHODS generate_eway FOR MODIFY
      IMPORTING keys FOR ACTION zr_billing_h~generate_eway RESULT result.

    METHODS generate_irn FOR MODIFY
      IMPORTING keys FOR ACTION zr_billing_h~generate_irn RESULT result.

ENDCLASS.

CLASS lhc_zr_billing_h IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD cancel_eway.

    DATA : ls_error TYPE ty_response.
    DATA: BEGIN OF ls_msg_split,
            v1 TYPE c LENGTH 50,
            v2 TYPE c LENGTH 50,
            v3 TYPE c LENGTH 50,
            v4 TYPE c LENGTH 50,
          END OF ls_msg_split.

*    DATA lt_create  TYPE TABLE FOR create zc_billing_h.
    DATA lt_update TYPE TABLE FOR UPDATE zc_billing_h.

    "reading entity to check irn genereted or not
    READ ENTITIES OF zr_billing_h
        IN LOCAL MODE
        ENTITY zr_billing_h
        FIELDS ( billingdoc  irn irnstatus ewaybillno ewaystatus gst
          createdby createdon )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_data).

    DATA(lv_reason) = keys[ 1 ]-%param-cancel_reason.

    IF line_exists( lt_data[ 1 ] ).
      DATA(ls_val) = lt_data[ 1 ].
    ENDIF.

    IF ls_val-ewaybillno IS NOT INITIAL AND lv_reason IS NOT INITIAL.

      LOOP AT lt_data INTO DATA(ls_key) WHERE irn IS NOT INITIAL.
        "generate token
        zcl_irn_eway=>token(
          RECEIVING
            rv_response = DATA(ls_token) ).

        IF ls_token-messege = 'S'.
          zcl_irn_eway=>cancel_eway(
            EXPORTING
              im_token    = ls_token-value
              im_gst      = ls_key-gst
              im_remark   = lv_reason
              im_eway_no  = ls_key-ewaybillno
            IMPORTING
              rv_response = DATA(ls_response) ).

          IF ls_response-messege = 'S'.

            "Collecting response into table
            APPEND VALUE #(
*                %cid        = |CID{ sy-tabix }|
                billingdocument = ls_key-billingdocument
                billingdoc  = ls_key-billingdocument
                ewaystatus  = 'CANCELLED'
                cac_ew_rea  = lv_reason
                createdby   = sy-uname
                createdon   = sy-datum ) TO lt_update. "lt_create.

            "Creating entry into database table
            MODIFY ENTITY zc_billing_h
            UPDATE FIELDS ( billingdocument billingdoc ewaystatus cac_ew_rea createdby createdon )
            WITH lt_update
            MAPPED DATA(ls_mapped)
            FAILED DATA(ls_failed)
            REPORTED DATA(ls_report).

            "Success Message
            APPEND VALUE #(
                      %tky  = ls_key-%tky
                      %msg  = new_message(
                      id    = 'Eway'
                     number = '1'
                   severity = if_abap_behv_message=>severity-information
                     v1     = | Doc.No { ls_key-billingdocument ALPHA = OUT }: |
                     v2     = 'EwayBill Cancelled !'  )
            ) TO reported-zr_billing_h.

          ELSE.

            /ui2/cl_json=>deserialize(
           EXPORTING
             json        = ls_response-value
             pretty_name = /ui2/cl_json=>pretty_mode-camel_case
           CHANGING
             data        = ls_error ).

            ls_msg_split = ls_error-error-error_description.

            "Eror message
            APPEND VALUE #(
                  %tky = ls_key-%tky
            ) TO failed-zr_billing_h.

            APPEND VALUE #(
                    %tky = ls_key-%tky
                    %msg = new_message(
                             id       = 'Eway'
                             number   = '2'
                             severity = if_abap_behv_message=>severity-error
                             v1       = ls_msg_split-v1
                             v2       = ls_msg_split-v2
                             v3       = ls_msg_split-v3
                             v4       = ls_msg_split-v4  )
                  ) TO reported-zr_billing_h.

          ENDIF.

        ENDIF.

      ENDLOOP.
    ELSE.

      "Eror message
      APPEND VALUE #(
            %tky = ls_key-%tky
      ) TO failed-zr_billing_h.

      APPEND VALUE #(
              %tky = ls_key-%tky
              %msg = new_message(
                       id       = 'IRN'
                       number   = '2'
                       severity = if_abap_behv_message=>severity-error
                       v1       = COND #( WHEN ls_val-ewaybillno IS INITIAL THEN 'The EwayBill has not been generated yet!'
                                          WHEN lv_reason IS INITIAL THEN 'Kindly Fill Reason!' ) )
            ) TO reported-zr_billing_h.

    ENDIF.

  ENDMETHOD.

  METHOD cancel_irn.

    DATA : ls_error TYPE ty_status.
    DATA: BEGIN OF ls_msg_split,
            v1 TYPE c LENGTH 50,
            v2 TYPE c LENGTH 50,
            v3 TYPE c LENGTH 50,
            v4 TYPE c LENGTH 50,
          END OF ls_msg_split.

*    DATA lt_create  TYPE TABLE FOR create zc_billing_h.
    DATA lt_update TYPE TABLE FOR UPDATE zc_billing_h.

    "reading entity to check irn genereted or not
    READ ENTITIES OF zr_billing_h
        IN LOCAL MODE
        ENTITY zr_billing_h
        FIELDS ( billingdoc  irn irnstatus ewaybillno ewaystatus gst
          createdby createdon )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_data).

    DATA(lv_reason) = keys[ 1 ]-%param-cancel_reason.

    IF line_exists( lt_data[ 1 ] ).
      DATA(ls_val) = lt_data[ 1 ].
    ENDIF.

    IF ls_val-irn IS NOT INITIAL AND lv_reason IS NOT INITIAL.

      LOOP AT lt_data INTO DATA(ls_key) WHERE irn IS NOT INITIAL.
        "generate token
        zcl_irn_eway=>token(
          RECEIVING
            rv_response = DATA(ls_token) ).

        IF ls_token-messege = 'S'.
          zcl_irn_eway=>cancel_irn(
            EXPORTING
              im_token    = ls_token-value
              im_gst      = ls_key-gst
              im_remark   = lv_reason
              im_irn_no   = ls_key-irn
          IMPORTING
            rv_response = DATA(ls_response)
          ).

          IF ls_response-messege = 'S'.

            "Collecting response into table
            APPEND VALUE #(
*                %cid        = |CID{ sy-tabix }|
                billingdocument = ls_key-billingdocument
                billingdoc  = ls_key-billingdocument
                irnstatus  = 'CANCELLED'
                cac_irn_rea = lv_reason
                createdby   = sy-uname
                createdon   = sy-datum ) TO lt_update. "lt_create.

            "Creating entry into database table
            MODIFY ENTITY zc_billing_h
            UPDATE FIELDS ( billingdocument billingdoc irnstatus cac_irn_rea createdby createdon )
            WITH lt_update
            MAPPED DATA(ls_mapped)
            FAILED DATA(ls_failed)
            REPORTED DATA(ls_report).

            "Success Message
            APPEND VALUE #(
                      %tky  = ls_key-%tky
                      %msg  = new_message(
                      id    = 'Eway'
                     number = '1'
                   severity = if_abap_behv_message=>severity-information
                     v1     = | Doc.No { ls_key-billingdocument ALPHA = OUT }: |
                     v2     = 'IRN Cancelled !'  )
            ) TO reported-zr_billing_h.

          ELSE.

            /ui2/cl_json=>deserialize(
           EXPORTING
             json        = ls_response-value
             pretty_name = /ui2/cl_json=>pretty_mode-none
           CHANGING
             data        = ls_error ).

            ls_msg_split = ls_error-error[ 1 ]-error_desc.

            "Eror message
            APPEND VALUE #(
                  %tky = ls_key-%tky
            ) TO failed-zr_billing_h.

            APPEND VALUE #(
                    %tky = ls_key-%tky
                    %msg = new_message(
                             id       = 'IRN'
                             number   = '2'
                             severity = if_abap_behv_message=>severity-error
                             v1       = ls_msg_split-v1
                             v2       = ls_msg_split-v2
                             v3       = ls_msg_split-v3
                             v4       = ls_msg_split-v4  )
                  ) TO reported-zr_billing_h.

          ENDIF.

        ENDIF.

      ENDLOOP.
    ELSE.

      "Eror message
      APPEND VALUE #(
            %tky = ls_key-%tky
      ) TO failed-zr_billing_h.

      APPEND VALUE #(
              %tky = ls_key-%tky
              %msg = new_message(
                       id       = 'IRN'
                       number   = '2'
                       severity = if_abap_behv_message=>severity-error
                       v1       = COND #( WHEN ls_val-irn IS INITIAL THEN 'IRN has not been generated yet!'
                                          WHEN lv_reason IS INITIAL THEN 'Kindly Fill Reason!' ) )
            ) TO reported-zr_billing_h.

    ENDIF.

  ENDMETHOD.

  METHOD generate_eway.

    DATA: BEGIN OF ls_msg_split,
            v1 TYPE c LENGTH 50,
            v2 TYPE c LENGTH 50,
            v3 TYPE c LENGTH 50,
            v4 TYPE c LENGTH 50,
          END OF ls_msg_split.

    DATA lt_update TYPE TABLE FOR UPDATE zc_billing_h.

    DATA : ls_eway_resp TYPE ty_roots.

    "reading entity to check irn genereted or not
    READ ENTITIES OF zr_billing_h
        IN LOCAL MODE
        ENTITY zr_billing_h
        FIELDS ( billingdoc irn ewaybillno irnstatus ewaystatus createdby createdon
         vehicleno gst signedinv signedqr  attachment )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_data).

    IF line_exists( lt_data[ 1 ] ).
      DATA(ls_val) = lt_data[ 1 ].
    ENDIF.

    IF keys[ 1 ]-%param-trname IS NOT INITIAL. "AND
*       keys[ 1 ]-%param-trid IS NOT INITIAL AND
*       keys[ 1 ]-%param-approxdist IS NOT INITIAL AND
*       keys[ 1 ]-%param-portcode IS NOT INITIAL AND
*       keys[ 1 ]-%param-trmode IS NOT INITIAL AND
*       keys[ 1 ]-%param-trdocno IS NOT INITIAL AND
*       keys[ 1 ]-%param-trdocdate IS NOT INITIAL AND
*       keys[ 1 ]-%param-vehicletype IS NOT INITIAL AND
*       keys[ 1 ]-%param-vehicleno IS NOT INITIAL.

      IF ls_val-irn IS NOT INITIAL.

        LOOP AT lt_data INTO DATA(ls_key) WHERE irn IS NOT INITIAL.

          "generate token
          zcl_irn_eway=>token(
            RECEIVING
              rv_response = DATA(ls_token) ).
          IF ls_token-messege = 'S'.

            "generate eWAY
            zcl_irn_eway=>eway_bill(
              EXPORTING
                im_token       = ls_token-value
                im_doc         = ls_key-billingdocument
                im_trname      = keys[ 1 ]-%param-trname
                im_portcode    = COND #( WHEN line_exists( keys[ 1 ]  ) THEN keys[ 1 ]-%param-portcode ELSE '' )
                im_trmode      = keys[ 1 ]-%param-trmode
                im_trdocno     = COND #( WHEN line_exists( keys[ 1 ]  ) THEN keys[ 1 ]-%param-trdocno ELSE '' )
                im_trdocdate   = keys[ 1 ]-%param-trdocdate
                im_vehicletype = keys[ 1 ]-%param-vehicletype
                im_vehicle     = keys[ 1 ]-%param-vehicleno
              IMPORTING
                rv_response =  DATA(ls_eway_api_resp)
                ex_gst      = DATA(lv_gst)  ).

            IF ls_eway_api_resp-messege = 'S'.

              /ui2/cl_json=>deserialize(
             EXPORTING
               json        = ls_eway_api_resp-value
               pretty_name = /ui2/cl_json=>pretty_mode-none
             CHANGING
               data        = ls_eway_resp ).

              zcl_irn_eway=>download_pdf(
                EXPORTING
                 im_token    = ls_token-value
                 im_doc      = ls_key-billingdocument
                 im_gst      = lv_gst  "ls_key-gst
                 im_eway     = ls_eway_resp-data-ewb-data-eway_bill_no
                RECEIVING
                  re_response = DATA(ls_response) ).

              DATA(lv_pdf_binary) = CONV xstring( ls_response-value ).

              "Collecting response into table
              APPEND VALUE #(
*                %cid        = |CID{ sy-tabix }|
                  billingdocument = ls_key-billingdocument
                  billingdoc  = ls_key-billingdocument
                  ewaybillno  = COND #( WHEN ls_eway_api_resp-messege = 'S'
                                        THEN ls_eway_resp-data-ewb-data-eway_bill_no  )
                  vehicleno   =   keys[ 1 ]-%param-vehicleno
                  ewaystatus  = COND #( WHEN ls_eway_api_resp-messege = 'S'
                                        THEN 'SUCCESS'
                                        WHEN ls_eway_api_resp-messege = 'E'
                                        THEN 'FAILED' )  "ls_resp_irn-value )
                  gst         = lv_gst
                  createdby   = sy-uname
                  createdon   = sy-datum
                  signedinv   = ls_key-signedinv
                  signedqr    = ls_key-signedqr
                  attachment  = ls_response-value
                  ) TO lt_update. "lt_create.

              "Creating entry into database table
              MODIFY ENTITY zc_billing_h
              UPDATE FIELDS ( billingdocument billingdoc ewaybillno ewaystatus gst
                              createdby createdon vehicleno attachment )
              WITH lt_update
              MAPPED DATA(ls_mapped)
              FAILED DATA(ls_failed)
              REPORTED DATA(ls_report).

              "Success Message
              APPEND VALUE #(
                        %tky  = ls_key-%tky
                        %msg  = new_message(
                        id    = 'Eway'
                       number = '1'
                     severity = if_abap_behv_message=>severity-information
                       v1     = | Doc.No { ls_key-billingdocument ALPHA = OUT }: |
                       v2     = ls_eway_resp-data-ewb-data-eway_bill_no   )
              ) TO reported-zr_billing_h.

            ELSE.

              DATA: ls_error TYPE ty_root1.
              /ui2/cl_json=>deserialize(
                 EXPORTING
                   json        = ls_eway_api_resp-value
                   pretty_name = /ui2/cl_json=>pretty_mode-none
                 CHANGING
                   data        = ls_error ).

              IF line_exists( ls_error-data-irn-error[ 1 ] ).
                ls_msg_split = ls_error-data-irn-error[ 1 ]-error_desc.
              ELSEIF line_exists( ls_error-error[ 1 ] ) .
                ls_msg_split = ls_error-error[ 1 ]-error_desc.
              ELSE.
                ls_msg_split = ls_eway_api_resp-value.
              ENDIF.

              "Eror message
              APPEND VALUE #(
                    %tky = ls_key-%tky
              ) TO failed-zr_billing_h.

              APPEND VALUE #(
                      %tky = ls_key-%tky
                      %msg = new_message(
                               id       = 'IRN'
                               number   = '2'
                               severity = if_abap_behv_message=>severity-error
                               v1       = ls_msg_split-v1
                               v2       = ls_msg_split-v2
                               v3       = ls_msg_split-v3
                               v4       = ls_msg_split-v4  )
                    ) TO reported-zr_billing_h.

            ENDIF.

          ENDIF.

        ENDLOOP.

      ELSE.

        "Eror message
        APPEND VALUE #(
              %tky = ls_key-%tky
        ) TO failed-zr_billing_h.

        APPEND VALUE #(
                %tky = ls_key-%tky
                %msg = new_message(
                         id       = 'IRN'
                         number   = '2'
                         severity = if_abap_behv_message=>severity-error
                         v1       = 'Kindly Generate IRN first!' )
              ) TO reported-zr_billing_h.

      ENDIF.

    ELSE.

      "Eror message
      APPEND VALUE #(
            %tky = ls_key-%tky
      ) TO failed-zr_billing_h.
      DATA lv_field TYPE string.
      APPEND VALUE #(
              %tky = ls_key-%tky
              %msg = new_message(
                       id       = 'Eway'
                       number   = '2'
                       severity = if_abap_behv_message=>severity-error
                       v1       = COND #(
                                          WHEN keys[ 1 ]-%param-trname IS INITIAL
                                          THEN 'Transporter name is mandatory!' ) )
*                                          WHEN keys[ 1 ]-%param-trid IS INITIAL
*                                          THEN 'Transporter ID is mandatory!'
*                                           WHEN keys[ 1 ]-%param-approxdist IS INITIAL
*                                          THEN 'Approx Distance is mandatory!'
*                                           WHEN keys[ 1 ]-%param-portcode IS INITIAL
*                                          THEN 'Port Code is mandatory!'
*                                           WHEN keys[ 1 ]-%param-trmode IS INITIAL
*                                          THEN 'Transport Mode is mandatory!'
*                                           WHEN keys[ 1 ]-%param-trdocno IS INITIAL
*                                          THEN 'Transpoter Doc. No. is mandatory!'
*                                           WHEN keys[ 1 ]-%param-trdocdate IS INITIAL
*                                          THEN 'Tran. Doc. Date is mandatory!'
*                                           WHEN keys[ 1 ]-%param-vehicletype IS INITIAL
*                                          THEN 'Vehicle Type is mandatory!'
*                                           WHEN keys[ 1 ]-%param-vehicleno IS INITIAL
*                                          THEN 'For Eway Bill Vehicle is mandatory!' )  )
                                  ) TO reported-zr_billing_h.

    ENDIF.

  ENDMETHOD.

  METHOD generate_irn.

    DATA: BEGIN OF ls_msg_split,
            v1 TYPE c LENGTH 50,
            v2 TYPE c LENGTH 50,
            v3 TYPE c LENGTH 50,
            v4 TYPE c LENGTH 50,
          END OF ls_msg_split.

    DATA lt_create  TYPE TABLE FOR CREATE zc_billing_h.
    DATA lt_update TYPE TABLE FOR UPDATE zc_billing_h.

    DATA : ls_irn_resp TYPE ty_roots.

    "reading entity
    READ ENTITIES OF zr_billing_h
        IN LOCAL MODE
        ENTITY zr_billing_h
        FIELDS ( billingdoc  irn irnstatus ewaybillno ewaystatus
          createdby createdon )
        WITH CORRESPONDING #( keys )
        RESULT DATA(lt_data).

    LOOP AT lt_data INTO DATA(ls_key). " WHERE irn IS INITIAL.

      "generate token
      zcl_irn_eway=>token(
        RECEIVING
          rv_response = DATA(ls_token) ).
      IF ls_token-messege = 'S'.

        "generate IRN
        zcl_irn_eway=>irn(
          EXPORTING
            im_token    = ls_token-value
            im_doc      = ls_key-billingdocument
            IMPORTING
              rv_response = DATA(ls_irn_api_resp)
              ex_gst      = DATA(lv_gst)   ).

        IF ls_irn_api_resp-messege = 'S'.

          /ui2/cl_json=>deserialize(
         EXPORTING
           json        = ls_irn_api_resp-value
           pretty_name = /ui2/cl_json=>pretty_mode-none
         CHANGING
           data        = ls_irn_resp ).

          zcl_irn_eway=>download_irn_pdf(
            EXPORTING
              im_token    = ls_token-value
              im_doc      = ls_key-billingdocument
              im_gst      = lv_gst
              im_irn      = ls_irn_resp-data-irn-data-irn
            RECEIVING
              re_response = DATA(ls_response)  ).

          SELECT SINGLE * FROM zirn_eway_data
              WHERE billing_doc = @ls_key-billingdocument
              INTO @DATA(ls_zc_billing_h).

          IF sy-subrc IS NOT INITIAL.

            "Collecting response into table
            APPEND VALUE #(
                %cid        = |CID{ sy-tabix }|
                billingdocument = ls_key-billingdocument
                billingdoc  = ls_key-billingdocument
                irn         = COND #( WHEN ls_irn_api_resp-messege = 'S'
                                      THEN ls_irn_resp-data-irn-data-irn  )
                irnstatus   = COND #( WHEN ls_irn_api_resp-messege = 'S'
                                      THEN 'SUCCESS'
                                      WHEN ls_irn_api_resp-messege = 'E'
                                      THEN 'FAILED' )  "ls_resp_irn-value )
                gst = lv_gst
                createdby   = sy-uname
                createdon   = sy-datum
                signedinv   = ls_irn_resp-data-irn-data-signed_invoice
                signedqr    = ls_irn_resp-data-irn-data-signed_qrcode
                pdf_irn     = ls_response-value
                ) TO lt_create.

            "Creating entry into database table
            MODIFY ENTITY zc_billing_h
            CREATE FIELDS ( billingdoc  irn irnstatus ewaybillno ewaystatus  gst createdby createdon signedinv signedqr pdf_irn )
            WITH lt_create
            MAPPED DATA(ls_mapped)
            FAILED DATA(ls_failed)
            REPORTED DATA(ls_report) .

          ELSE.

            APPEND VALUE #(
*               %cid        = |CID{ sy-tabix }|
               billingdocument = ls_key-billingdocument
               billingdoc  = ls_key-billingdocument
               irn         = COND #( WHEN ls_irn_api_resp-messege = 'S'
                                     THEN ls_irn_resp-data-irn-data-irn  )
               irnstatus   = COND #( WHEN ls_irn_api_resp-messege = 'S'
                                     THEN 'SUCCESS'
                                     WHEN ls_irn_api_resp-messege = 'E'
                                     THEN 'FAILED' )  "ls_resp_irn-value )
               gst = lv_gst
               createdby   = sy-uname
               createdon   = sy-datum
               signedinv   = ls_irn_resp-data-irn-data-signed_invoice
               signedqr    = ls_irn_resp-data-irn-data-signed_qrcode
               ) TO lt_update.

            "Creating entry into database table
            MODIFY ENTITY zc_billing_h
            UPDATE FIELDS ( billingdoc  irn irnstatus ewaybillno ewaystatus  gst createdby createdon signedinv signedqr )
            WITH lt_update
            MAPPED ls_mapped
            FAILED ls_failed
            REPORTED ls_report.

          ENDIF.
          "Success Message
          APPEND VALUE #(
                    %tky  = ls_key-%tky
                    %msg  = new_message(
                    id    = 'IRN'
                   number = '1'
                 severity = if_abap_behv_message=>severity-information
                   v1     = | Doc.No { ls_key-billingdocument ALPHA = OUT }: |
                   v2     = ls_irn_resp-data-irn-data-irn  )
          ) TO reported-zr_billing_h.

        ELSE.

          DATA: ls_error TYPE ty_root1.
          /ui2/cl_json=>deserialize(
             EXPORTING
               json        = ls_irn_api_resp-value
               pretty_name = /ui2/cl_json=>pretty_mode-none
             CHANGING
               data        = ls_error ).

          IF line_exists( ls_error-data-irn-error[ 1 ] ).
            ls_msg_split = ls_error-data-irn-error[ 1 ]-error_desc.
          ELSEIF line_exists( ls_error-error[ 1 ] ) .
            ls_msg_split = ls_error-error[ 1 ]-error_desc.
          ELSE.
            ls_msg_split =  ls_irn_api_resp-value.
          ENDIF.

          "Eror message
          APPEND VALUE #(
                %tky = ls_key-%tky
          ) TO failed-zr_billing_h.

          APPEND VALUE #(
                  %tky = ls_key-%tky
                  %msg = new_message(
                           id       = 'IRN'
                           number   = '2'
                           severity = if_abap_behv_message=>severity-error
                           v1       = ls_msg_split-v1
                           v2       = ls_msg_split-v2
                           v3       = ls_msg_split-v3
                           v4       = ls_msg_split-v4  )
                ) TO reported-zr_billing_h.
        ENDIF.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
