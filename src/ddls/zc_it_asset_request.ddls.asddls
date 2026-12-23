@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'root projection entity exposed for consumption'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@Search.searchable: true
@ObjectModel.semanticKey : ['RequestId']
define root view entity ZC_IT_ASSET_REQUEST819
  provider contract transactional_query
  as projection on ZI_IT_ASSET_REQUEST819
{
    key RequestId,
    RequesterId,
    RequestDate,
    @Search.defaultSearchElement: true
    Description,
    Status,
    CreatedBy,
    CreatedAt,
    LastChangedBy,
    LastChangedAt,
    _Items : redirected to composition child ZC_IT_ASSET_ITEM819
}
