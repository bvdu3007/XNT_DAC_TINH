/*****************************************************************************
*  CDS View   : ZC_GoodsMovementByCharact  (Consumption)
*  Purpose    : View tổng hợp cho báo cáo Nhập-Xuất-Tồn theo thuộc tính.
*               Build trên ZI_MaterialDocumentItem_2 và join master data +
*               characteristic associations.
*               KHÔNG pre-aggregate — 1 dòng / 1 material document item.
*  Reference  : FS section 2.3.3
*****************************************************************************/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GM by Characteristic Consumer'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #CONSUMPTION
@Metadata.allowExtensions: true

define view entity ZC_GoodsMovementByCharact
  as select from ZI_MaterialDocumentItem_2                                    as item

  left outer join I_ProductText as ptxt
       on  item.Material         = ptxt.Product
       and ptxt.Language         = $session.system_language

  left outer join I_ValuationArea as varea
       on item.Plant = varea.ValuationArea

  // V0.7.13e — Movement Type Text (theo Language session) cho detail list
  left outer join I_GoodsMovementTypeT as gmt
       on  gmt.GoodsMovementType = item.GoodsMovementType
       and gmt.Language          = $session.system_language

  // Note: associations tới ZC_Product_Characteristic / ZC_Batch_Characteristic
  // KHÔNG được khai báo ở đây vì 2 view target đều parameterized (P_KeyDate),
  // CDS view entity không hỗ trợ bind parameter qua association path expression
  // (per ABAP Cloud rule). Class report layer (ZCL_GM_BY_CHARACT_REPORT) đọc
  // 2 view qua SELECT FROM explicit và pass P_KeyDate = ToDate.

{
  key item.MaterialDocumentYear                                                    as MaterialDocumentYear,
  key item.MaterialDocument                                                        as MaterialDocument,
  key item.MaterialDocumentItem                                                    as MaterialDocumentItem,

      item.Material                                                                as Material,
      ptxt.ProductName                                                             as MaterialDescription,
      varea.CompanyCode                                                            as CompanyCode,
      item.Plant                                                                   as Plant,
      item.StorageLocation                                                         as StorageLocation,
      item.Batch                                                                   as Batch,

      item.PostingDate                                                             as PostingDate,
      item.DocumentDate                                                            as DocumentDate,
      item.GoodsMovementType                                                       as GoodsMovementType,
      gmt.GoodsMovementTypeName                                                    as GoodsMovementTypeName,
      item.GoodsMovementIsCancelled                                                as GoodsMovementIsCancelled,
      item.DebitCreditCode                                                         as DebitCreditCode,
      item.OriginalDebitCreditCode                                                 as OriginalDebitCreditCode,
      item.ReversalLevel                                                           as ReversalLevel,

      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      item.QuantityInBaseUnit                                                      as QuantityInBaseUnit,
      item.MaterialBaseUnit                                                        as MaterialBaseUnit,

      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      item.SignedReceiptQuantity                                                   as SignedReceiptQuantity,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      item.SignedIssueQuantity                                                     as SignedIssueQuantity,

      // Alternative-unit conversion ĐÃ chuyển sang ABAP layer
      // (ZCL_GM_BY_CHARACT_REPORT) — xem README mục "Refactor V0.7.1".

      item.Supplier                                                                as Supplier,
      item.Customer                                                                as Customer,
      item.PurchaseOrder                                                           as PurchaseOrder,
      item.PurchaseOrderItem                                                       as PurchaseOrderItem,
      item.InventoryValuationType                                                  as InventoryValuationType,
      item.InventoryStockType                                                      as InventoryStockType,
      item.InventorySpecialStockType                                               as InventorySpecialStockType,

      // ---- Fields required by DCL inheritance (I_MaterialDocumentItem_2 →
      //      I_MaterialDocumentRecord); ẩn khỏi UI nhưng phải expose để
      //      authorization check chạy đúng cho stock transfer movements ----
      item.IssgOrRcvgMaterial                                                      as IssgOrRcvgMaterial,
      item.IssuingOrReceivingPlant                                                 as IssuingOrReceivingPlant,
      item.IssuingOrReceivingStorageLoc                                            as IssuingOrReceivingStorageLoc,
      item.IssgOrRcvgBatch                                                         as IssgOrRcvgBatch
}
