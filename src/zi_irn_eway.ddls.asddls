@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface view - IRN & Eway Bill'
@Metadata.ignorePropagatedAnnotations: true
define view entity zI_irn_eway
  as select from zirn_eway_data
{
  key billing_doc                                                  as BillingDoc,
      irn                                                          as Irn,
      eway_bill_no                                                 as EwayBillNo,

      irn_status                                                   as IrnStatus,
      case irn_status
      when 'CANCELLED' then 1
      when 'SUCCESS' then 3
      else 0
      end                                                          as IRNStatusCritic,

      eway_status                                                  as EwayStatus,
      case eway_status
      when 'CANCELLED' then 1
      when 'SUCCESS' then 3
      else 0
      end                                                          as EWayStatusCritic,

      created_by                                                   as CreatedBy,
      created_on                                                   as CreatedOn,
      vehicle_no                                                   as VehicleNo,
      gst                                                          as Gst,
      signed_inv                                                   as signedInv,
      signed_qr                                                    as signedQr,
      cancel_irn_rea                                               as cac_irn_rea,
      cancel_eway_rea                                              as cac_ew_rea,
      @Semantics.largeObject: {
      mimeType: 'mimetype',
      fileName: 'filename',
      contentDispositionPreference: #ATTACHMENT
      }

      pdf_irn                                                      as pdf_irn, // IRN PDF
      cast( concat( billing_doc, '_irn.pdf' ) as abap.char(128) )  as filenameIRN,

      pdf_file                                                     as attachment, // Eway PDF

      @Semantics.mimeType: true
      cast( 'application/pdf' as abap.char(128) )                  as mimetype,

      //      cast( 'Invoice.pdf' as abap.char(128) )     as filename

      cast( concat( billing_doc, '_Eway.pdf' ) as abap.char(128) ) as filename


}
