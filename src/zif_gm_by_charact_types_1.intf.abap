"! <p class="shorttext synchronized">Type aliases for GM by Charact Report</p>
INTERFACE zif_gm_by_charact_types_1
  PUBLIC.

  " ---------- Scalar aliases ----------
  TYPES storloc_t    TYPE c LENGTH 4.
  TYPES batch_t      TYPE c LENGTH 10.
  TYPES charc_val_t  TYPE c LENGTH 70.
  TYPES mat_desc_t   TYPE c LENGTH 40.
  TYPES variant_t    TYPE c LENGTH 10.
  TYPES class_type_t TYPE c LENGTH 3.
  TYPES charc_name_t TYPE c LENGTH 30.
  TYPES alt_qty_t    TYPE c LENGTH 30.   " Alt qty as formatted string (blank when no alt unit)
  TYPES alt_unit_t   TYPE c LENGTH 3.    " Alt unit display (blank when no alt unit)
  TYPES matdoc_t     TYPE c LENGTH 10.   " Material Document number (MBLNR)
  TYPES tt_material  TYPE STANDARD TABLE OF matnr   WITH DEFAULT KEY.
  TYPES tt_matdoc    TYPE STANDARD TABLE OF matdoc_t WITH DEFAULT KEY.
  TYPES qty_t        TYPE p LENGTH 13 DECIMALS 3.
  " FS 2.4.7 (V0.7.13): factor base-per-alt cần precision cao hơn qty_t
  " (số chia ~1020.5 với 6 chữ số thập phân để tránh truncation).
  TYPES factor_t     TYPE p LENGTH 16 DECIMALS 6.

  " ---------- Filter ranges (extracted from io_request) ----------
  TYPES: BEGIN OF ty_filter_range,
           sign       TYPE c LENGTH 1,
           option     TYPE c LENGTH 2,
           low        TYPE string,
           high       TYPE string,
         END OF ty_filter_range.
  TYPES tt_filter_range TYPE STANDARD TABLE OF ty_filter_range WITH DEFAULT KEY.

  " ---------- Movement aggregate per (Material, Plant, StorLoc, Batch) ----------
  TYPES: BEGIN OF ty_movement_agg,
           material               TYPE matnr,
           plant                  TYPE werks_d,
           storage_location       TYPE storloc_t,
           batch                  TYPE batch_t,
           company_code           TYPE bukrs,
           material_description   TYPE mat_desc_t,
           material_base_unit     TYPE meins,
           alternative_unit       TYPE meins,
           quantity_numerator     TYPE p LENGTH 13 DECIMALS 3,
           quantity_denominator   TYPE p LENGTH 13 DECIMALS 3,
           total_receipt_base     TYPE p LENGTH 13 DECIMALS 3,
           total_issue_base       TYPE p LENGTH 13 DECIMALS 3,
           total_receipt_alt      TYPE p LENGTH 13 DECIMALS 3,
           total_issue_alt        TYPE p LENGTH 13 DECIMALS 3,
         END OF ty_movement_agg,
         tt_movement_agg TYPE STANDARD TABLE OF ty_movement_agg WITH DEFAULT KEY.

  " ---------- Stock snapshot per (Material, Plant, StorLoc, Batch) ----------
  " Bao gồm company_code + material_base_unit để cung cấp master data cho các
  " dòng "stock-only" (mã hàng có tồn nhưng không có movement trong kỳ).
  TYPES: BEGIN OF ty_stock_snap,
           material               TYPE matnr,
           plant                  TYPE werks_d,
           storage_location       TYPE storloc_t,
           batch                  TYPE batch_t,
           company_code           TYPE bukrs,
           material_base_unit     TYPE meins,
           stock_qty_base         TYPE p LENGTH 13 DECIMALS 3,
           stock_qty_alt          TYPE p LENGTH 13 DECIMALS 3,
         END OF ty_stock_snap,
         tt_stock_snap TYPE STANDARD TABLE OF ty_stock_snap WITH DEFAULT KEY.

  " ---------- Internal report row (snake_case) ----------
  " Numeric alt quantities ở đây cho mục đích tính toán nội bộ. Khi map sang
  " response, sẽ format thành STRING (empty nếu has_alt_unit = abap_false).
  TYPES: BEGIN OF ty_report_row,
           line_key               TYPE n LENGTH 10,
           material               TYPE matnr,
           material_description   TYPE mat_desc_t,
           company_code           TYPE bukrs,
           plant                  TYPE werks_d,
           storage_location       TYPE storloc_t,
           batch                  TYPE batch_t,
           opening_stock_base     TYPE p LENGTH 13 DECIMALS 3,
           total_receipt_base     TYPE p LENGTH 13 DECIMALS 3,
           total_issue_base       TYPE p LENGTH 13 DECIMALS 3,
           closing_stock_base     TYPE p LENGTH 13 DECIMALS 3,
           base_unit              TYPE meins,
           opening_stock_alt      TYPE p LENGTH 13 DECIMALS 3,
           total_receipt_alt      TYPE p LENGTH 13 DECIMALS 3,
           total_issue_alt        TYPE p LENGTH 13 DECIMALS 3,
           closing_stock_alt      TYPE p LENGTH 13 DECIMALS 3,
           alternative_unit       TYPE meins,
           has_alt_unit           TYPE abap_bool,
           characteristics01      TYPE charc_val_t,
           characteristics02      TYPE charc_val_t,
           characteristics03      TYPE charc_val_t,
           characteristics04      TYPE charc_val_t,
           characteristics05      TYPE charc_val_t,
           characteristics06      TYPE charc_val_t,
           characteristics07      TYPE charc_val_t,
           characteristics08      TYPE charc_val_t,
           characteristics09      TYPE charc_val_t,
           characteristics10      TYPE charc_val_t,
           from_date              TYPE datum,
           to_date                TYPE datum,
         END OF ty_report_row,
         tt_report_row TYPE STANDARD TABLE OF ty_report_row WITH DEFAULT KEY.

  " ---------- Response row (lowercase concat — matches CDS CamelCase) ----------
  " Alt quantity fields = STRING (formatted hoặc empty) thay vì numeric, để
  " hiển thị TRỐNG (blank) khi material không có alternative unit conversion.
  TYPES: BEGIN OF ty_response_row,
           linekey                TYPE n LENGTH 10,
           material               TYPE matnr,
           materialdescription    TYPE mat_desc_t,
           companycode            TYPE bukrs,
           plant                  TYPE werks_d,
           storagelocation        TYPE storloc_t,
           batch                  TYPE batch_t,
           openingstockbase       TYPE p LENGTH 13 DECIMALS 3,
           totalreceiptbase       TYPE p LENGTH 13 DECIMALS 3,
           totalissuebase         TYPE p LENGTH 13 DECIMALS 3,
           closingstockbase       TYPE p LENGTH 13 DECIMALS 3,
           baseunit               TYPE meins,
           openingstockalt        TYPE alt_qty_t,
           totalreceiptalt        TYPE alt_qty_t,
           totalissuealt          TYPE alt_qty_t,
           closingstockalt        TYPE alt_qty_t,
           alternativeunit        TYPE alt_unit_t,
           characteristics01      TYPE charc_val_t,
           characteristics02      TYPE charc_val_t,
           characteristics03      TYPE charc_val_t,
           characteristics04      TYPE charc_val_t,
           characteristics05      TYPE charc_val_t,
           characteristics06      TYPE charc_val_t,
           characteristics07      TYPE charc_val_t,
           characteristics08      TYPE charc_val_t,
           characteristics09      TYPE charc_val_t,
           characteristics10      TYPE charc_val_t,
           fromdate               TYPE datum,
           todate                 TYPE datum,
         END OF ty_response_row,
         tt_response_row TYPE STANDARD TABLE OF ty_response_row WITH DEFAULT KEY.

  " ---------- Characteristic config ----------
  TYPES: BEGIN OF ty_charc_cfg,
           column_position TYPE n LENGTH 2,
           class_type      TYPE class_type_t,
           characteristic  TYPE charc_name_t,
           column_label    TYPE mat_desc_t,
         END OF ty_charc_cfg,
         tt_charc_cfg TYPE STANDARD TABLE OF ty_charc_cfg WITH DEFAULT KEY.

  " ---------- Batch product-unit factor config (FS 2.4.7 — V0.7.13d) ----------
  " Đơn giản hóa cấu trúc: chỉ list các characteristic chứa factor.
  " Read từ table zgm_bch_uom_cf1 (is_active = 'X').
  " Alt unit lấy từ CharcFromNumericValueUnit khi query batch char value
  " (mỗi characteristic value tự khai unit của factor → không cần config
  " mapping per variant/alt-unit nữa).
  TYPES tt_batch_uom_cfg TYPE STANDARD TABLE OF charc_name_t WITH DEFAULT KEY.

  " ---------- Batch product-unit factor (looked up từ ZC_Batch_Characteristic) ----------
  " Factor convention: base-per-alt (1 alt unit = factor base units).
  " Vd. 1 BAO = 1020 KG → factor = 1020.  Quy đổi: alt_qty = base_qty / factor.
  TYPES: BEGIN OF ty_batch_factor,
           material         TYPE matnr,
           batch            TYPE batch_t,
           alternative_unit TYPE meins,
           factor_b_per_a   TYPE factor_t,   " base per alt
         END OF ty_batch_factor,
         tt_batch_factor TYPE HASHED TABLE OF ty_batch_factor
                              WITH UNIQUE KEY material batch alternative_unit.

  " ---------- Parsed parameters (from io_request) ----------
  TYPES: BEGIN OF ty_parameters,
           run_mode        TYPE c LENGTH 1,
           from_date       TYPE datum,
           to_date         TYPE datum,
           config_variant  TYPE variant_t,
         END OF ty_parameters.

ENDINTERFACE.
