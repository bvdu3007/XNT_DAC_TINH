@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GM Batch UoM Char Config'
@Metadata.allowExtensions: false
@VDM.viewType: #BASIC
define view entity ZC_GMBchUomCf1
  as select from zgm_bch_uom_cf1
{
  key characteristic   as Characteristic,
      is_active        as IsActive,
      description      as Description
}
