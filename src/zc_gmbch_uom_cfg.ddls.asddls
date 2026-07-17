@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZGMBCH_UOM_CFG'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_GMBCH_UOM_CFG
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_GMBCH_UOM_CFG
  association [1..1] to ZR_GMBCH_UOM_CFG as _BaseEntity on $projection.CONFIGVARIANT = _BaseEntity.CONFIGVARIANT and $projection.ALTERNATIVEUNIT = _BaseEntity.ALTERNATIVEUNIT
{
  key ConfigVariant,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'UnitOfMeasure', 
      Entity.Name: 'I_UnitOfMeasureStdVH', 
      Useforvalidation: true
    } ]
  }
  key AlternativeUnit,
  Characteristic,
  ClassType,
  IsActive,
  Description,
  @Semantics: {
    User.Createdby: true
  }
  CreatedBy,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  CreatedAt,
  @Semantics: {
    User.Lastchangedby: true
  }
  LastChangedBy,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LastChangedAt,
  _BaseEntity
}
