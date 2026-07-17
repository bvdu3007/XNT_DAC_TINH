@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGMMVT_TYPE_CFG'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_GMMVT_TYPE_CFG
  as select from ZGM_MVT_TYPE_CFG
{
  key goods_movement_type as GoodsMovementType,
  description as Description,
  is_non_valuated as IsNonValuated,
  is_active as IsActive,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.lastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt
}
