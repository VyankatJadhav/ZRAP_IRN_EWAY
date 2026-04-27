@EndUserText.label: 'Abstract entity for input fields'
define abstract entity zi_input_cancel
{
  @EndUserText.label: 'Cancel Reason'
  @EndUserText.quickInfo: 'Cancel Reason'
  @Consumption.filter.mandatory: true
  Cancel_reason : abap.string;

}
