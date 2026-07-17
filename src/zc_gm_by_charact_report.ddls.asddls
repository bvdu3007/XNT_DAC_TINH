/*****************************************************************************
*  Custom Entity : ZC_GM_BY_CHARACT_REPORT
*  Purpose       : Custom Entity exposed cho Fiori Grid Report (báo cáo
*                  Nhập-Xuất-Tồn theo thuộc tính).  Đọc data thông qua
*                  ZCL_GM_BY_CHARACT_REPORT (IF_RAP_QUERY_PROVIDER).
*  Reference     : FS section 2.2
*
*  PARAMETERS (selection screen):
*    P_RunMode       : ZDE_GM_RUN_MODE — domain ZD_GM_RUN_MODE với fixed values:
*                        'L' = Storage Location/Batch Stock (default)
*                        'V' = Valuated Stock (chỉ lấy mat.doc có entry trong
*                              I_AccountingDocumentJournal)
*                      Value help: ZC_FIXED_VALUE filtered by ObjectId =
*                      'ZDE_GM_RUN_MODE'.  ZC_FIXED_VALUE là CDS chung của
*                      CASLA expose fixed values theo Object identifier.
*    P_FromDate      : datum (DATS 8) — Date FROM, ngày bắt đầu kỳ báo cáo.
*    P_ToDate        : datum (DATS 8) — Date TO,   ngày kết thúc kỳ báo cáo.
*    P_ConfigVariant : ZDE_GM_CFG_VARIANT — Custom DTEL (CHAR 10, label "Config
*                      Variant").  Mã biến thể trong ZGM_CHAR_CFG quyết định
*                      cột characteristic hiển thị.  Default 'STD' nếu để trống.
*                      Value help: ZC_GMConfigVariantVH (DISTINCT config_variant
*                      từ ZGM_CHAR_CFG WHERE is_active = 'X').
*
*  FIELD CHANGES (request 26/05/2026):
*    - Bỏ Lot và BatchNumber (No.) — không cần parse Lot/No. từ Batch.
*    - Alt quantities đổi từ abap.quan(13,3) sang abap.char(30) để có thể hiển
*      thị TRỐNG (blank) khi mã hàng không có alternative unit conversion
*      (thay vì 0 dễ nhầm với số lượng = 0).
*      Class format số có dấu phẩy ngăn cách hàng nghìn, hoặc empty string.
*****************************************************************************/
@EndUserText.label: 'GM by Charact Report'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_GM_BY_CHARACT_REPORT'
@Search.searchable: true
@Metadata.allowExtensions: true

define custom entity ZC_GM_BY_CHARACT_REPORT
  with parameters
    @EndUserText.label: 'Run Mode'
    @Consumption.valueHelpDefinition: [
      { entity            : { name: 'ZC_FIXED_VALUE', element: 'FixedValue' },
        additionalBinding : [{ element       : 'ObjectId',
                               localConstant : 'ZDE_GM_RUN_MODE',
                               usage         : #FILTER }],
        distinctValues    : true
      }
    ]
    P_RunMode       : zde_gm_run_mode,

    @EndUserText.label: 'Date From'
    P_FromDate      : datum,

    @EndUserText.label: 'Date To'
    P_ToDate        : datum,

    @EndUserText.label: 'Config Variant'
    @Consumption.valueHelpDefinition: [
      { entity: { name: 'ZC_GMConfigVariantVH', element: 'ConfigVariant' } }
    ]
    P_ConfigVariant : zde_gm_cfg_variant
{
  key   LineKey                : abap.numc(10);

        @Search.defaultSearchElement: true
        Material               : matnr;
        MaterialDescription    : abap.char(40);
        CompanyCode            : bukrs;
        Plant                  : werks_d;
        StorageLocation        : abap.char(4);
        Batch                  : abap.char(10);

        @Semantics.quantity.unitOfMeasure: 'BaseUnit'
        OpeningStockBase       : abap.quan(13,3);
        @Semantics.quantity.unitOfMeasure: 'BaseUnit'
        TotalReceiptBase       : abap.quan(13,3);
        @Semantics.quantity.unitOfMeasure: 'BaseUnit'
        TotalIssueBase         : abap.quan(13,3);
        @Semantics.quantity.unitOfMeasure: 'BaseUnit'
        ClosingStockBase       : abap.quan(13,3);
        @Semantics.unitOfMeasure: true
        BaseUnit               : meins;

        // Alt quantities = string thay vì quan(13,3) để có thể hiển thị TRỐNG
        // khi material không có alternative unit conversion (xem FS 2.4.6/2.4.7
        // và yêu cầu user 26/05/2026).  abap.quan luôn có giá trị numeric (0 khi
        // initial), không phân biệt được "không có alt unit" vs "qty = 0".
        OpeningStockAlt        : abap.char(30);
        TotalReceiptAlt        : abap.char(30);
        TotalIssueAlt          : abap.char(30);
        ClosingStockAlt        : abap.char(30);
        AlternativeUnit        : abap.char(3);

        // 10 slot cột characteristic động — số dòng IsActive trong config quyết định số cột hiển thị
        Characteristics01      : abap.char(70);
        Characteristics02      : abap.char(70);
        Characteristics03      : abap.char(70);
        Characteristics04      : abap.char(70);
        Characteristics05      : abap.char(70);
        Characteristics06      : abap.char(70);
        Characteristics07      : abap.char(70);
        Characteristics08      : abap.char(70);
        Characteristics09      : abap.char(70);
        Characteristics10      : abap.char(70);

        FromDate               : abap.dats;
        ToDate                 : abap.dats;

        // V0.7.12: BỎ HiddenColsSignal field.  Chuyển sang V2 SmartTemplate
        // — SmartTable native support column-driven $select reduction qua
        // attachUiStateChange + rebindTable(true).  Backend chỉ cần dùng
        // get_requested_elements() như cũ, $select reflects visible columns
        // tự động (không như FE V4 + MDC Table).

        // V0.7.13 — Association tới detail items (movement transactions).
        // Khi user click row trên ListReport → SmartTemplate auto-navigate
        // sang ObjectPage → ObjectPage hiển thị bảng _DetailItems với
        // built-in personalization (sắp xếp cột, ẩn cột) + Export to Excel.
        // ON condition: equality fields giữa parent row và child mat.doc.
        // Plant + StorLoc + Batch + Material + CompanyCode đều có ở 2 entity.
        // PostingDate range (FromDate..ToDate) sẽ được push thêm qua
        // controller extension ObjectPage onBeforeRebindTableExtension.
        _DetailItems : association [0..*] to ZC_GoodsMovementByCharact
                         on  $projection.Material        = _DetailItems.Material
                         and $projection.Plant           = _DetailItems.Plant
                         and $projection.StorageLocation = _DetailItems.StorageLocation
                         and $projection.Batch           = _DetailItems.Batch
                         and $projection.CompanyCode     = _DetailItems.CompanyCode;
}
