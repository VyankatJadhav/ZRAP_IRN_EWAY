@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for billing document'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zc_billing_h
  provider contract transactional_query
  as projection on zR_billing_h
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
      CreatedBy,
      CreatedOn,
      VehicleNo,
      Gst,
      signedInv,
      signedQr,
      cac_ew_rea,
      cac_irn_rea,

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
      filename,
      @Semantics.mimeType: true
      mimetype,


      /* Associations */
      _items : redirected to composition child zc_billing_i
}
