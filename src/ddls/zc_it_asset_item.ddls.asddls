@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Child projection entity with the root'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZC_IT_ASSET_ITEM819 as projection on ZI_IT_ASSET_ITEM819
  {
    key RequestId,
    key ItemId,
    @Consumption.valueHelpDefinition: [{entity: {name: 'ZI_IT_ASSETTYPE_819',
    element: 'AssetType' } }]
    AssetType,
    Description,
    Quantity,
    Justification,
    _Header : redirected to parent ZC_IT_ASSET_REQUEST819
  }
