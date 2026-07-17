@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZGMMVT_TYPE_CFG'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_GMMVT_TYPE_CFG
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_GMMVT_TYPE_CFG
  association [1..1] to ZR_GMMVT_TYPE_CFG as _BaseEntity on $projection.GOODSMOVEMENTTYPE = _BaseEntity.GOODSMOVEMENTTYPE
{
  key GoodsMovementType,
  Description,
  IsNonValuated,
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
