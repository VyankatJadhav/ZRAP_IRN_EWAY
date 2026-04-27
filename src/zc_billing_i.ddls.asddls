@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for billing document Items'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity zc_billing_i
  as projection on zR_billing_i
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
      
      /* Associations */
      _header : redirected to parent zc_billing_h
}
