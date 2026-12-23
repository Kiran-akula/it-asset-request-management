@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Root interface entity for the asset request'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_IT_ASSET_REQUEST819 as select from zit_asset_hdr819
composition [0..*] of ZI_IT_ASSET_ITEM819 as _Items
{
    key request_id as RequestId,
    requester_id as RequesterId,
    request_date as RequestDate,
    description as Description,
    status as Status,
    @Semantics.user.createdBy: true
    created_by as CreatedBy,
    @Semantics.systemDateTime.createdAt: true
    created_at as CreatedAt,
    @Semantics.user.lastChangedBy: true
    last_changed_by as LastChangedBy,
    @Semantics.systemDateTime.lastChangedAt: true
    last_changed_at as LastChangedAt,
    _Items
}
