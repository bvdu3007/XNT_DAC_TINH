/*****************************************************************************
*  CDS View Entity : ZC_GMConfigVariantVH
*  Purpose         : Value Help cho parameter P_ConfigVariant của báo cáo
*                    Nhập-Xuất-Tồn theo thuộc tính.  Trả về danh sách
*                    DISTINCT các config_variant đang active trong bảng
*                    ZGM_CHAR_CFG.
*  Reference       : FS section 2.2 + Refactor V0.7.4 patch user 26/05/2026.
*****************************************************************************/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GM Config Variant VH'
@VDM.viewType: #CONSUMPTION
@Metadata.allowExtensions: true
@Search.searchable: true
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZC_GMConfigVariantVH
  as select distinct from zgm_char_cfg as cfg
{
      @Search.defaultSearchElement: true
  key cfg.config_variant as ConfigVariant
}
where cfg.is_active = 'X'
