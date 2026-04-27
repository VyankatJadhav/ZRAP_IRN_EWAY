@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface view - Billing Header'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BILLING_h
  as select from    I_BillingDocument as a
    left outer join zI_irn_eway       as b on a.BillingDocument = b.BillingDoc
{
  key a.BillingDocument,
      a.BillingDocumentDate,
      a.SoldToParty,
      a.TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.TotalNetAmount,

      b.BillingDoc,
      b.Irn,
      b.EwayBillNo,
      b.IrnStatus,
      b.IRNStatusCritic,
      b.EwayStatus,
      b.EWayStatusCritic,
      b.CreatedBy,
      b.CreatedOn,
      b.VehicleNo,
      b.Gst,
      b.signedInv,
      b.signedQr,
      b.cac_ew_rea,
      b.cac_irn_rea,

      @Semantics.largeObject: {
      mimeType: 'mimetype',
      fileName: 'filenameIRN',
      contentDispositionPreference: #ATTACHMENT
      }
      b.pdf_irn,
      b.filenameIRN,

      @Semantics.largeObject: {
      mimeType: 'mimetype',
      fileName: 'filename',
      contentDispositionPreference: #ATTACHMENT
      }
      b.attachment,
      b.filename,
      @Semantics.mimeType: true
      b.mimetype

}
where
      a.BillingDocumentIsCancelled <> 'X'
  and a.OverallSDProcessStatus     =  'C';
