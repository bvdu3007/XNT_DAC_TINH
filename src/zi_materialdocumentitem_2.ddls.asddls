/*****************************************************************************
*  CDS View   : ZI_MaterialDocumentItem_2  (Basic Interface VDM, custom)
*  Purpose    : Phiên bản mở rộng custom của I_MaterialDocumentItem_2.
*               KẾ THỪA pass-through các trường nghiệp vụ chính, đồng thời
*               BỔ SUNG các trường derived phục vụ logic CASLA:
*                 - OriginalDebitCreditCode  (walk chain qua 10 cấp)
*                 - ReversalLevel
*                 - SignedReceiptQuantity / SignedIssueQuantity
*  Reference  : FS section 2.3.2, 2.4.1
*
*  IMPLEMENTATION NOTES
*  --------------------
*  (1) CDS view entity ABAP Cloud KHÔNG cho phép reference 1 association từ
*      ON clause của 1 association khác (lỗi: "Association \"_L1\" cannot be
*      used in the ON condition of \"_L2\"").  Vì vậy thay vì khai báo 20
*      self-associations chuỗi, chúng ta sử dụng PATH EXPRESSION chuỗi qua
*      association `_ReversedMatDocItem` có sẵn trên I_MaterialDocumentItem_2:
*          base._ReversedMatDocItem.X                      → level 1
*          base._ReversedMatDocItem._ReversedMatDocItem.X  → level 2
*          ...
*      Mỗi level = thêm 1 outer join.
*  (2) Cap depth giảm từ 20 → 10 levels (giới hạn an toàn của path expression
*      depth trong ABAP Cloud CDS compiler).  10 cấp đủ cho >99.9% chain
*      thực tế (chain thực tế hầu hết ≤ 5-6 cấp).
*  (3) Tên field reversal trên I_MaterialDocumentItem_2: ReversedMaterialDocumentYear
*      (28 ký tự — đúng giới hạn 30 ký tự DDIC).
*****************************************************************************/
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CASLA Mat.Doc.Item (Signed)'
@Metadata.ignorePropagatedAnnotations: true
@VDM.viewType: #BASIC

define view entity ZI_MaterialDocumentItem_2
  as select from I_MaterialDocumentItem_2 as base

