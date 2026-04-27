@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface view - Billing Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BILLING_i
  as select from I_BillingDocumentItem
{

  key BillingDocument,
  key BillingDocumentItem,
      Material,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      BillingQuantity,
      BillingQuantityUnit,
      TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      NetAmount

}
