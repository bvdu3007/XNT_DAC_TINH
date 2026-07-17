@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGMCHAR_CFG'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_GMCHAR_CFG
  as select from ZGM_CHAR_CFG
{
  key config_variant as ConfigVariant,
  key column_position as ColumnPosition,
  class_type as ClassType,
  characteristic as Characteristic,
  column_label as ColumnLabel,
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
