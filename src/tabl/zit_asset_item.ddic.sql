@EndUserText.label : 'stores asset request items linked to the header'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #ALLOWED
define table zit_asset_item19 {

  key mandt         : mandt not null;
  key request_id    : zde_request_id not null;
  key item_id       : zde_item_id not null;
  asset_type        : zde_asset_type;
  asset_description : zde_asset_desc;
  quantity          : zde_quantity1;
  justification     : zde_justification;

}
