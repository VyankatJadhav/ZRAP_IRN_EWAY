@EndUserText.label: 'Abstract entity for input fields'
define abstract entity zi_input_field
{

//  @EndUserText.label: 'Transporter Name & ID'
//  @Consumption.valueHelpDefinition: [ {
//     entity   :  { name: 'ZR_TRANS_DATA_T', element: 'TrGst' } ,
//     useForValidation: true -- Ensures a strict dropdown selection
//   }  ]

 @EndUserText.label: 'Transporter Name & ID'
  @Consumption.valueHelpDefinition: [ {
     entity   :  { name: 'zi_trans_vh', element: 'TrName' } ,
     useForValidation: true -- Ensures a strict dropdown selection
   }  ]
  trName      : abap.char( 50 );

  @EndUserText.label: 'Port Code'
  portCode    : abap.char( 50 );

  @Consumption.valueHelpDefinition: [ {
    entity    :  { name: 'ZI_TRMODE_VH', element: 'text' } ,
    useForValidation: true -- Ensures a strict dropdown selection
  }  ]
  trMode      : ztr_mode;

  @EndUserText.label: 'Transporter Doc. No.'
  @Consumption.filter.mandatory: true
  trDocNo     : abap.char( 10 );

  @EndUserText.label: 'Tran. Doc. Date'
  @Consumption.filter.mandatory: true
  trDocDate   : abap.dats;

  @EndUserText.label: 'Vehicle Type'
  @Consumption.valueHelpDefinition: [ {
     entity   :  { name: 'ZI_VEHICLE_TYPE', element: 'text' } ,
     useForValidation: true -- Ensures a strict dropdown selection
   }  ]
  vehicleType : abap.char( 25 );

  @EndUserText.label: 'Vehicle Number'
  @EndUserText.quickInfo: 'Enter Vehicle Number'
  @Consumption.filter.mandatory: true
  vehicleNo   : abap.char( 10 );

}
