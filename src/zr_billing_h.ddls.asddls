@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Restricted reuse view - Billing documents'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zR_billing_h
  as select from ZI_BILLING_h
  association [0..1] to zI_irn_eway  as _header2 on $projection.BillingDocument = _header2.BillingDoc
  composition [0..*] of zR_billing_i as _items
{
  key BillingDocument,
      BillingDocumentDate,
      SoldToParty,
      TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TotalNetAmount,

      BillingDoc,
      Irn,
      EwayBillNo,
      IrnStatus,
      IRNStatusCritic,
      EwayStatus,
      EWayStatusCritic,
      cac_ew_rea,
      cac_irn_rea,

      CreatedBy,
      CreatedOn,
      VehicleNo,
      Gst,
      signedInv,
      signedQr,

      @Semantics.largeObject: {
              mimeType: 'mimetype',
              fileName: 'filenameIRN',
              contentDispositionPreference: #ATTACHMENT
            }
      pdf_irn,
      filenameIRN,

      @Semantics.largeObject: {
        mimeType: 'mimetype',
        fileName: 'filename',
        contentDispositionPreference: #ATTACHMENT
      }
      attachment,
      @Semantics.mimeType: true
      mimetype,
      filename,

      _header2,
      _items // Make association public
}