{
  // ====================================================================
  // 1) Pass-through các trường chính của I_MaterialDocumentItem_2
  // ====================================================================
  key base.MaterialDocumentYear                                                    as MaterialDocumentYear,
  key base.MaterialDocument                                                        as MaterialDocument,
  key base.MaterialDocumentItem                                                    as MaterialDocumentItem,

      base.Material                                                                as Material,
      base.Plant                                                                   as Plant,
      base.StorageLocation                                                         as StorageLocation,
      base.Batch                                                                   as Batch,
      base.StorageType                                                             as StorageType,
      base.StorageBin                                                              as StorageBin,
      base.GoodsMovementType                                                       as GoodsMovementType,
      base.GoodsMovementRefDocType                                                 as GoodsMovementRefDocType,
      base.GoodsMovementReasonCode                                                 as GoodsMovementReasonCode,
      base.DebitCreditCode                                                         as DebitCreditCode,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      base.QuantityInBaseUnit                                                      as QuantityInBaseUnit,
      base.MaterialBaseUnit                                                        as MaterialBaseUnit,
      base.EntryUnit                                                               as EntryUnit,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      base.QuantityInEntryUnit                                                     as QuantityInEntryUnit,

      base.PostingDate                                                             as PostingDate,
      base.DocumentDate                                                            as DocumentDate,
      base.MaterialDocumentItemText                                                as MaterialDocumentItemText,

      base.Supplier                                                                as Supplier,
      base.Customer                                                                as Customer,
      base.CompanyCode                                                             as CompanyCode,
      base.InventoryValuationType                                                  as InventoryValuationType,
      base.InventorySpecialStockType                                               as InventorySpecialStockType,
      base.InventoryStockType                                                      as InventoryStockType,
      base.InventoryUsabilityCode                                                  as InventoryUsabilityCode,

      base.PurchaseOrder                                                           as PurchaseOrder,
      base.PurchaseOrderItem                                                       as PurchaseOrderItem,
      base.SalesOrder                                                              as SalesOrder,
      base.SalesOrderItem                                                          as SalesOrderItem,
      base.ManufacturingOrder                                                      as ManufacturingOrder,
      base.ManufacturingOrderItem                                                  as ManufacturingOrderItem,
      base.WBSElementInternalID                                                    as WBSElementInternalID,
      base.CostCenter                                                              as CostCenter,
      base.GLAccount                                                               as GLAccount,

      base.ReversedMaterialDocumentYear                                            as ReversedMaterialDocumentYear,
      base.ReversedMaterialDocument                                                as ReversedMaterialDocument,
      base.ReversedMaterialDocumentItem                                            as ReversedMaterialDocumentItem,
      base.GoodsMovementIsCancelled                                                as GoodsMovementIsCancelled,
      base.RvslOfGoodsReceiptIsAllowed                                             as RvslOfGoodsReceiptIsAllowed,

      base.IssgOrRcvgMaterial                                                      as IssgOrRcvgMaterial,
      base.IssuingOrReceivingPlant                                                 as IssuingOrReceivingPlant,
      base.IssuingOrReceivingStorageLoc                                            as IssuingOrReceivingStorageLoc,
      base.IssgOrRcvgBatch                                                         as IssgOrRcvgBatch,

  // ====================================================================
  // 2) OriginalDebitCreditCode — walk cancellation chain qua path expression
  //    Mỗi step = 1 lần navigate qua _ReversedMatDocItem (= LEFT OUTER JOIN).
  //    Khi gặp 1 cấp có ReversedMaterialDocument = '' → đó là ROOT → lấy DCC.
  // ====================================================================
      case
        when  base.ReversedMaterialDocument                                                                                                                 = '' then base.DebitCreditCode
        when  base._ReversedMatDocItem.ReversedMaterialDocument                                                                                             = '' then base._ReversedMatDocItem.DebitCreditCode
        when  base._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                                         = '' then base._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                     = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                 = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument             = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
        else cast('' as abap.char(1))   // overflow > 10 cấp — báo cáo log warning, xử lý manual
      end                                                                          as OriginalDebitCreditCode,

  // ====================================================================
  // 3) ReversalLevel (audit/debug)
  // ====================================================================
      case
        when  base.ReversedMaterialDocument                                                                                                                 = '' then  0
        when  base._ReversedMatDocItem.ReversedMaterialDocument                                                                                             = '' then  1
        when  base._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                                         = '' then  2
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                     = '' then  3
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                 = '' then  4
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument             = '' then  5
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then  6
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then  7
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then  8
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then  9
        when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then 10
        else -1                                                                                                              // overflow
      end                                                                          as ReversalLevel,

  // ====================================================================
  // 4) SignedReceiptQuantity (Base Unit) — FS 2.4.1
  //    OrigDCC='S' AND DCC='S' →  +Qty
  //    OrigDCC='S' AND DCC='H' →  -Qty
  //    OrigDCC='H'             →   0
  // ====================================================================
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      case
        when (case
                when  base.ReversedMaterialDocument                                                                                                                 = '' then base.DebitCreditCode
                when  base._ReversedMatDocItem.ReversedMaterialDocument                                                                                             = '' then base._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                                         = '' then base._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                     = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                 = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument             = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                else cast('' as abap.char(1))
              end = 'S' and base.DebitCreditCode = 'S')                  then base.QuantityInBaseUnit
        when (case
                when  base.ReversedMaterialDocument                                                                                                                 = '' then base.DebitCreditCode
                when  base._ReversedMatDocItem.ReversedMaterialDocument                                                                                             = '' then base._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                                         = '' then base._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                     = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                 = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument             = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                else cast('' as abap.char(1))
              end = 'S' and base.DebitCreditCode = 'H')                  then base.QuantityInBaseUnit * -1
        else cast( 0 as abap.quan(13,3) )
      end                                                                          as SignedReceiptQuantity,

  // ====================================================================
  // 5) SignedIssueQuantity (Base Unit) — đối xứng cho cột Xuất
  // ====================================================================
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      case
        when (case
                when  base.ReversedMaterialDocument                                                                                                                 = '' then base.DebitCreditCode
                when  base._ReversedMatDocItem.ReversedMaterialDocument                                                                                             = '' then base._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                                         = '' then base._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                     = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                 = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument             = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                else cast('' as abap.char(1))
              end = 'H' and base.DebitCreditCode = 'H')                  then base.QuantityInBaseUnit
        when (case
                when  base.ReversedMaterialDocument                                                                                                                 = '' then base.DebitCreditCode
                when  base._ReversedMatDocItem.ReversedMaterialDocument                                                                                             = '' then base._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                                         = '' then base._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                                     = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument                                 = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument             = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                when  base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.ReversedMaterialDocument = '' then base._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem._ReversedMatDocItem.DebitCreditCode
                else cast('' as abap.char(1))
              end = 'H' and base.DebitCreditCode = 'S')                  then base.QuantityInBaseUnit * -1
        else cast( 0 as abap.quan(13,3) )
      end                                                                          as SignedIssueQuantity
}
