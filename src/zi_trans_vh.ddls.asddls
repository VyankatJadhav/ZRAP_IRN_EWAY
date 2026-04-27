@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Value help : transporter details'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS //----Annotation for dropdown
define view entity zi_trans_vh
  as select from ztrans_data_t
{

  @ObjectModel.text.element: [ 'TrGst' ]
  key tr_name as TrName,
  @ObjectModel.text.element: [ 'TrGst' ]
  tr_gst  as TrGst


}
