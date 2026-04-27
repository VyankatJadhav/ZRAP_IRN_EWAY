@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Restricted reuse view - Billing documents Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity zR_billing_i
  as select from ZI_BILLING_i
  association to parent zR_billing_h as _header on $projection.BillingDocument = _header.BillingDocument
{
  key BillingDocument,
  key BillingDocumentItem,
      Material,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      BillingQuantity,
      BillingQuantityUnit,
      TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      NetAmount,
      _header // Make association public
}
