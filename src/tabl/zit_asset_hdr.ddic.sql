@EndUserText.label : 'stores asset request header data'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #ALLOWED
define table zit_asset_hdr819 {

  key mandt          : mandt not null;
  key request_id     : zde_request_id not null;
  requester_id       : zde_requester_id;
  request_date       : zde_request_date;
  description        : zde_req_desc;
  status             : zde_req_status;
  created_by         : zde_syuname;
  created_at         : zde_created_at;
  last_changed_by    : zde_syuname1;
  last_changed_at    : zde_changed_at;
  locallastchangedat : abp_lastchange_tstmpl;

}
