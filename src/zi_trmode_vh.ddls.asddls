@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help : Transport Mode'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS //----Annotation for dropdown 
define view entity ZI_TRMODE_VH
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T (
                 p_domain_name: 'ZTR_MODE'  )

{
  @ObjectModel.text.element: [ 'value_low' ]
  key
  value_low,
  text
}
