CLASS zcl_irn_eway DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "Return structure
    TYPES : BEGIN OF ty_return,
              value   TYPE string,
              messege TYPE string,
            END OF ty_return.

    TYPES : BEGIN OF ty_pdf,
              value   TYPE xstring,
              messege TYPE string,
            END OF ty_pdf.

    TYPES : tt_item TYPE TABLE OF i_billingdocumentitembasic.

    CLASS-METHODS:
      eway_bill
        IMPORTING VALUE(im_token)       TYPE string
                  VALUE(im_doc)         TYPE i_billingdocumentbasic-billingdocument
                  VALUE(im_trname)      TYPE zi_input_field-trname
                  VALUE(im_portcode)    TYPE zi_input_field-portcode OPTIONAL
                  VALUE(im_trmode)      TYPE zi_input_field-trmode
                  VALUE(im_trdocno)     TYPE zi_input_field-trdocno OPTIONAL
                  VALUE(im_trdocdate)   TYPE zi_input_field-trdocdate
                  VALUE(im_vehicletype) TYPE zi_input_field-vehicletype
                  VALUE(im_vehicle)     TYPE zi_input_field-vehicleno
        EXPORTING VALUE(rv_response)    TYPE ty_return
                  VALUE(ex_gst)         TYPE i_businesspartnertaxnumber-bptaxnumber,

      legacy_eway_bill
        IMPORTING VALUE(im_token)       TYPE string
                  VALUE(im_doc)         TYPE i_billingdocumentbasic-billingdocument
                  VALUE(im_trname)      TYPE zi_input_field-trname
                  VALUE(im_portcode)    TYPE zi_input_field-portcode OPTIONAL
                  VALUE(im_trmode)      TYPE zi_input_field-trmode
                  VALUE(im_trdocno)     TYPE zi_input_field-trdocno OPTIONAL
                  VALUE(im_trdocdate)   TYPE zi_input_field-trdocdate
                  VALUE(im_vehicletype) TYPE zi_input_field-vehicletype
                  VALUE(im_vehicle)     TYPE zi_input_field-vehicleno
        EXPORTING VALUE(rv_response)    TYPE ty_return
                  VALUE(ex_gst)         TYPE i_businesspartnertaxnumber-bptaxnumber,

      irn
        IMPORTING VALUE(im_token)    TYPE string
                  VALUE(im_doc)      TYPE i_billingdocumentbasic-billingdocument
        EXPORTING VALUE(rv_response) TYPE ty_return
                  VALUE(ex_gst)      TYPE i_businesspartnertaxnumber-bptaxnumber,

      cancel_eway
        IMPORTING VALUE(im_token)    TYPE string
                  VALUE(im_gst)      TYPE bptaxnum "i_businesspartnertaxnumber-bptaxnumber
                  VALUE(im_remark)   TYPE string
                  VALUE(im_eway_no)  TYPE zirn_eway_data-eway_bill_no
        EXPORTING VALUE(rv_response) TYPE ty_return,

      cancel_irn
        IMPORTING VALUE(im_token)    TYPE string
                  VALUE(im_gst)      TYPE bptaxnum "i_businesspartnertaxnumber-bptaxnumber
                  VALUE(im_remark)   TYPE string
                  VALUE(im_irn_no)   TYPE zirn_eway_data-irn
        EXPORTING VALUE(rv_response) TYPE ty_return,

      token
        RETURNING VALUE(rv_response) TYPE ty_return,

      download_pdf
        IMPORTING VALUE(im_token)    TYPE string
                  VALUE(im_doc)      TYPE i_billingdocumentbasic-billingdocument
                  VALUE(im_gst)      TYPE i_businesspartnertaxnumber-bptaxnumber
                  VALUE(im_eway)     TYPE string "char20
        RETURNING VALUE(re_response) TYPE ty_pdf,

      download_irn_pdf
        IMPORTING VALUE(im_token)    TYPE string
                  VALUE(im_doc)      TYPE i_billingdocumentbasic-billingdocument
                  VALUE(im_gst)      TYPE i_businesspartnertaxnumber-bptaxnumber
                  VALUE(im_irn)      TYPE string "char20
        RETURNING VALUE(re_response) TYPE ty_pdf.



  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_irn_eway IMPLEMENTATION.


  METHOD eway_bill.

    DATA: gs_root     TYPE ty_root,
          gs_einvoice TYPE ty_einvoices,
          gs_item     TYPE ty_itemdtls,
          lv_response TYPE string.
*    DATA lv_tr_name TYPE c LENGTH 50 .

    "APi data
    SELECT SINGLE * FROM zr_eiapi_url
      WHERE type = 'EWAY BILL'
      INTO @DATA(ls_eway_api).

    "Billing Header data
    SELECT SINGLE
    * FROM i_billingdocumentbasic AS a
    LEFT OUTER JOIN i_customer  AS b
    ON a~soldtoparty = b~customer
    WHERE billingdocument = @im_doc
    INTO @DATA(ls_header).

    "Line Item,Plant and HSN Data
    SELECT
    * FROM i_billingdocumentitem AS a
    LEFT OUTER JOIN i_productplantbasic AS b
    ON a~plant = b~plant
    AND a~product = b~product
    WHERE a~billingdocument = @im_doc
    INTO TABLE @DATA(lt_item).

    "Tax data
    SELECT
    * FROM i_billingdocitemprcgelmntbasic
    WHERE billingdocument = @im_doc
    AND conditiontype IN ( 'JOCG', 'JOSG', 'JOIG', 'JOUG','JTC1' )
    INTO TABLE @DATA(lt_tax).

