@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZGMBCH_UOM_CF1'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_GMBCH_UOM_CF1
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_GMBCH_UOM_CF1
  association [1..1] to ZR_GMBCH_UOM_CF1 as _BaseEntity on $projection.CHARACTERISTIC = _BaseEntity.CHARACTERISTIC
{
  key Characteristic,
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
