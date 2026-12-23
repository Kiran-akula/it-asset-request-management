//@AbapCatalog.sqlViewName: 'ZI_ASSETITEM819'
// NOTE: Lines 2-6 were folded/hidden in the PDF screenshot and are omitted here.
define view entity ZI_IT_ASSET_ITEM819 as select from zit_asset_item19
association to parent ZI_IT_ASSET_REQUEST819 as _Header
on $projection.RequestId = _Header.RequestId
{
    key request_id as RequestId,
    key item_id as ItemId,
    asset_type as AssetType,
    asset_description as Description,
    quantity as Quantity,
    justification as Justification,
    _Header
}
