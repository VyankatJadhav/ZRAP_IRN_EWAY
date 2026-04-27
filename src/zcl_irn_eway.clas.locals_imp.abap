*"* use this source file for the definition and implementation of
*"* local helper classes, interface definitions and type
*"* declarations


*"* use this source file for any type of declarations (class
*"* definitions, interfaces or type declarations) you need for
*"* components in the private section

"tOKEN rESPONSE
TYPES: BEGIN OF ty_token_response,
         statuscode    TYPE string,
         statusmessage TYPE string,
         access_token  TYPE string,
         token_type    TYPE string,
         refresh_token TYPE string,
         expires_in    TYPE string,
       END OF ty_token_response.

"IRN & Ewaybill Payload Structure
TYPES: BEGIN OF ty_trandtl,
         trancatg        TYPE string,
         reversecharge   TYPE string,
         transactionmode TYPE string,
         igstonintra     TYPE string,
       END OF ty_trandtl.

TYPES: BEGIN OF ty_docdtl,
         document_type TYPE string,
         docno         TYPE string,
         docdt         TYPE string,
       END OF ty_docdtl.

TYPES: BEGIN OF ty_supplierdtl,
         supplier_gstin TYPE string,
         supplier_lglnm TYPE string,
         supplier_bno   TYPE c LENGTH 60,
         supplier_bnm   TYPE c LENGTH 60, "string,
         supplier_flno  TYPE c LENGTH 60,
         supplier_loc   TYPE c LENGTH 60,
         supplier_pin   TYPE string,
         supplier_state TYPE string,
       END OF ty_supplierdtl.

TYPES: BEGIN OF ty_buyerdtl,
         buyer_gstin TYPE string,
         buyer_lglnm TYPE string,
         buyer_bno   TYPE c LENGTH 60,
         buyer_bnm   TYPE c LENGTH 60,
         buyer_flno  TYPE c LENGTH 60,
         buyer_loc   TYPE c LENGTH 60,
         buyer_pin   TYPE string,
         buyer_state TYPE string,
         pos         TYPE string,
       END OF ty_buyerdtl.

TYPES: BEGIN OF ty_itemdtls,
         prdnm        TYPE string,
         prddesc      TYPE string,
         isservc      TYPE string,
         hsncd        TYPE string,
         qty          TYPE p LENGTH 8 DECIMALS 2,
         uqc          TYPE string,
         unitrate     TYPE p LENGTH 8 DECIMALS 2,
         grossamt     TYPE p LENGTH 8 DECIMALS 2,
         discount     TYPE p LENGTH 8 DECIMALS 2,
         othchrg      TYPE p LENGTH 8 DECIMALS 2,
         assamt       TYPE p LENGTH 8 DECIMALS 2,
         taxability   TYPE string,
         cgstrt       TYPE p LENGTH 2 DECIMALS 2,
         cgstamt      TYPE p LENGTH 8 DECIMALS 2,
         sgstrt       TYPE p LENGTH 2 DECIMALS 2,
         sgstamt      TYPE p LENGTH 8 DECIMALS 2,
         igstrt       TYPE p LENGTH 11 DECIMALS 2,
         igstamt      TYPE p LENGTH 8 DECIMALS 2,
         cessrt       TYPE p LENGTH 2 DECIMALS 2,
         cessamt      TYPE p LENGTH 8 DECIMALS 2,
         cessnonadval TYPE p LENGTH 8 DECIMALS 2,
         statecessrt  TYPE p LENGTH 2 DECIMALS 2,
         statecessamt TYPE p LENGTH 8 DECIMALS 2,
         totitemval   TYPE p LENGTH 8 DECIMALS 2,
       END OF ty_itemdtls.

TYPES: ty_itemdtls_tab TYPE STANDARD TABLE OF ty_itemdtls WITH EMPTY KEY.

