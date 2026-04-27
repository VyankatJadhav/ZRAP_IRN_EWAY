*"* use this source file for any type of declarations (class
*"* definitions, interfaces or type declarations) you need for
*"* components in the private section

"IRN & Eway response success structure

TYPES : BEGIN OF ty_eway,
          eway_bill_no   TYPE string,
          eway_bill_date TYPE string,
          valid_upto     TYPE string,
        END OF ty_eway.

TYPES : BEGIN OF ty_ewb,
          status TYPE string,
          data   TYPE ty_eway,
        END OF ty_ewb.

TYPES: BEGIN OF ty_irn_data,
         irn            TYPE string,
         ack_no         TYPE string,
         ack_dt         TYPE string,
         signed_invoice TYPE string,
         signed_qrcode  TYPE string,
         document_type  TYPE string,
         gen_status     TYPE string,
         status         TYPE string,
       END OF ty_irn_data.

TYPES: BEGIN OF ty_irn,
         status TYPE string,
         data   TYPE ty_irn_data,
       END OF ty_irn.

TYPES: BEGIN OF ty_data,
         irn TYPE ty_irn,
         ewb TYPE ty_ewb,
       END OF ty_data.

TYPES: BEGIN OF ty_roots,
         status        TYPE string,
         data          TYPE ty_data,
         docno         TYPE string,
         self_gstin    TYPE string,
         document_type TYPE string,
         docdt         TYPE string,
       END OF ty_roots.

"Error Structure
TYPES: BEGIN OF ty_error,
         error_code TYPE string,
         error_desc TYPE string,
       END OF ty_error.

TYPES: ty_t_error TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY.

TYPES: BEGIN OF ty_status,
         status TYPE string,
         error  TYPE ty_t_error,
       END OF ty_status.

TYPES: BEGIN OF ty_data1,
         irn TYPE ty_status,
       END OF ty_data1.

TYPES: BEGIN OF ty_root1,
         status        TYPE string,
         error         TYPE ty_t_error,
         data          TYPE ty_data1,
         docno         TYPE string,
         self_gstin    TYPE string,
         document_type TYPE string,
         docdt         TYPE string,
       END OF ty_root1.

"cancel Eway error structure
TYPES: BEGIN OF ty_ew_error,
         error_codes       TYPE string,
         error_description TYPE string,
       END OF ty_ew_error.

TYPES: BEGIN OF ty_response,
         status TYPE string,
         error  TYPE ty_ew_error,
       END OF ty_response.
