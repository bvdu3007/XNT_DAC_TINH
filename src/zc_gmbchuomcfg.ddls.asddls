@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GM Batch UoM Char Config'
@Metadata.allowExtensions: false
@VDM.viewType: #BASIC

// =================================================================
//  CDS view wrap table `zgm_bch_uom_cfg` — FS section 2.4.7 (V0.7.13)
//
//  Tên view DIFFERENT từ table để tránh lỗi DDIC
//  "The name of the entity cannot be referenced as a data source"
//  (xảy ra khi tên view trùng tên table case-insensitive).
//  Convention CASLA: ZC_GM<Object>Cfg (tương tự ZC_GMCharCfg).
//
//  Cấp config "batch char nào chứa factor base-per-alt cho từng
//  alternative unit".  ABAP class read TABLE TRỰC TIẾP qua
//  SELECT FROM zgm_bch_uom_cfg.  View này dành cho việc expose
//  trong OData service nếu CASLA cần maintain UI sau này.
// =================================================================
define view entity ZC_GMBchUomCfg
  as select from zgm_bch_uom_cfg
{
  key config_variant   as ConfigVariant,
  key alternative_unit as AlternativeUnit,
      characteristic   as Characteristic,
      class_type       as ClassType,
      is_active        as IsActive,
      description      as Description
}