TYPES: BEGIN OF ty_valdtl,
         ttlassval   TYPE p LENGTH 8 DECIMALS 2,
         cgstval     TYPE p LENGTH 8 DECIMALS 2,
         sgstval     TYPE p LENGTH 8 DECIMALS 2,
         igstval     TYPE p LENGTH 8 DECIMALS 2,
         cesval      TYPE p LENGTH 8 DECIMALS 2,
         stcesval    TYPE p LENGTH 8 DECIMALS 2,
         cesnonadval TYPE p LENGTH 8 DECIMALS 2,
         discval     TYPE p LENGTH 8 DECIMALS 2,
         totinvval   TYPE p LENGTH 8 DECIMALS 2,
         othchrg     TYPE p LENGTH 8 DECIMALS 2,
       END OF ty_valdtl.

TYPES: BEGIN OF ty_ewbdtl,
         ewayreq               TYPE string,
         subsupplytype         TYPE string,
         distance_of_transport TYPE string,
         transporter_id        TYPE string,
         transporter_name      TYPE string,
         mode_of_transport     TYPE string,
         transport_doc_no      TYPE string,
         transporter_doc_date  TYPE string,
         veh_type              TYPE string,
         veh_number            TYPE string,
       END OF ty_ewbdtl.

TYPES: BEGIN OF ty_einvoices,
         self_gstin  TYPE string,
         system_cd   TYPE string,
         branch_cd   TYPE string,
         vertical_cd TYPE string,
         irnreq      TYPE string,
         trandtl     TYPE ty_trandtl,
         docdtl      TYPE ty_docdtl,
         supplierdtl TYPE ty_supplierdtl,
         buyerdtl    TYPE ty_buyerdtl,
         itemdtls    TYPE ty_itemdtls_tab,
         valdtl      TYPE ty_valdtl,
         ewbdtl      TYPE ty_ewbdtl,
       END OF ty_einvoices.

TYPES: ty_einvoices_tab TYPE STANDARD TABLE OF ty_einvoices WITH EMPTY KEY.

TYPES: BEGIN OF ty_root,
         einvoices TYPE ty_einvoices_tab,
       END OF ty_root.

"Legacy Eway bill
TYPES: BEGIN OF ty_item,
         productname  TYPE string,
         productdesc  TYPE string,
         hsncode      TYPE string,
         quantity     TYPE string,
         cgstrate     TYPE string,
         sgstrate     TYPE string,
         igstrate     TYPE string,
         cessrate     TYPE string,
         cessnonadvol TYPE string,
         valueofgoods TYPE string,
         uqc          TYPE string,
         cgstamt      TYPE string,
         igstamt      TYPE string,
         sgstamt      TYPE string,
         cessamt      TYPE string,
         taxableamt   TYPE string,
       END OF ty_item.

TYPES: ty_item_tab TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.

TYPES: BEGIN OF ty_main,
         supplytype            TYPE string,
         doctype               TYPE string,
         docno                 TYPE string,
         docdate               TYPE string,
         actfromstatecode      TYPE string,
         acttostatecode        TYPE string,
         transporterid         TYPE string,
         transportername       TYPE string,
         transactiontype       TYPE string,
         cessnonadvolvalue     TYPE string,
         othervalue            TYPE string,
         subsupplytype         TYPE string,
         itemlist              TYPE ty_item_tab,
         subsupplydesc         TYPE string,
         consignorgstin        TYPE string,
         consignorname         TYPE string,
         consignoraddline1     TYPE string,
         consignoraddline2     TYPE string,
         consignorplace        TYPE string,
         consignorpincode      TYPE string,
         consignorstatecode    TYPE string,
         consigneegstin        TYPE string,
         consigneename         TYPE string,
         consigneeaddline1     TYPE string,
         consigneeaddline2     TYPE string,
         consigneeplace        TYPE string,
         consigneepincode      TYPE string,
         consigneestatecode    TYPE string,
         dispatchfromgstin     TYPE string,
         dispatchfromtradename TYPE string,
         shiptogstin           TYPE string,
         shiptotradename       TYPE string,
         totaltaxableamt       TYPE string,
         totalinvoicevalue     TYPE string,
         transportdocno        TYPE string,
         modeoftransport       TYPE string,
         distanceoftransport   TYPE string,
         transporterdocdate    TYPE string,
         vehnumber             TYPE string,
         vehtype               TYPE string,
       END OF ty_main.
