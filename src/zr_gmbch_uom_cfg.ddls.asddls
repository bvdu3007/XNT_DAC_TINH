@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGMBCH_UOM_CFG'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_GMBCH_UOM_CFG
  as select from ZGM_BCH_UOM_CFG
{
  key config_variant as ConfigVariant,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_UnitOfMeasureStdVH', 
    entity.element: 'UnitOfMeasure', 
    useForValidation: true
  } ]
  key alternative_unit as AlternativeUnit,
  characteristic as Characteristic,
  class_type as ClassType,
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
