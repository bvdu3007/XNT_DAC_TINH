@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZGMCHAR_CFG'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_GMCHAR_CFG
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_GMCHAR_CFG
  association [1..1] to ZR_GMCHAR_CFG as _BaseEntity on $projection.CONFIGVARIANT = _BaseEntity.CONFIGVARIANT and $projection.COLUMNPOSITION = _BaseEntity.COLUMNPOSITION
{
  key ConfigVariant,
  key ColumnPosition,
  ClassType,
  Characteristic,
  ColumnLabel,
  IsActive,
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