*    lv_tr_name = im_trname.
*    CONDENSE im_trname NO-GAPS.

    SELECT SINGLE * FROM ztrans_data_t
    WHERE tr_name = @im_trname
    INTO @DATA(ls_transport).

    "-------------------------
    "Header fields    " demo gst : '33AACCK0893N1Z9'
    "-------------------------

    "Reading single plant
    IF line_exists( lt_item[ 1 ] ).
      DATA(ls_plant) = lt_item[ 1 ].

      SELECT SINGLE * FROM i_plant
      WHERE plant = @ls_plant-b-plant
      INTO @DATA(ls_plant_data).

      cl_address_format=>get_instance( )->printform_postal_addr(
        EXPORTING
          iv_address_number            = ls_plant_data-addressid
        IMPORTING
          ev_formatted_to_one_line     = DATA(ls_line)
          et_formatted_all_lines       = DATA(lt_lines)   ).

    ENDIF.

    gs_einvoice-system_cd   = ''.
    gs_einvoice-branch_cd   = ''.
    gs_einvoice-vertical_cd = ''.
    gs_einvoice-irnreq      = 'N'.

    "-------------------------
    "Transaction details
    "-------------------------
    gs_einvoice-trandtl-trancatg        = 'B2B'.
    gs_einvoice-trandtl-reversecharge   = 'N'.
    gs_einvoice-trandtl-transactionmode = 'REG'.
    gs_einvoice-trandtl-igstonintra     = 'N'.

    "-------------------------
    "Document details
    "-------------------------

    DATA lv_doc TYPE string.
    lv_doc = | { im_doc ALPHA = OUT }| .
    CONDENSE lv_doc NO-GAPS.

    gs_einvoice-docdtl-document_type = 'INV'.
    gs_einvoice-docdtl-docno         =  lv_doc.  "'21000115'.
    gs_einvoice-docdtl-docdt         = |{ ls_header-a-creationdate+6(2) }-{ ls_header-a-creationdate+4(2) }-{ ls_header-a-creationdate+0(4) }|. "'10-03-2026'.

    "-------------------------
    "Supplier details
    "-------------------------

    SELECT SINGLE * FROM zr_statecode_t
     WHERE plant = @ls_plant-b-plant
     INTO @DATA(ls_plant_gst).

    gs_einvoice-supplierdtl-supplier_gstin = ls_plant_gst-gst. "gs_einvoice-self_gstin. "'33AACCK0893N1Z9'
    CONDENSE gs_einvoice-supplierdtl-supplier_gstin NO-GAPS.
    ex_gst = gs_einvoice-self_gstin = gs_einvoice-supplierdtl-supplier_gstin .
    gs_einvoice-supplierdtl-supplier_lglnm = ls_plant_data-plantname. "'K P R MILL LIMITED'.
    gs_einvoice-supplierdtl-supplier_bno   = COND #( WHEN line_exists( lt_lines[ 1 ] ) THEN lt_lines[ 1 ] ).
    gs_einvoice-supplierdtl-supplier_bnm   = COND #( WHEN line_exists( lt_lines[ 2 ] ) THEN lt_lines[ 2 ] ELSE lt_lines[ 1 ] ). "ls_line. "'No 9, Gokul Buildings , A.K.S.Nagar Thadagam Road,'.
    gs_einvoice-supplierdtl-supplier_flno  = COND #( WHEN line_exists( lt_lines[ 3 ] ) THEN lt_lines[ 3 ] ELSE lt_lines[ 1 ] ).
    gs_einvoice-supplierdtl-supplier_loc   = COND #( WHEN line_exists( lt_lines[ 4 ] ) THEN lt_lines[ 4 ] ELSE lt_lines[ 1 ] )..  "'
    gs_einvoice-supplierdtl-supplier_pin   = ls_plant_gst-postal. "lt_lines[ 4 ]. "'641407'.
    gs_einvoice-supplierdtl-supplier_state = ls_plant_gst-statecode. "'33'.
    CONDENSE gs_einvoice-supplierdtl-supplier_state NO-GAPS.

    "-------------------------
    "Buyer details
    "-------------------------

    SELECT SINGLE * FROM zr_statecode_t
            WHERE regio = @ls_header-b-region
            INTO @DATA(ls_plant_gst1).

    cl_address_format=>get_instance( )->printform_postal_addr(
           EXPORTING
             iv_address_number            = ls_header-b-addressid
           IMPORTING
             ev_formatted_to_one_line     = DATA(ls_line1)
             et_formatted_all_lines       = DATA(lt_lines1)   ).

    gs_einvoice-buyerdtl-buyer_gstin = ls_header-b-taxnumber3. "'33BWFPK8363L1Z4'.
    CONDENSE gs_einvoice-buyerdtl-buyer_gstin NO-GAPS.
    gs_einvoice-buyerdtl-buyer_lglnm = ls_header-b-customerfullname. "'ARUL KUMARAN TEXTILES'.
    gs_einvoice-buyerdtl-buyer_bno   = COND #( WHEN line_exists( lt_lines1[ 1 ] ) THEN lt_lines1[ 1 ] )... "'THERKKALA THOTTAM,,VAIKKALPALAYAM,SUBBARAYANPUDUR'.
    gs_einvoice-buyerdtl-buyer_bnm   = COND #( WHEN line_exists( lt_lines1[ 2 ] ) THEN lt_lines1[ 2 ] ELSE lt_lines1[ 1 ] ).
    gs_einvoice-buyerdtl-buyer_flno  = COND #( WHEN line_exists( lt_lines1[ 3 ] ) THEN lt_lines1[ 3 ] ELSE lt_lines1[ 1 ] ).
    gs_einvoice-buyerdtl-buyer_loc   = ls_header-b-cityname.  "'COIMBATORE'.
    gs_einvoice-buyerdtl-buyer_pin   = ls_header-b-postalcode. "'641668'.
    gs_einvoice-buyerdtl-buyer_state = ls_plant_gst1-statecode. "'33'.
    CONDENSE gs_einvoice-buyerdtl-buyer_state  NO-GAPS.
    gs_einvoice-buyerdtl-pos         = ls_plant_gst1-statecode. "'33'.
    CONDENSE gs_einvoice-buyerdtl-pos NO-GAPS.

    "-------------------------
    "Item details
    "-------------------------

    LOOP AT lt_item INTO DATA(ls_item).

      gs_item-prdnm        = ls_item-a-product.                  "'20SCOMBYARN_LOOSE'.
      gs_item-prddesc      = ls_item-a-billingdocumentitemtext.  "'20s Combed Yarn Loose'.
      gs_item-isservc      = 'N'.
      gs_item-hsncd        = ls_item-b-consumptiontaxctrlcode.   "'52010015'.
      gs_item-qty          = ls_item-a-billingquantity.          "'123.000'.
      gs_item-uqc          = ls_item-a-baseunit. "'KGS'.   "ls_item-a-billingquantityunit.      "'KGS'.
      gs_item-unitrate     = ls_item-a-netamount.               " '323.81'.
      gs_item-grossamt     = ls_item-a-netamount * ls_item-a-billingquantity.   "'39828.58'.
      gs_item-discount     = ''.
      gs_item-othchrg      = '0.00'.
      gs_item-assamt       = ls_item-a-netamount * ls_item-a-billingquantity.   "'39828.58'.
      gs_item-taxability   = 'TAX'.

      "JOCG: IN:CGST (Central Goods and Services Tax)
      "JOSG: IN:SGST (State Goods and Services Tax)
      IF lt_tax[] IS NOT INITIAL.
        IF lt_tax[ billingdocument     = ls_item-a-billingdocument
                   billingdocumentitem = ls_item-a-billingdocumentitem
                 ]-conditiontype = 'JOCG' OR

                 lt_tax[ billingdocument     = ls_item-a-billingdocument
                   billingdocumentitem = ls_item-a-billingdocumentitem
                 ]-conditiontype = 'JOSG' .

          gs_item-cgstrt       =  lt_tax[ billingdocument = ls_item-a-billingdocument
                                          billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionratevalue. "'2.50'.
          gs_item-cgstamt      =  lt_tax[ billingdocument = ls_item-a-billingdocument
                                          billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionamount. " '995.71'.
          gs_item-sgstrt       = gs_item-cgstrt .                  "'2.50'.
          gs_item-sgstamt      = gs_item-cgstamt.                  "'995.71'.

        ELSEIF  lt_tax[ billingdocument     = ls_item-a-billingdocument
                        billingdocumentitem = ls_item-a-billingdocumentitem
                      ]-conditiontype = 'JOIG'.

          gs_item-igstrt       = lt_tax[ billingdocument = ls_item-a-billingdocument
                                         billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionratevalue.      "'0.00'.
          gs_item-igstamt      = lt_tax[ billingdocument = ls_item-a-billingdocument
                                          billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionamount."'0.00'.

          DATA(lv_isigst) = 'X'.

        ENDIF.

        "TCS
        IF lt_tax[ billingdocument     = ls_item-a-billingdocument
                   billingdocumentitem = ls_item-a-billingdocumentitem
                 ]-conditiontype = 'JTC1'.

          gs_item-othchrg      = lt_tax[ billingdocument = ls_item-a-billingdocument
                                          billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionamount.
        ENDIF.

      ENDIF.

      gs_item-totitemval   = ls_item-a-netamount + ls_item-a-taxamount. "'41820.00'.
      gs_item-cessrt       = '0'.
      gs_item-cessamt      = '0.00'.
      gs_item-cessnonadval = ''.
      gs_item-statecessrt  = '0.00'.
      gs_item-statecessamt = '0.00'.
      APPEND gs_item TO gs_einvoice-itemdtls.
      CLEAR gs_item.

    ENDLOOP.

    "-------------------------
    "Value details
    "-------------------------
    "-------------------------
    "Value details
    "-------------------------
    gs_einvoice-valdtl-ttlassval   = ls_header-a-totalnetamount.     "'39828.58'.
    gs_einvoice-valdtl-cgstval     = COND #( WHEN lv_isigst IS INITIAL THEN ls_header-a-totaltaxamount / 2 )  .        "'995.71'.
    gs_einvoice-valdtl-sgstval     = COND #( WHEN lv_isigst IS INITIAL THEN ls_header-a-totaltaxamount / 2 ).          "'995.71'.
    gs_einvoice-valdtl-igstval     = COND #( WHEN lv_isigst IS NOT INITIAL THEN ls_header-a-totaltaxamount ).
    gs_einvoice-valdtl-cesval      = '0.00'.
    gs_einvoice-valdtl-stcesval    = '0.00'.
    gs_einvoice-valdtl-cesnonadval = '0.00'.
    gs_einvoice-valdtl-discval     = ''.
    gs_einvoice-valdtl-totinvval   = ls_header-a-totalnetamount + ls_header-a-totaltaxamount.     "'41820.01'.
    gs_einvoice-valdtl-othchrg     = '0.00'.

    "-------------------------
    "Eway bill details
    "-------------------------
    gs_einvoice-ewbdtl-ewayreq               = 'Y'.
    gs_einvoice-ewbdtl-subsupplytype         = '1'.
    gs_einvoice-ewbdtl-distance_of_transport = '100'.
    CONDENSE ls_transport-tr_gst NO-GAPS.
    gs_einvoice-ewbdtl-transporter_id        = ls_transport-tr_gst. "'05AAACB5985C1ZV'.

    gs_einvoice-ewbdtl-transporter_name = ls_transport-tr_name.

    IF im_trmode = 'Road'.
      gs_einvoice-ewbdtl-mode_of_transport     = '1'.
    ELSEIF im_trmode = 'Rail'.
      gs_einvoice-ewbdtl-mode_of_transport     = '2'.
    ELSEIF im_trmode = 'Air'.
      gs_einvoice-ewbdtl-mode_of_transport     = '3'.
    ELSEIF im_trmode = 'Ship'.
      gs_einvoice-ewbdtl-mode_of_transport     = '4'.
    ENDIF.

    gs_einvoice-ewbdtl-transport_doc_no      = im_trdocno. "lv_doc.
    gs_einvoice-ewbdtl-transporter_doc_date  = |{ im_trdocdate+6(2) }-{ im_trdocdate+4(2) }-{ im_trdocdate+0(4) }|. "'10-03-2026'.

    IF im_vehicletype = 'Regular'.
      gs_einvoice-ewbdtl-veh_type              = 'R'.
    ELSEIF im_vehicletype CS 'Over'.
      gs_einvoice-ewbdtl-veh_type              = 'O'.
    ENDIF.

    gs_einvoice-ewbdtl-veh_number            = im_vehicle.  "'MH12NP1234'.

    "-------------------------
    "Append invoice to root table
    "-------------------------
    APPEND gs_einvoice TO gs_root-einvoices.

    /ui2/cl_json=>serialize(
      EXPORTING
        data        = gs_root
        pretty_name = /ui2/cl_json=>pretty_mode-low_case
      RECEIVING
        r_json      = DATA(lv_payload)   ).

    TRY.

*        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = 'https://staging.tcsgsp.in/Tax-Tool-Core/services/auth/einvapi/geneinvandewaybill' ).
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = ls_eway_api-url ).

        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination(
                                          i_destination = lo_destination ).

        DATA(lo_request) = lo_http_client->get_http_request( ).

        " Set HTTP header
        lo_request->set_header_field(
            i_name  = 'Content-Type'
            i_value = 'application/json'  ).

        lo_request->set_header_field(
               i_name  = 'Authorization'
               i_value = |Bearer { im_token }| ).

        IF ls_eway_api-param1 IS NOT INITIAL.
          lo_request->set_header_field(
              i_name  = CONV string( ls_eway_api-param1 )     "'clientcode'
              i_value = CONV string( ls_eway_api-value1 ) ).  "'KPRMILL'     ).
        ENDIF.

        lo_request->set_header_field(
            i_name  = 'gstin'
            i_value = gs_einvoice-self_gstin ) . " '33AACCK0893N1Z9'  ).

        " Set request body
        lo_request->set_text( lv_payload ).

        " Execute POST request
        DATA(lo_response) = lo_http_client->execute(
                              i_method = if_web_http_client=>post ).

        lv_response = lo_response->get_text( ).
        IF lv_response CS 'error'.
          rv_response-value = lv_response.
          rv_response-messege = 'E'.
        ELSE.
          rv_response-value = lv_response.
          rv_response-messege = 'S'.
        ENDIF.

      CATCH cx_root INTO DATA(lx_exception).
        rv_response-value =  lx_exception->get_text( ) .
        rv_response-messege = 'E'.
    ENDTRY.

  ENDMETHOD.

  METHOD irn .

    DATA: gs_root     TYPE ty_root,
          gs_einvoice TYPE ty_einvoices,
          gs_item     TYPE ty_itemdtls,
          lv_response TYPE string.

    "APi data
    SELECT SINGLE * FROM zr_eiapi_url
      WHERE type = 'IRN'
      INTO @DATA(ls_irn_api).

    "Billing Header data
    SELECT SINGLE *
      FROM i_billingdocumentbasic AS a
      LEFT OUTER JOIN i_customer  AS b
      ON a~soldtoparty = b~customer
      WHERE billingdocument = @im_doc
      INTO @DATA(ls_header).

    "Line Item,Plant and HSN Data
    SELECT *
      FROM i_billingdocumentitem AS a
      LEFT OUTER JOIN i_productplantbasic AS b
      ON a~plant = b~plant
      AND a~product = b~product
      WHERE a~billingdocument = @im_doc
      INTO TABLE @DATA(lt_item).

    "Tax data
    SELECT *
       FROM i_billingdocitemprcgelmntbasic
       WHERE billingdocument = @im_doc
       AND conditiontype IN ( 'JOCG', 'JOSG', 'JOIG', 'JOUG', 'JTC1' )
       INTO TABLE @DATA(lt_tax).

    "Ship-to/Sold-to
    SELECT SINGLE *
       FROM i_billingdocitempartner AS a
       LEFT OUTER JOIN i_customer  AS b
       ON a~customer = b~customer
       WHERE billingdocument = @ls_header-a-billingdocument
       AND a~partnerfunction = 'WE'
       INTO @DATA(ls_sold_to).

    "-------------------------
    "Header fields    " demo gst : '33AACCK0893N1Z9'
    "-------------------------
    "Reading single plant

    IF line_exists( lt_item[ 1 ] ).
      DATA(ls_plant) = lt_item[ 1 ].

      SELECT SINGLE * FROM i_plant
        WHERE plant = @ls_plant-b-plant
        INTO @DATA(ls_plant_data).

      cl_address_format=>get_instance( )->printform_postal_addr(
        EXPORTING
          iv_address_number            = ls_plant_data-addressid
        IMPORTING
          ev_formatted_to_one_line     = DATA(ls_line)
          et_formatted_all_lines       = DATA(lt_lines)   ).
    ENDIF.

    gs_einvoice-system_cd   = ''.
    gs_einvoice-branch_cd   = ''.
    gs_einvoice-vertical_cd = ''.
    gs_einvoice-irnreq      = 'Y'.

    "-------------------------
    "Transaction details
    "-------------------------
    gs_einvoice-trandtl-trancatg        = 'B2B'.
    gs_einvoice-trandtl-reversecharge   = 'N'.
    gs_einvoice-trandtl-transactionmode = 'REG'.
    gs_einvoice-trandtl-igstonintra     = 'N'.

    "-------------------------
    "Document details
    "-------------------------

    DATA lv_doc TYPE string.
    lv_doc = | { im_doc ALPHA = OUT }| .
    CONDENSE lv_doc NO-GAPS.

    gs_einvoice-docdtl-document_type = 'INV'.
    gs_einvoice-docdtl-docno         =  lv_doc.  "'21000115'.
    gs_einvoice-docdtl-docdt         = |{ ls_header-a-creationdate+6(2) }-{ ls_header-a-creationdate+4(2) }-{ ls_header-a-creationdate+0(4) }|. "'10-03-2026'.

    "-------------------------
    "Supplier details
    "-------------------------

    SELECT SINGLE * FROM zr_statecode_t
     WHERE plant = @ls_plant-b-plant
     INTO @DATA(ls_plant_gst).

    gs_einvoice-supplierdtl-supplier_gstin = ls_plant_gst-gst. "gs_einvoice-self_gstin. "'33AACCK0893N1Z9'
    CONDENSE gs_einvoice-supplierdtl-supplier_gstin NO-GAPS.
    ex_gst = gs_einvoice-self_gstin = gs_einvoice-supplierdtl-supplier_gstin .
    gs_einvoice-supplierdtl-supplier_lglnm = ls_plant_data-plantname. "'K P R MILL LIMITED'.
    gs_einvoice-supplierdtl-supplier_bno   = COND #( WHEN line_exists( lt_lines[ 1 ] ) THEN lt_lines[ 1 ] ).
    gs_einvoice-supplierdtl-supplier_bnm   = COND #( WHEN line_exists( lt_lines[ 2 ] ) THEN lt_lines[ 2 ] ELSE lt_lines[ 1 ] ). "ls_line. "'No 9, Gokul Buildings , A.K.S.Nagar Thadagam Road,'.
    gs_einvoice-supplierdtl-supplier_flno  = COND #( WHEN line_exists( lt_lines[ 3 ] ) THEN lt_lines[ 3 ] ELSE lt_lines[ 1 ] ).
    gs_einvoice-supplierdtl-supplier_loc   = COND #( WHEN line_exists( lt_lines[ 4 ] ) THEN lt_lines[ 4 ] ELSE lt_lines[ 2 ] )..  "'
    gs_einvoice-supplierdtl-supplier_pin   = ls_plant_gst-postal. "lt_lines[ 4 ]. "'641407'.
    gs_einvoice-supplierdtl-supplier_state = ls_plant_gst-statecode. "'33'.
    CONDENSE gs_einvoice-supplierdtl-supplier_state NO-GAPS.

    "-------------------------
    "Buyer details
    "-------------------------

    SELECT SINGLE * FROM zr_statecode_t
            WHERE regio = @ls_header-b-region
            INTO @DATA(ls_plant_gst1).

    cl_address_format=>get_instance( )->printform_postal_addr(
           EXPORTING
             iv_address_number            = ls_header-b-addressid
           IMPORTING
             ev_formatted_to_one_line     = DATA(ls_line1)
             et_formatted_all_lines       = DATA(lt_lines1)   ).

    gs_einvoice-buyerdtl-buyer_gstin = ls_header-b-taxnumber3. "'33BWFPK8363L1Z4'.
    CONDENSE gs_einvoice-buyerdtl-buyer_gstin NO-GAPS.
    gs_einvoice-buyerdtl-buyer_lglnm = ls_header-b-customerfullname. "'ARUL KUMARAN TEXTILES'.
    gs_einvoice-buyerdtl-buyer_bno   = COND #( WHEN line_exists( lt_lines1[ 1 ] ) THEN lt_lines1[ 1 ] )... "'THERKKALA THOTTAM,,VAIKKALPALAYAM,SUBBARAYANPUDUR'.
    gs_einvoice-buyerdtl-buyer_bnm   = COND #( WHEN line_exists( lt_lines1[ 2 ] ) THEN lt_lines1[ 2 ] ELSE lt_lines1[ 1 ] ).
    gs_einvoice-buyerdtl-buyer_flno  = COND #( WHEN line_exists( lt_lines1[ 3 ] ) THEN lt_lines1[ 3 ] ELSE lt_lines1[ 1 ] ).
    gs_einvoice-buyerdtl-buyer_loc   = ls_header-b-cityname.  "'COIMBATORE'.
    gs_einvoice-buyerdtl-buyer_pin   = ls_header-b-postalcode. "'641668'.
    gs_einvoice-buyerdtl-buyer_state = ls_plant_gst1-statecode. "'33'.
    CONDENSE gs_einvoice-buyerdtl-buyer_state  NO-GAPS.
    gs_einvoice-buyerdtl-pos         = ls_plant_gst1-statecode. "'33'.
    CONDENSE gs_einvoice-buyerdtl-pos NO-GAPS.

    "-------------------------
    "Item details
    "-------------------------

    LOOP AT lt_item INTO DATA(ls_item).

      gs_item-prdnm        = ls_item-a-product.                  "'20SCOMBYARN_LOOSE'.
      gs_item-prddesc      = ls_item-a-billingdocumentitemtext.  "'20s Combed Yarn Loose'.
      gs_item-isservc      = 'N'.
      gs_item-hsncd        = ls_item-b-consumptiontaxctrlcode.   "'52010015'.
      gs_item-qty          = ls_item-a-billingquantity.          "'123.000'.
      gs_item-uqc          = ls_item-a-baseunit. "'KGS'.   "ls_item-a-billingquantityunit.      "'KGS'.
      gs_item-unitrate     = ls_item-a-netamount / ls_item-a-billingquantity.               " '323.81'.
      gs_item-grossamt     = ls_item-a-netamount.  "ls_item-a-netamount * ls_item-a-billingquantity.   "'39828.58'.
      gs_item-discount     = ''.
      gs_item-othchrg      = '0.00'.
      gs_item-assamt       = gs_item-grossamt.  "ls_item-a-netamount * ls_item-a-billingquantity.   "'39828.58'.
      gs_item-taxability   = 'TAX'.

      "JOCG: IN:CGST (Central Goods and Services Tax)
      "JOSG: IN:SGST (State Goods and Services Tax)
      IF lt_tax[] IS NOT INITIAL.
        IF lt_tax[ billingdocument     = ls_item-a-billingdocument
                   billingdocumentitem = ls_item-a-billingdocumentitem
                 ]-conditiontype = 'JOCG' OR

                 lt_tax[ billingdocument     = ls_item-a-billingdocument
                   billingdocumentitem = ls_item-a-billingdocumentitem
                 ]-conditiontype = 'JOSG' .

          gs_item-cgstrt       =  lt_tax[ billingdocument = ls_item-a-billingdocument
                                          billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionratevalue. "'2.50'.
          gs_item-cgstamt      =  lt_tax[ billingdocument = ls_item-a-billingdocument
                                          billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionamount. " '995.71'.
          gs_item-sgstrt       = gs_item-cgstrt .                  "'2.50'.
          gs_item-sgstamt      = gs_item-cgstamt.                  "'995.71'.

        ELSEIF  lt_tax[ billingdocument     = ls_item-a-billingdocument
                        billingdocumentitem = ls_item-a-billingdocumentitem
                      ]-conditiontype = 'JOIG'.

          gs_item-igstrt       = lt_tax[ billingdocument = ls_item-a-billingdocument
                                         billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionratevalue.      "'0.00'.
          gs_item-igstamt      = lt_tax[ billingdocument = ls_item-a-billingdocument
                                          billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionamount."'0.00'.

          DATA(lv_isigst) = 'X'.

        ENDIF.

        "TCS
        IF lt_tax[ billingdocument     = ls_item-a-billingdocument
                   billingdocumentitem = ls_item-a-billingdocumentitem
                 ]-conditiontype = 'JTC1'.

          gs_item-othchrg      = lt_tax[ billingdocument = ls_item-a-billingdocument
                                          billingdocumentitem = ls_item-a-billingdocumentitem ]-conditionamount.
        ENDIF.

      ENDIF.

      gs_item-totitemval   = gs_item-assamt + ls_item-a-taxamount. "ls_item-a-netamount + ls_item-a-taxamount. "'41820.00'.
      gs_item-cessrt       = '0'.
      gs_item-cessamt      = '0.00'.
      gs_item-cessnonadval = ''.
      gs_item-statecessrt  = '0.00'.
      gs_item-statecessamt = '0.00'.
      APPEND gs_item TO gs_einvoice-itemdtls.
      CLEAR gs_item.

    ENDLOOP.

    "-------------------------
    "Value details
    "-------------------------
    gs_einvoice-valdtl-ttlassval   = ls_header-a-totalnetamount.     "'39828.58'.
    gs_einvoice-valdtl-cgstval     = COND #( WHEN lv_isigst IS INITIAL THEN ls_header-a-totaltaxamount / 2 )  .        "'995.71'.
    gs_einvoice-valdtl-sgstval     = COND #( WHEN lv_isigst IS INITIAL THEN ls_header-a-totaltaxamount / 2 ).          "'995.71'.
    gs_einvoice-valdtl-igstval     = COND #( WHEN lv_isigst IS NOT INITIAL THEN ls_header-a-totaltaxamount ).
    gs_einvoice-valdtl-cesval      = '0.00'.
    gs_einvoice-valdtl-stcesval    = '0.00'.
    gs_einvoice-valdtl-cesnonadval = '0.00'.
    gs_einvoice-valdtl-discval     = ''.
    gs_einvoice-valdtl-totinvval   = ls_header-a-totalnetamount + ls_header-a-totaltaxamount.     "'41820.01'.
    gs_einvoice-valdtl-othchrg     = '0.00'.

    "-------------------------
    "Eway bill details
    "-------------------------
    gs_einvoice-ewbdtl-ewayreq               = 'N'.
    gs_einvoice-ewbdtl-subsupplytype         = ''.
    gs_einvoice-ewbdtl-distance_of_transport = ''.
    gs_einvoice-ewbdtl-transporter_id        = ''.
    gs_einvoice-ewbdtl-mode_of_transport     = ''.
    gs_einvoice-ewbdtl-transport_doc_no      = ''.
    gs_einvoice-ewbdtl-transporter_doc_date  = ''.
    gs_einvoice-ewbdtl-veh_type              = ''.
    gs_einvoice-ewbdtl-veh_number            = ''.

    "-------------------------
    "Append invoice to root table
    "-------------------------
    APPEND gs_einvoice TO gs_root-einvoices.

    /ui2/cl_json=>serialize(
      EXPORTING
        data        = gs_root
        pretty_name = /ui2/cl_json=>pretty_mode-low_case
      RECEIVING
        r_json      = DATA(lv_payload)   ).

    TRY.

*        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = 'https://staging.tcsgsp.in/Tax-Tool-Core/services/auth/einvapi/geneinvandewaybill' ).

        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = ls_irn_api-url ).

        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination(
                                          i_destination = lo_destination ).

        DATA(lo_request) = lo_http_client->get_http_request( ).

        " Set HTTP header
        lo_request->set_header_field(
            i_name  = 'Content-Type'
            i_value = 'application/json'  ).

        lo_request->set_header_field(
            i_name  = 'Authorization'
            i_value = |Bearer { im_token }| ).

        IF ls_irn_api-param1 IS NOT INITIAL.
          lo_request->set_header_field(
              i_name  = CONV string( ls_irn_api-param1 )     "'clientcode'
              i_value = CONV string( ls_irn_api-value1 ) ).  "'KPRMILL'     ).
        ENDIF.

        lo_request->set_header_field(
            i_name  = 'gstin'
            i_value = gs_einvoice-self_gstin ). "'33AACCK0893N1Z9'  ).

        " Set request body
        lo_request->set_text( lv_payload ).

        " Execute POST request
        DATA(lo_response) = lo_http_client->execute(
                              i_method = if_web_http_client=>post ).

        lv_response = lo_response->get_text( ).
        IF lv_response CS 'error'.
          rv_response-value = lv_response.
          rv_response-messege = 'E'.
        ELSE.
          rv_response-value = lv_response.
          rv_response-messege = 'S'.
        ENDIF.

      CATCH cx_root INTO DATA(lx_exception).
        rv_response-value =  lx_exception->get_text( ) .
        rv_response-messege = 'E'.
    ENDTRY.

  ENDMETHOD.


  METHOD token.

    "APi data
    SELECT SINGLE * FROM zr_eiapi_url
      WHERE type = 'TOKEN'
      INTO @DATA(ls_token_api).

    " Create HTTP client; send request
    TRY.

        DATA ls_resp TYPE ty_token_response.

*        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = 'https://staging.tcsgsp.in/Tax-Tool-Core/services/accessMgmt/generateToken' ).
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( i_url = ls_token_api-url ).

        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination(
                                  i_destination = lo_destination ).

        DATA(lo_request) = lo_http_client->get_http_request( ).

        " Set HTTP header
        lo_request->set_header_field(
            i_name  = 'Content-Type'
            i_value = 'application/json'  ).

        IF ls_token_api-param1 IS NOT INITIAL.
          lo_request->set_header_field(
                      i_name  = CONV string( ls_token_api-param1 )  "'Username'
                      i_value = CONV string( ls_token_api-value1 )  ).
        ENDIF.

        IF ls_token_api-param2 IS NOT INITIAL.
          lo_request->set_header_field(
              i_name  = CONV string( ls_token_api-param2 ) "'Password'
              i_value = CONV string( ls_token_api-value2 )  ).. "Tcs@1234'
        ENDIF.

        IF ls_token_api-param3 IS NOT INITIAL.
          lo_request->set_header_field(
              i_name  = CONV string( ls_token_api-param3 )  "'Source'
              i_value = CONV string( ls_token_api-value3 ) ).    "'GSPTCSPORTAL'     ).
        ENDIF.
        " Execute POST request
        DATA(lo_response) = lo_http_client->execute(
                              i_method = if_web_http_client=>post ).

        DATA(lv_response) = lo_response->get_text( ).

        /ui2/cl_json=>deserialize(
             EXPORTING
               json        = lv_response
               pretty_name = /ui2/cl_json=>pretty_mode-none
             CHANGING
               data        = ls_resp  ).

        IF lv_response CS 'error'.
          rv_response-value = lv_response.
          rv_response-messege = 'E'.
        ELSE.
          rv_response-value = ls_resp-access_token.
          rv_response-messege = 'S'.
        ENDIF.

      CATCH cx_root INTO DATA(lx_exception).
        rv_response-value =  lx_exception->get_text( ) .
        rv_response-messege = 'E'.
    ENDTRY.
  ENDMETHOD.


  METHOD download_pdf.

    TYPES:BEGIN OF ty_pdf,
            doc_no       TYPE string,
            doc_type     TYPE string,
            eway_bill_no TYPE string, "char20,
          END OF ty_pdf.

    DATA ls_payload TYPE ty_pdf.

    ls_payload-doc_no = |{ im_doc ALPHA = OUT  }|.
    ls_payload-doc_type = 'INV'.
    ls_payload-eway_bill_no = im_eway.

    /ui2/cl_json=>serialize(
     EXPORTING
       data        = ls_payload
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
       RECEIVING
        r_json      = DATA(lv_payload)   ).
    CONDENSE lv_payload NO-GAPS.

    "APi data
    SELECT SINGLE * FROM zr_eiapi_url
      WHERE type = 'DOWNLOAD EWAY'
      INTO @DATA(ls_pdf_api).

    TRY.

        DATA: lo_http_client TYPE REF TO if_web_http_client.
*              lv_url         TYPE string VALUE 'https://staging.tcsgsp.in/Tax-Tool-Core/services/auth/ewbApi/generatePdfInvForEWB'.

        DATA(lo_dest) = cl_http_destination_provider=>create_by_url( ls_pdf_api-url ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).

        DATA(lo_request) = lo_http_client->get_http_request( ).

        " Headers
        lo_request->set_header_field( i_name = 'GSTIN' i_value = CONV string( im_gst ) ). "'33AACCK0893N1Z9' ).
*        lo_request->set_header_field( i_name = 'clientcode' i_value = 'KPRMILL' ).
        IF ls_pdf_api-param1 IS NOT INITIAL.
          lo_request->set_header_field(
              i_name  = CONV string( ls_pdf_api-param1 )     "'clientcode'
              i_value = CONV string( ls_pdf_api-value1 ) ).  "'KPRMILL'     ).
        ENDIF.
        lo_request->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'Authorization' i_value = |Bearer { im_token }| ).

        " Body
        lo_request->set_text( lv_payload ).

        DATA(lo_response) = lo_http_client->execute( i_method = if_web_http_client=>post ).

        " Execute
        DATA(lv_pdf) = lo_response->get_binary( ).
        DATA(lv_base64) = cl_web_http_utility=>encode_x_base64( lv_pdf )."No need of base64 conversion

        lo_response->get_status(
          RECEIVING
            r_value = DATA(lv_status)   ).

        IF lv_status-code = '200'.
          re_response-messege = 'S'.
          re_response-value = lv_pdf ."lv_base64. "lv_pdf.
        ELSE.
          re_response-messege = 'E'.
          re_response-value = lo_response->get_text( ) .
        ENDIF.

      CATCH cx_http_dest_provider_error INTO DATA(lx_dest_error).
      CATCH cx_web_http_client_error INTO DATA(lx_http_error).

    ENDTRY.

  ENDMETHOD.


  METHOD download_irn_pdf.

    TYPES:BEGIN OF ty_pdf,
            doc_no   TYPE string,
            doc_type TYPE string,
            irn      TYPE string, "char20,
          END OF ty_pdf.

    DATA ls_payload TYPE ty_pdf.

    ls_payload-doc_no = |{ im_doc ALPHA = OUT  }|.
    ls_payload-doc_type = 'INV'.
    ls_payload-irn = im_irn.

    /ui2/cl_json=>serialize(
     EXPORTING
       data        = ls_payload
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
       RECEIVING
        r_json      = DATA(lv_payload)   ).
    CONDENSE lv_payload NO-GAPS.

    "APi data
    SELECT SINGLE * FROM zr_eiapi_url
      WHERE type = 'DOWNLOAD IRN'
      INTO @DATA(ls_pdf_api).

    TRY.

        DATA: lo_http_client TYPE REF TO if_web_http_client.
*              lv_url         TYPE string VALUE 'https://staging.tcsgsp.in/Tax-Tool-Core/services/auth/einvapi/generatePdfForEinv'.

        DATA(lo_dest) = cl_http_destination_provider=>create_by_url( ls_pdf_api-url ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).

        DATA(lo_request) = lo_http_client->get_http_request( ).

        " Headers
        lo_request->set_header_field( i_name = 'GSTIN' i_value = CONV string( im_gst ) ). "'33AACCK0893N1Z9' ).
*        lo_request->set_header_field( i_name = 'clientcode' i_value = 'KPRMILL' ).
        IF ls_pdf_api-param1 IS NOT INITIAL.
          lo_request->set_header_field(
              i_name  = CONV string( ls_pdf_api-param1 )     "'clientcode'
              i_value = CONV string( ls_pdf_api-value1 ) ).  "'KPRMILL'     ).
        ENDIF.
        lo_request->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'Authorization' i_value = |Bearer { im_token }| ).

        " Body
        lo_request->set_text( lv_payload ).

        DATA(lo_response) = lo_http_client->execute( i_method = if_web_http_client=>post ).

        " Execute
        DATA(lv_pdf) = lo_response->get_binary( ).
        DATA(lv_base64) = cl_web_http_utility=>encode_x_base64( lv_pdf )."No need of base64 conversion

        lo_response->get_status(
          RECEIVING
            r_value = DATA(lv_status)   ).

        IF lv_status-code = '200'.
          re_response-messege = 'S'.
          re_response-value = lv_pdf ."lv_base64. "lv_pdf.
        ELSE.
          re_response-messege = 'E'.
          re_response-value = lo_response->get_text( ) .
        ENDIF.

      CATCH cx_http_dest_provider_error INTO DATA(lx_dest_error).
      CATCH cx_web_http_client_error INTO DATA(lx_http_error).

    ENDTRY.

  ENDMETHOD.


  METHOD cancel_eway.

    DATA : BEGIN OF ls_payload,
             eway_bill_no     TYPE string,
             cancel_reason_cd TYPE string VALUE '1',
             cancel_remarks   TYPE string,
           END OF ls_payload.
    DATA lv_gst TYPE string.

    ls_payload-cancel_remarks = im_remark.
    ls_payload-eway_bill_no = im_eway_no.

    /ui2/cl_json=>serialize(
     EXPORTING
       data        = ls_payload
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
       RECEIVING
        r_json      = DATA(lv_payload)   ).
    CONDENSE lv_payload NO-GAPS.

    "APi data
    SELECT SINGLE * FROM zr_eiapi_url
      WHERE type = 'CANCEL EWAY'
      INTO @DATA(ls_ceway_api).

    TRY.

        DATA: lo_http_client TYPE REF TO if_web_http_client.
*              lv_url         TYPE string VALUE 'https://staging.tcsgsp.in/Tax-Tool-Core/services/auth/ewbApi/cancelEwbItemApi'.

        DATA(lo_dest) = cl_http_destination_provider=>create_by_url( ls_ceway_api-url ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).

        DATA(lo_request) = lo_http_client->get_http_request( ).

        lv_gst = im_gst.
        " Headers
        lo_request->set_header_field( i_name = 'GSTIN' i_value = lv_gst ).
*        lo_request->set_header_field( i_name = 'clientcode' i_value = 'KPRMILL' ).
        IF ls_ceway_api-param1 IS NOT INITIAL.
          lo_request->set_header_field(
              i_name  = CONV string( ls_ceway_api-param1 )     "'clientcode'
              i_value = CONV string( ls_ceway_api-value1 ) ).  "'KPRMILL'     ).
        ENDIF.

        lo_request->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'Authorization' i_value = |Bearer { im_token }| ).

        " Body
        lo_request->set_text( lv_payload ).

        DATA(lo_response) = lo_http_client->execute( i_method = if_web_http_client=>post ).

        " Execute
        DATA(lv_response) = lo_response->get_text( ).
        IF lv_response CS 'error'.

          rv_response-messege = 'E'.
          rv_response-value = lv_response.

        ELSE.
          rv_response-messege = 'S'.
          rv_response-value = lv_response.

        ENDIF.

      CATCH cx_http_dest_provider_error INTO DATA(lx_dest_error).
      CATCH cx_web_http_client_error INTO DATA(lx_http_error).
    ENDTRY.

  ENDMETHOD.


  METHOD cancel_irn.

    DATA : BEGIN OF ls_payload,
             irn        TYPE string,
             cnl_res_cd TYPE string VALUE '1',
             cnl_rem    TYPE string,
           END OF ls_payload.

    ls_payload-irn = im_irn_no.
    ls_payload-cnl_rem = im_gst.

    /ui2/cl_json=>serialize(
     EXPORTING
       data        = ls_payload
        pretty_name = /ui2/cl_json=>pretty_mode-camel_case
       RECEIVING
        r_json      = DATA(lv_payload)   ).
    CONDENSE lv_payload NO-GAPS.

    "APi data
    SELECT SINGLE * FROM zr_eiapi_url
      WHERE type = 'CANCEL IRN'
      INTO @DATA(ls_cirn_api).

    TRY.

        DATA: lo_http_client TYPE REF TO if_web_http_client.
*              lv_url         TYPE string VALUE 'https://staging-g11.tcsgsp.in/Tax-Tool-Core/services/auth/einvapi/cancel'.

        DATA(lo_dest) = cl_http_destination_provider=>create_by_url( ls_cirn_api-url ).
        lo_http_client = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).

        DATA(lo_request) = lo_http_client->get_http_request( ).

        DATA lv_gst TYPE string.
        lv_gst = im_gst.

        " Headers
        lo_request->set_header_field( i_name = 'GSTIN' i_value = lv_gst ).

        IF ls_cirn_api-param1 IS NOT INITIAL.
          lo_request->set_header_field(
              i_name  = CONV string( ls_cirn_api-param1 )     "'clientcode'
              i_value = CONV string( ls_cirn_api-value1 ) ).  "'KPRMILL'     ).
        ENDIF.

*        lo_request->set_header_field( i_name = 'clientcode' i_value = 'KPRMILL' ).

        lo_request->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'Authorization' i_value = |Bearer { im_token }| ).

        " Body
        lo_request->set_text( lv_payload ).

        DATA(lo_response) = lo_http_client->execute( i_method = if_web_http_client=>post ).

        " Execute
        DATA(lv_response) = lo_response->get_text( ).
        IF lv_response CS 'error'.

          rv_response-messege = 'E'.
          rv_response-value = lv_response.

        ELSE.
          rv_response-messege = 'S'.
          rv_response-value = lv_response.

        ENDIF.

      CATCH cx_http_dest_provider_error INTO DATA(lx_dest_error).
      CATCH cx_web_http_client_error INTO DATA(lx_http_error).
    ENDTRY.

  ENDMETHOD.

  METHOD legacy_eway_bill.



  ENDMETHOD.

ENDCLASS.
