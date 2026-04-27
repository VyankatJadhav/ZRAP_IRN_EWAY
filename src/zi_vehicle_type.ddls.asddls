@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help : Vehicle Type'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS //----Annotation for dropdown
define view entity zi_vehicle_type
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T (
                 p_domain_name: 'ZVEHICLE_TYPE'  )

{
  @ObjectModel.text.element: [ 'value_low' ]
  key
  value_low,
  //  @ObjectModel.text.element: [ 'text' ]
  text
}
