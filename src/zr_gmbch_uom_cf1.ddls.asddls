@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGMBCH_UOM_CF1'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_GMBCH_UOM_CF1
  as select from ZGM_BCH_UOM_CF1
{
  key characteristic as Characteristic,
  is_active as IsActive,
  description as Description,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.lastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt
}
