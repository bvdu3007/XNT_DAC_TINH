"! <p class="shorttext synchronized">QP class for GM by Charact Report</p>
CLASS zcl_gm_by_charact_report DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PRIVATE SECTION.

    TYPES: BEGIN OF ty_mat_desc,
             material             TYPE matnr,
             material_description TYPE zif_gm_by_charact_types_1=>mat_desc_t,
           END OF ty_mat_desc,
           tt_mat_desc_hash TYPE HASHED TABLE OF ty_mat_desc
                            WITH UNIQUE KEY material.

    TYPES: BEGIN OF ty_alt_unit_map,
             material             TYPE matnr,
             alternative_unit     TYPE meins,
             quantity_numerator   TYPE p LENGTH 13 DECIMALS 3,
             quantity_denominator TYPE p LENGTH 13 DECIMALS 3,
           END OF ty_alt_unit_map,
           tt_alt_unit_map TYPE HASHED TABLE OF ty_alt_unit_map
                           WITH UNIQUE KEY material.

    METHODS parse_parameters
      IMPORTING io_request    TYPE REF TO if_rap_query_request
      RETURNING VALUE(rs_par) TYPE zif_gm_by_charact_types_1=>ty_parameters
      RAISING   cx_abap_invalid_value.

    METHODS parse_filter_for_field
      IMPORTING
        io_filter        TYPE REF TO if_rap_query_filter
        iv_field_name    TYPE string
      RETURNING
        VALUE(rt_range)  TYPE zif_gm_by_charact_types_1=>tt_filter_range.

    METHODS get_movement_aggregates
      IMPORTING
        is_par           TYPE zif_gm_by_charact_types_1=>ty_parameters
        it_company_range TYPE zif_gm_by_charact_types_1=>tt_filter_range
        it_plant_range   TYPE zif_gm_by_charact_types_1=>tt_filter_range
        it_storloc_range TYPE zif_gm_by_charact_types_1=>tt_filter_range
        it_material_range TYPE zif_gm_by_charact_types_1=>tt_filter_range
        it_batch_range   TYPE zif_gm_by_charact_types_1=>tt_filter_range
      RETURNING
        VALUE(rt_agg)    TYPE zif_gm_by_charact_types_1=>tt_movement_agg.

    METHODS get_stock_snapshot
      IMPORTING
        iv_key_date            TYPE datum
        is_par                 TYPE zif_gm_by_charact_types_1=>ty_parameters
        it_company_range       TYPE zif_gm_by_charact_types_1=>tt_filter_range
        it_plant_range         TYPE zif_gm_by_charact_types_1=>tt_filter_range
        it_storloc_range       TYPE zif_gm_by_charact_types_1=>tt_filter_range
        it_material_range      TYPE zif_gm_by_charact_types_1=>tt_filter_range
        it_batch_range         TYPE zif_gm_by_charact_types_1=>tt_filter_range
      RETURNING
        VALUE(rt_snap)         TYPE zif_gm_by_charact_types_1=>tt_stock_snap.

    METHODS read_charc_config
      IMPORTING iv_variant     TYPE zif_gm_by_charact_types_1=>variant_t
      RETURNING VALUE(rt_cfg)  TYPE zif_gm_by_charact_types_1=>tt_charc_cfg.

    METHODS get_charc_value
      IMPORTING
        iv_material    TYPE matnr
        iv_batch       TYPE zif_gm_by_charact_types_1=>batch_t
        iv_class_type  TYPE zif_gm_by_charact_types_1=>class_type_t
        iv_charc_name  TYPE zif_gm_by_charact_types_1=>charc_name_t
        iv_key_date    TYPE datum
      RETURNING VALUE(rv_value) TYPE zif_gm_by_charact_types_1=>charc_val_t.

    METHODS build_report_rows
      IMPORTING
        is_par           TYPE zif_gm_by_charact_types_1=>ty_parameters
        it_agg           TYPE zif_gm_by_charact_types_1=>tt_movement_agg
        it_opening       TYPE zif_gm_by_charact_types_1=>tt_stock_snap
        it_closing       TYPE zif_gm_by_charact_types_1=>tt_stock_snap
        it_charc_cfg     TYPE zif_gm_by_charact_types_1=>tt_charc_cfg
      RETURNING
        VALUE(rt_rows)   TYPE zif_gm_by_charact_types_1=>tt_report_row.

    METHODS map_to_response
      IMPORTING it_rows TYPE zif_gm_by_charact_types_1=>tt_report_row
      RETURNING VALUE(rt_resp) TYPE zif_gm_by_charact_types_1=>tt_response_row.

    METHODS aggregate_by_run_mode
      IMPORTING is_par   TYPE zif_gm_by_charact_types_1=>ty_parameters
      CHANGING  ct_rows  TYPE zif_gm_by_charact_types_1=>tt_movement_agg.

    "! Aggregate report rows theo cột visible từ $select của OData request.
    "! Clear các dim không visible, COLLECT để sum measure numeric.
    "! Run Mode 'V': force clear batch + storage_location bất kể $select.
    METHODS aggregate_by_visible
      IMPORTING is_par         TYPE zif_gm_by_charact_types_1=>ty_parameters
                it_rows        TYPE zif_gm_by_charact_types_1=>tt_report_row
                it_visible     TYPE string_table
      RETURNING VALUE(rt_rows) TYPE zif_gm_by_charact_types_1=>tt_report_row.

    METHODS read_valid_matdocs_for_v
      IMPORTING is_par         TYPE zif_gm_by_charact_types_1=>ty_parameters
      RETURNING VALUE(rt_matdoc) TYPE zif_gm_by_charact_types_1=>tt_matdoc.

    METHODS read_material_descriptions
      IMPORTING it_materials   TYPE zif_gm_by_charact_types_1=>tt_material
      RETURNING VALUE(rt_desc) TYPE tt_mat_desc_hash.

    METHODS read_primary_alt_units
      IMPORTING it_materials       TYPE zif_gm_by_charact_types_1=>tt_material
      RETURNING VALUE(rt_alt_map)  TYPE tt_alt_unit_map.

    "! FS 2.4.7 (V0.7.13d): đọc list characteristic active từ zgm_bch_uom_cf1.
    "! Không phụ thuộc config_variant — config batch UoM là universal.
    METHODS read_batch_uom_cfg
      RETURNING VALUE(rt_cfg)  TYPE zif_gm_by_charact_types_1=>tt_batch_uom_cfg.

    "! FS 2.4.7 (V0.7.13d): đọc giá trị factor base-per-alt theo batch.
    "! Query ZC_Batch_Characteristic ON (Material, Batch, Characteristic IN cfg)
    "! P_KeyDate = iv_key_date.  Alt unit lấy từ CharcFromNumericValueUnit
    "! của chính characteristic value.  Trả về HASHED map (material, batch,
    "! alt_unit) → factor_b_per_a.
    METHODS read_batch_factors
      IMPORTING it_materials   TYPE zif_gm_by_charact_types_1=>tt_material
                it_batch_cfg   TYPE zif_gm_by_charact_types_1=>tt_batch_uom_cfg
                iv_key_date    TYPE datum
      RETURNING VALUE(rt_map)  TYPE zif_gm_by_charact_types_1=>tt_batch_factor.

    "! Resolve factor base-per-alt theo priority:
    "!   1. Batch-specific factor từ classification (it_batch_map)
    "!   2. Fallback material master factor (Num/Den from it_alt_map)
    "! Return 0 nếu không có alt unit cho material.
    METHODS resolve_factor_b_per_a
      IMPORTING iv_material    TYPE matnr
                iv_batch       TYPE zif_gm_by_charact_types_1=>batch_t
                iv_alt_unit    TYPE meins
                it_batch_map   TYPE zif_gm_by_charact_types_1=>tt_batch_factor
                iv_numerator   TYPE zif_gm_by_charact_types_1=>qty_t
                iv_denominator TYPE zif_gm_by_charact_types_1=>qty_t
      RETURNING VALUE(rv_factor) TYPE zif_gm_by_charact_types_1=>factor_t.

    "! FS 2.4.7 NEW formula: alt_qty = base_qty / factor_base_per_alt.
    "! Trả 0 nếu factor = 0 (tránh divide-by-zero).
    METHODS compute_alt_quantity
      IMPORTING iv_base_qty       TYPE zif_gm_by_charact_types_1=>qty_t
                iv_factor_b_per_a TYPE zif_gm_by_charact_types_1=>factor_t
      RETURNING VALUE(rv_alt_qty) TYPE zif_gm_by_charact_types_1=>qty_t.

    METHODS format_alt_qty
      IMPORTING iv_qty           TYPE zif_gm_by_charact_types_1=>qty_t
                iv_has_alt_unit  TYPE abap_bool
      RETURNING VALUE(rv_str)    TYPE zif_gm_by_charact_types_1=>alt_qty_t.

ENDCLASS.



CLASS ZCL_GM_BY_CHARACT_REPORT IMPLEMENTATION.


  METHOD if_rap_query_provider~select.

    TRY.
        " ---- 1) Acknowledge framework introspection ----
        DATA(lo_filter)         = io_request->get_filter( ).
        DATA(lo_search)         = io_request->get_search_expression( ) ##NEEDED.
        DATA(lt_sort)           = io_request->get_sort_elements( ) ##NEEDED.
        DATA(lt_requested_elem) = io_request->get_requested_elements( ).
        DATA(lo_paging)         = io_request->get_paging( ).

        " ---- 2) Parse parameters (P_RunMode, P_FromDate, P_ToDate, P_ConfigVariant) ----
        DATA(ls_par) = parse_parameters( io_request ).

        " ---- 3) Parse output-field filter ranges ----
        DATA(lt_company_range)  = parse_filter_for_field( io_filter = lo_filter iv_field_name = 'COMPANYCODE' ).
        DATA(lt_plant_range)    = parse_filter_for_field( io_filter = lo_filter iv_field_name = 'PLANT' ).
        DATA(lt_storloc_range)  = parse_filter_for_field( io_filter = lo_filter iv_field_name = 'STORAGELOCATION' ).
        DATA(lt_material_range) = parse_filter_for_field( io_filter = lo_filter iv_field_name = 'MATERIAL' ).
        DATA(lt_batch_range)    = parse_filter_for_field( io_filter = lo_filter iv_field_name = 'BATCH' ).

        " V0.7.12: BỎ HiddenColsSignal parse — V2 SmartTemplate dùng
        " get_requested_elements() ($select) trực tiếp, không cần workaround.

        " ---- 4) Movement aggregation ----
        DATA(lt_agg) = get_movement_aggregates(
                         is_par            = ls_par
                         it_company_range  = lt_company_range
                         it_plant_range    = lt_plant_range
                         it_storloc_range  = lt_storloc_range
                         it_material_range = lt_material_range
                         it_batch_range    = lt_batch_range ).

        " Apply Run Mode = 'V' (Valuated Stock): re-aggregate at Plant level
        aggregate_by_run_mode( EXPORTING is_par = ls_par
                               CHANGING  ct_rows = lt_agg ).

        " ---- 5) Opening/Closing stock snapshots ----
        DATA lv_open_key TYPE datum.
        lv_open_key = ls_par-from_date - 1.

        DATA(lt_opening) = get_stock_snapshot(
                             iv_key_date       = lv_open_key
                             is_par            = ls_par
                             it_company_range  = lt_company_range
                             it_plant_range    = lt_plant_range
                             it_storloc_range  = lt_storloc_range
                             it_material_range = lt_material_range
                             it_batch_range    = lt_batch_range ).

        DATA(lt_closing) = get_stock_snapshot(
                             iv_key_date       = ls_par-to_date
                             is_par            = ls_par
                             it_company_range  = lt_company_range
                             it_plant_range    = lt_plant_range
                             it_storloc_range  = lt_storloc_range
                             it_material_range = lt_material_range
                             it_batch_range    = lt_batch_range ).

        " ---- 6) Characteristic config ----
        DATA(lt_charc_cfg) = read_charc_config( ls_par-config_variant ).

        " ---- 7) Build report rows (granularity Material+Plant+StorLoc+Batch) ----
        DATA(lt_rows) = build_report_rows(
                          is_par       = ls_par
                          it_agg       = lt_agg
                          it_opening   = lt_opening
                          it_closing   = lt_closing
                          it_charc_cfg = lt_charc_cfg ).

        " ---- 7b) Aggregate by $select visible cols (V0.7.7) ----
        " Clear các dim không visible, COLLECT sum numeric measure.
        " Run Mode 'V': force collapse batch + storloc bất kể $select.
        DATA lt_req_strings TYPE string_table.
        LOOP AT lt_requested_elem INTO DATA(lv_rf).
          APPEND CONV string( lv_rf ) TO lt_req_strings.
        ENDLOOP.
        lt_rows = aggregate_by_visible(
                    is_par     = ls_par
                    it_rows    = lt_rows
                    it_visible = lt_req_strings ).

        " ---- 8) Sort ----
        DATA(lt_sort_order) = VALUE abap_sortorder_tab(
          FOR se IN lt_sort
          ( name = se-element_name descending = se-descending ) ).
        IF lt_sort_order IS NOT INITIAL.
          SORT lt_rows BY (lt_sort_order).
        ELSE.
          SORT lt_rows BY material plant storage_location batch.
        ENDIF.

        " ---- 8b) FINAL line_key assignment (V0.7.7-line_key-fix) ----
        " line_key giữ '0000000000' suốt build + aggregate (yêu cầu user:
        " line_key là OData key luôn nằm trong $select, không được phép unique
        " trong rows trước COLLECT nếu không sẽ break grouping).
        " Assign sequential 1..N TẠI ĐÂY — sau aggregate + sort, trước paginate
        " → đảm bảo unique key cho OData response.
        DATA lv_final_key TYPE n LENGTH 10 VALUE '0000000000'.
        LOOP AT lt_rows ASSIGNING FIELD-SYMBOL(<fr>).
          lv_final_key = lv_final_key + 1.
          <fr>-line_key = lv_final_key.
        ENDLOOP.

        " ---- 8c) Single-key fetch support (V0.7.13) ----
        " Khi SmartTemplate navigate sang ObjectPage, framework GET single
        " resource với key LineKey='X'.  Backend ta runs full aggregate.
        " Nếu không filter theo LineKey, returns TẤT CẢ rows → framework báo
        " "Duplicate resource" (error /IWBEP/CM_MGW_RT/030).
        " Fix: nếu có filter LineKey từ io_request → keep only matching rows.
        DATA(lt_linekey_filter) = parse_filter_for_field(
          io_filter     = lo_filter
          iv_field_name = 'LINEKEY' ).
        IF lines( lt_linekey_filter ) > 0.
          DATA lr_linekey TYPE RANGE OF char10.
          LOOP AT lt_linekey_filter INTO DATA(ls_lk_fil).
            APPEND VALUE #( sign   = ls_lk_fil-sign
                            option = ls_lk_fil-option
                            low    = ls_lk_fil-low
                            high   = ls_lk_fil-high ) TO lr_linekey.
          ENDLOOP.
          DELETE lt_rows WHERE line_key NOT IN lr_linekey.
        ENDIF.

        " ---- 9) Paginate ----
        DATA(lv_total) = lines( lt_rows ).

        IF lo_paging IS BOUND.
          DATA(lv_top)  = lo_paging->get_page_size( ).
          DATA(lv_skip) = lo_paging->get_offset( ).
          IF lv_top < 0.
            lv_top = lv_total.
          ENDIF.
          IF lv_skip >= lv_total OR lv_top = 0.
            CLEAR lt_rows.
          ELSE.
            DATA(lv_from) = lv_skip + 1.
            DATA(lv_to)   = lv_skip + lv_top.
            IF lv_to > lv_total.
              lv_to = lv_total.
            ENDIF.
            DATA lt_paged TYPE zif_gm_by_charact_types_1=>tt_report_row.
            DATA(lv_idx) = lv_from.
            WHILE lv_idx <= lv_to.
              APPEND lt_rows[ lv_idx ] TO lt_paged.
              lv_idx = lv_idx + 1.
            ENDWHILE.
            lt_rows = lt_paged.
          ENDIF.
        ENDIF.

        " ---- 9) Map to response (lowercase concat names, alt qty as strings) ----
        DATA(lt_response) = map_to_response( lt_rows ).

        " ---- 10) Set response ----
        IF io_request->is_total_numb_of_rec_requested( ).
          io_response->set_total_number_of_records( CONV int8( lv_total ) ).
        ENDIF.
        IF io_request->is_data_requested( ).
          io_response->set_data( lt_response ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_root).
        RAISE EXCEPTION TYPE cx_abap_invalid_value
          EXPORTING
            previous = lx_root
            value    = |GM by Charact Report error: { lx_root->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.


  METHOD parse_parameters.
    " Extract custom-entity parameters: P_RunMode, P_FromDate, P_ToDate, P_ConfigVariant.
    " P_RunMode    : DTEL ZDE_GM_RUN_MODE (CHAR 1, fixed values L/V).
    " P_ConfigVariant: DTEL ZDE_GM_CFG_VARIANT (CHAR 10, label "Config Variant").
    "                  Default 'STD' nếu user để trống.
    DATA(lt_param_values) = io_request->get_parameters( ).

    LOOP AT lt_param_values ASSIGNING FIELD-SYMBOL(<param>).
      DATA(lv_pname) = to_upper( CONV string( <param>-parameter_name ) ).
      DATA(lv_pval)  = CONV string( <param>-value ).
      CASE lv_pname.
        WHEN 'P_RUNMODE'.
          rs_par-run_mode       = lv_pval.
        WHEN 'P_FROMDATE'.
          rs_par-from_date      = lv_pval.
        WHEN 'P_TODATE'.
          rs_par-to_date        = lv_pval.
        WHEN 'P_CONFIGVARIANT'.
          rs_par-config_variant = lv_pval.
        " P_HIDDENCOLS đã bỏ — chuyển sang field HiddenColsSignal đọc qua $filter
        " (parameter required + khó hide từ prompt UI trong FE V4).
      ENDCASE.
    ENDLOOP.

    " ---- Defaults ----
    IF rs_par-run_mode IS INITIAL.
      rs_par-run_mode = 'L'.            " Storage Location/Batch Stock (default)
    ENDIF.
    IF rs_par-config_variant IS INITIAL.
      rs_par-config_variant = 'STD'.    " Default variant
    ENDIF.

    " ---- Validation ----
    IF rs_par-run_mode <> 'L' AND rs_par-run_mode <> 'V'.
      RAISE EXCEPTION TYPE cx_abap_invalid_value
        EXPORTING
          value = |P_RunMode '{ rs_par-run_mode }' không hợp lệ (chỉ chấp nhận L hoặc V)|.
    ENDIF.
    IF rs_par-from_date IS INITIAL OR rs_par-to_date IS INITIAL.
      RAISE EXCEPTION TYPE cx_abap_invalid_value
        EXPORTING
          value = 'P_FromDate / P_ToDate are mandatory'.
    ENDIF.
    IF rs_par-from_date > rs_par-to_date.
      RAISE EXCEPTION TYPE cx_abap_invalid_value
        EXPORTING
          value = |P_FromDate { rs_par-from_date } > P_ToDate { rs_par-to_date }|.
    ENDIF.
  ENDMETHOD.


  METHOD parse_filter_for_field.
    " Extract WHERE conditions for a given output field from io_filter
    DATA(lt_range_data) = io_filter->get_as_ranges( ).

    LOOP AT lt_range_data ASSIGNING FIELD-SYMBOL(<rng>) WHERE name = iv_field_name.
      LOOP AT <rng>-range ASSIGNING FIELD-SYMBOL(<r>).
        APPEND VALUE #( sign   = <r>-sign
                        option = <r>-option
                        low    = <r>-low
                        high   = <r>-high ) TO rt_range.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.


  METHOD read_valid_matdocs_for_v.
    " Run Mode 'V' (Valuated Stock):
    " Lấy danh sách Material Documents có ENTRY trong I_AccountingDocumentJournal
    " với PostingDate trong [from_date, to_date].  Đây là logic mới thay cho
    " bảng config ZGM_MVT_TYPE_CFG (đã bỏ vì data CASLA upload không theo quy
    " tắc movement type cố định).
    "
    " ReferenceDocumentType = 'MKPF' để chỉ lấy các journal entry tham chiếu
    " Material Document (loại trừ billing doc / accounting doc nguồn khác).
    " I_AccountingDocumentJournal yêu cầu P_Language → pass sy-langu.
    SELECT DISTINCT ReferenceDocument AS matdoc
      FROM i_accountingdocumentjournal( p_language = @sy-langu )
      WHERE PostingDate           BETWEEN @is_par-from_date AND @is_par-to_date
        AND ReferenceDocumentType = 'MKPF'
      INTO TABLE @DATA(lt_acct).

    LOOP AT lt_acct INTO DATA(ls_acct).
      APPEND ls_acct-matdoc TO rt_matdoc.
    ENDLOOP.
  ENDMETHOD.


  METHOD get_movement_aggregates.
    " Build ranges as ABAP RANGE OF the correct DDIC types for SQL
    DATA lr_material    TYPE RANGE OF matnr.
    DATA lr_plant       TYPE RANGE OF werks_d.
    DATA lr_storloc     TYPE RANGE OF zif_gm_by_charact_types_1=>storloc_t.
    DATA lr_batch       TYPE RANGE OF zif_gm_by_charact_types_1=>batch_t.
    DATA lr_company     TYPE RANGE OF bukrs.
    DATA lr_valid_matdoc TYPE RANGE OF zif_gm_by_charact_types_1=>matdoc_t.

    LOOP AT it_material_range ASSIGNING FIELD-SYMBOL(<f>).
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_material.
    ENDLOOP.
    LOOP AT it_plant_range ASSIGNING <f>.
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_plant.
    ENDLOOP.
    LOOP AT it_storloc_range ASSIGNING <f>.
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_storloc.
    ENDLOOP.
    LOOP AT it_batch_range ASSIGNING <f>.
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_batch.
    ENDLOOP.
    LOOP AT it_company_range ASSIGNING <f>.
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_company.
    ENDLOOP.

    " Match-all khi range rỗng (ABAP SQL không cho @lr_x IS INITIAL trong WHERE).
    IF lr_material IS INITIAL.
      lr_material = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.
    IF lr_plant IS INITIAL.
      lr_plant    = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.
    IF lr_storloc IS INITIAL.
      lr_storloc  = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.
    IF lr_batch IS INITIAL.
      lr_batch    = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.
    IF lr_company IS INITIAL.
      lr_company  = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.

    " ---- Run Mode V filter qua I_AccountingDocumentJournal ----
    IF is_par-run_mode = 'V'.
      DATA(lt_valid_matdoc) = read_valid_matdocs_for_v( is_par ).
      IF lt_valid_matdoc IS INITIAL.
        " Không có MaterialDocument nào posted accounting → return empty
        RETURN.
      ENDIF.
      LOOP AT lt_valid_matdoc INTO DATA(lv_md).
        APPEND VALUE #( sign = 'I' option = 'EQ' low = lv_md ) TO lr_valid_matdoc.
      ENDLOOP.
    ELSE.
      " Run Mode L — match all material documents
      lr_valid_matdoc = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.

    " ---- Aggregate movements in period [From, To] ----
    SELECT
        Material              AS material,
        Plant                 AS plant,
        StorageLocation       AS storage_location,
        Batch                 AS batch,
        CompanyCode           AS company_code,
        MaterialDescription   AS material_description,
        MaterialBaseUnit      AS material_base_unit,
        SUM( SignedReceiptQuantity )  AS total_receipt_base,
        SUM( SignedIssueQuantity )    AS total_issue_base
      FROM zc_goodsmovementbycharact
      WHERE PostingDate         BETWEEN @is_par-from_date AND @is_par-to_date
        AND Material            IN  @lr_material
        AND Plant               IN  @lr_plant
        AND StorageLocation     IN  @lr_storloc
        AND Batch               IN  @lr_batch
        AND CompanyCode         IN  @lr_company
        AND MaterialDocument    IN  @lr_valid_matdoc
        " Yêu cầu user 27/05/2026: chỉ lấy items có InventoryStockType khác rỗng.
        " StockType = '' (unrestricted use) vẫn được lấy vì SAP convention rỗng
        " trong CDS thường = unrestricted use; còn các giá trị khác là quality
        " inspection, blocked, etc.  Theo user mong muốn lọc bỏ rows trống —
        " thường là dummy / transfer reversal entries không có stock type.
        AND InventoryStockType  <> ''
      GROUP BY Material, Plant, StorageLocation, Batch, CompanyCode,
               MaterialDescription, MaterialBaseUnit
      INTO CORRESPONDING FIELDS OF TABLE @rt_agg.

  ENDMETHOD.


  METHOD read_material_descriptions.
    " Đọc Material Description từ I_ProductText cho các stock-only rows
    " (rows không có movement) hoặc rows mà LEFT JOIN trong CDS view bị miss.
    IF it_materials IS INITIAL.
      RETURN.
    ENDIF.

    SELECT Product     AS material,
           ProductName AS material_description
      FROM i_producttext
      FOR ALL ENTRIES IN @it_materials
      WHERE Product  = @it_materials-table_line
        AND Language = @sy-langu
      INTO TABLE @DATA(lt_raw).

    LOOP AT lt_raw INTO DATA(ls_raw).
      INSERT VALUE #( material             = ls_raw-material
                      material_description = ls_raw-material_description )
             INTO TABLE rt_desc.
    ENDLOOP.
  ENDMETHOD.


  METHOD read_primary_alt_units.
    " FS 2.4.6 — chọn alt unit có factor = Numerator/Denominator LỚN NHẤT.
    " Tie-break: AlternativeUnit alphabet (MIN).
    IF it_materials IS INITIAL.
      RETURN.
    ENDIF.

    SELECT Product             AS material,
           AlternativeUnit     AS alternative_unit,
           QuantityNumerator   AS quantity_numerator,
           QuantityDenominator AS quantity_denominator,
           BaseUnit            AS base_unit
      FROM i_productunitsofmeasure
      FOR ALL ENTRIES IN @it_materials
      WHERE Product = @it_materials-table_line
      INTO TABLE @DATA(lt_uom).

    TYPES: BEGIN OF ty_calc,
             material            TYPE matnr,
             alternative_unit    TYPE meins,
             quantity_numerator  TYPE zif_gm_by_charact_types_1=>qty_t,
             quantity_denominator TYPE zif_gm_by_charact_types_1=>qty_t,
             factor              TYPE zif_gm_by_charact_types_1=>factor_t,
           END OF ty_calc.
    DATA lt_calc TYPE STANDARD TABLE OF ty_calc.

    LOOP AT lt_uom INTO DATA(ls_uom).
      IF ls_uom-alternative_unit = ls_uom-base_unit.
        CONTINUE.
      ENDIF.
      IF ls_uom-quantity_denominator = 0.
        CONTINUE.
      ENDIF.
      DATA ls_calc TYPE ty_calc.
      ls_calc-material             = ls_uom-material.
      ls_calc-alternative_unit     = ls_uom-alternative_unit.
      ls_calc-quantity_numerator   = ls_uom-quantity_numerator.
      ls_calc-quantity_denominator = ls_uom-quantity_denominator.
      ls_calc-factor               = ls_uom-quantity_numerator / ls_uom-quantity_denominator.
      APPEND ls_calc TO lt_calc.
    ENDLOOP.

    SORT lt_calc BY material         ASCENDING
                    factor           DESCENDING
                    alternative_unit ASCENDING.

    LOOP AT lt_calc INTO DATA(ls_c).
      READ TABLE rt_alt_map WITH KEY material = ls_c-material TRANSPORTING NO FIELDS.
      IF sy-subrc <> 0.
        INSERT VALUE #( material             = ls_c-material
                        alternative_unit     = ls_c-alternative_unit
                        quantity_numerator   = ls_c-quantity_numerator
                        quantity_denominator = ls_c-quantity_denominator )
               INTO TABLE rt_alt_map.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.


  METHOD compute_alt_quantity.
    " FS 2.4.7 (V0.7.13) NEW: factor convention = base-per-alt.
    "   factor = số base unit / 1 alt unit (vd. 1 BAO = 1020 KG → factor=1020).
    "   alt_qty = base_qty / factor.
    IF iv_factor_b_per_a = 0.
      rv_alt_qty = 0.
      RETURN.
    ENDIF.
    rv_alt_qty = iv_base_qty / iv_factor_b_per_a.
  ENDMETHOD.


  METHOD read_batch_uom_cfg.
    " FS 2.4.7 (V0.7.13d).  Lọc is_active = 'X', characteristic không rỗng.
    " Trả list characteristic names (không phụ thuộc variant).
    SELECT characteristic
      FROM zgm_bch_uom_cf1
      WHERE is_active      = 'X'
        AND characteristic <> @space
      INTO TABLE @rt_cfg.
  ENDMETHOD.


  METHOD read_batch_factors.
    " FS 2.4.7 (V0.7.13).  Đọc giá trị CharcFromNumericValue của các
    " characteristic được khai trong it_batch_cfg, cho danh sách materials
    " trong it_materials.
    "
    " Output:  HASHED map (material, batch, alt_unit) → factor_b_per_a.
    "
    " Performance note: Query 1 lần qua ZC_Batch_Characteristic với FAE.  Sau đó
    " mapping characteristic → alt_unit ở ABAP.
    IF it_materials IS INITIAL OR it_batch_cfg IS INITIAL.
      RETURN.
    ENDIF.

    " Lấy list characteristic distinct từ config — build RANGE table
    " (ABAP Cloud strict SQL yêu cầu IN @itab phải là range table).
    " V0.7.13d: it_batch_cfg là STANDARD TABLE OF charc_name_t (elementary),
    " mỗi line là chính giá trị characteristic — không còn struct nữa.
    DATA lr_charc TYPE RANGE OF zif_gm_by_charact_types_1=>charc_name_t.
    LOOP AT it_batch_cfg INTO DATA(ls_cfg).
      IF NOT line_exists( lr_charc[ low = ls_cfg ] ).
        APPEND VALUE #( sign   = 'I'
                        option = 'EQ'
                        low    = ls_cfg ) TO lr_charc.
      ENDIF.
    ENDLOOP.

    " Query batch char values (FS 2.4.7 V0.7.13d).
    " View ZC_Batch_Characteristic là parameterized view, expose Material+
    " Plant+Batch + Characteristic + CharcFromNumericValue + CharcFromNumericValueUnit.
    " Plant key có thể '' (MCH1) hoặc giá trị (MCHA).
    " V0.7.13d: alt unit lấy từ CharcFromNumericValueUnit thay vì config mapping.
    SELECT bc~Material                  AS material,
           bc~Batch                     AS batch,
           bc~Characteristic            AS characteristic,
           bc~CharcFromNumericValue     AS factor_value,
           bc~CharcFromNumericValueUnit AS factor_unit
      FROM zc_batch_characteristic( p_keydate = @iv_key_date ) AS bc
      FOR ALL ENTRIES IN @it_materials
      WHERE bc~Material        = @it_materials-table_line
        AND bc~Characteristic IN @lr_charc
      INTO TABLE @DATA(lt_raw).

    " Populate rt_map: key = (material, batch, alt_unit từ factor_unit)
    LOOP AT lt_raw INTO DATA(ls_raw).
      IF ls_raw-factor_value IS INITIAL OR ls_raw-factor_value = 0.
        CONTINUE.
      ENDIF.
      IF ls_raw-factor_unit IS INITIAL.
        " Characteristic value không khai unit → không xác định được alt_unit
        " → skip (không build factor entry).
        CONTINUE.
      ENDIF.
      TRY.
          INSERT VALUE #( material         = ls_raw-material
                          batch            = ls_raw-batch
                          alternative_unit = ls_raw-factor_unit
                          factor_b_per_a   = ls_raw-factor_value )
                 INTO TABLE rt_map.
        CATCH cx_sy_itab_duplicate_key.
          " Đã có entry cho key này → skip (giữ first-seen)
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.


  METHOD resolve_factor_b_per_a.
    " Priority 1: Batch-specific factor từ classification (ZC_Batch_Characteristic)
    READ TABLE it_batch_map
      WITH KEY material         = iv_material
               batch            = iv_batch
               alternative_unit = iv_alt_unit
      ASSIGNING FIELD-SYMBOL(<bf>).
    IF sy-subrc = 0 AND <bf>-factor_b_per_a <> 0.
      rv_factor = <bf>-factor_b_per_a.
      RETURN.
    ENDIF.

    " Priority 2: Fallback material master (I_ProductUnitsOfMeasure)
    " factor base-per-alt = Numerator / Denominator
    IF iv_denominator <> 0.
      rv_factor = iv_numerator / iv_denominator.
    ELSE.
      rv_factor = 0.
    ENDIF.
  ENDMETHOD.


  METHOD format_alt_qty.
    " Format alt quantity as string.  Empty string khi material không có alt
    " unit conversion (iv_has_alt_unit = abap_false) → đáp ứng yêu cầu user
    " "để trống thay vì 0 dễ nhầm với số lượng bằng 0".
    IF iv_has_alt_unit = abap_false.
      CLEAR rv_str.
      RETURN.
    ENDIF.
    rv_str = |{ iv_qty SIGN = LEFT DECIMALS = 3 }|.
  ENDMETHOD.


  METHOD aggregate_by_run_mode.
    " Yêu cầu user 27/05/2026 (refactor V0.7.7):
    " V-mode collapse (Material+Plant) ĐÃ chuyển sang aggregate_by_visible —
    " để build_report_rows xử lý ở batch granularity trước, lookup chars
    " theo batch, RỒI mới collapse + clear batch ở aggregate_by_visible.
    " Method này giữ làm no-op (backward compat).
    RETURN.
  ENDMETHOD.


  METHOD aggregate_by_visible.
    " Yêu cầu user 27/05/2026 (V0.7.7): aggregate động theo cột visible.
    "
    " Logic:
    "   1. Lấy danh sách dim visible từ $select OData (it_visible — CamelCase).
    "   2. Convert sang lowercase concat (match field names trong response).
    "   3. Run Mode 'V': FORCE remove batch + storagelocation khỏi visible
    "      → đảm bảo Valuated Stock luôn collapse về Material+Plant level.
    "   4. (V0.7.8) BỎ mandatory dims — trust hoàn toàn $select của user.
    "      User hide cột Plant → backend nhận lt_requested_elem không có Plant
    "      → CLEAR ls_row-plant → COLLECT merge các row cùng material (khác plant).
    "   5. CLEAR line_key (safeguard — đã = 0 từ build_report_rows) + clear
    "      các dim field KHÔNG visible trong row.
    "   6. COLLECT — auto sum 8 numeric measure (opening/receipt/issue/closing
    "      base + alt qty), group theo các non-numeric field còn lại.
    "   7. line_key được assign sequential ở main select method (step 8b),
    "      KHÔNG assign ở đây.

    " ---- Build effective visible set (lowercase concat) ----
    DATA lt_vis_lc TYPE string_table.
    LOOP AT it_visible INTO DATA(lv_v).
      APPEND to_lower( CONV string( lv_v ) ) TO lt_vis_lc.
    ENDLOOP.

    " Yêu cầu user 27/05/2026 (V0.7.9): SAFETY cho empty $select.
    " Lý do: Fiori V4 lần Go đầu (variant load, navigation, v.v.) có thể
    " chưa xác định $select → lt_vis_lc rỗng → CLEAR tất cả dim → COLLECT
    " merge mọi row thành 1 ⇒ over-aggregate (user thấy "1 dòng lần Go đầu,
    " 2 dòng lần Go sau").
    " Fix: nếu lt_vis_lc rỗng → default coi TẤT CẢ dim đều visible (no clear).
    " Subsequent Go (sau khi user hide column) sẽ có $select thực → respect đúng.
    IF lines( lt_vis_lc ) = 0.
      lt_vis_lc = VALUE string_table(
        ( `material` )            ( `materialdescription` )
        ( `companycode` )         ( `plant` )
        ( `storagelocation` )     ( `batch` )
        ( `baseunit` )            ( `alternativeunit` )
        ( `characteristics01` )
        ( `characteristics02` )
        ( `characteristics03` )
        ( `characteristics04` )
        ( `characteristics05` )
        ( `characteristics06` )
        ( `characteristics07` )
        ( `characteristics08` )
        ( `characteristics09` )
        ( `characteristics10` )
        ( `characteristics11` )
        ( `characteristics12` )
        ( `characteristics13` )
        ( `characteristics14` )
        ( `characteristics15` )
        ( `characteristics16` )
        ( `characteristics17` )
        ( `characteristics18` )
        ( `characteristics19` )
        ( `characteristics20` )
        ( `characteristics21` )
        ( `characteristics22` )
        ( `characteristics23` )
        ( `characteristics24` )
        ( `characteristics25` )
        ( `characteristics26` )
        ( `characteristics27` )
        ( `characteristics28` )
        ( `characteristics29` )
        ( `characteristics30` )
        ( `characteristics31` )
        ( `characteristics32` )
        ( `characteristics33` )
        ( `characteristics34` )
        ( `characteristics35` )
        ( `characteristics36` )
        ( `characteristics37` )
        ( `characteristics38` )
        ( `characteristics39` )
        ( `characteristics40` )
        ( `characteristics41` )
        ( `characteristics42` )
        ( `characteristics43` )
        ( `characteristics44` )
        ( `characteristics45` )
        ( `characteristics46` )
        ( `characteristics47` )
        ( `characteristics48` )
        ( `characteristics49` )
        ( `characteristics50` )
        ( `characteristics51` )
        ( `characteristics52` )
        ( `characteristics53` )
        ( `characteristics54` )
        ( `characteristics55` )
        ( `characteristics56` )
        ( `characteristics57` )
        ( `characteristics58` )
        ( `characteristics59` )
        ( `characteristics60` )
        ( `characteristics61` )
        ( `characteristics62` )
        ( `characteristics63` )
        ( `characteristics64` )
        ( `characteristics65` )
        ( `characteristics66` )
        ( `characteristics67` )
        ( `characteristics68` )
        ( `characteristics69` )
        ( `characteristics70` )
        ( `characteristics71` )
        ( `characteristics72` )
        ( `characteristics73` )
        ( `characteristics74` )
        ( `characteristics75` )
        ( `characteristics76` )
        ( `characteristics77` )
        ( `characteristics78` )
        ( `characteristics79` )
        ( `characteristics80` )
        ( `characteristics81` )
        ( `characteristics82` )
        ( `characteristics83` )
        ( `characteristics84` )
        ( `characteristics85` )
        ( `characteristics86` )
        ( `characteristics87` )
        ( `characteristics88` )
        ( `characteristics89` )
        ( `characteristics90` )
        ( `characteristics91` )
        ( `characteristics92` )
        ( `characteristics93` )
        ( `characteristics94` )
        ( `characteristics95` )
        ( `characteristics96` )
        ( `characteristics97` )
        ( `characteristics98` )
        ( `characteristics99` )
      ).
    ENDIF.

    " V0.7.12: BỎ HiddenColsSignal/P_HiddenCols workaround.  V2 SmartTemplate
    " native support column-driven $select reduction qua attachUiStateChange
    " + rebindTable(true).  Backend chỉ cần dùng lt_visible (= it_visible từ
    " get_requested_elements) trực tiếp.

    " Run Mode 'V': bỏ batch + storagelocation khỏi visible
    " (force collapse — chars đã populate theo batch ở build_report_rows).
    " Apply SAU P_HiddenCols → V mode luôn collapse batch+storloc bất kể.
    IF is_par-run_mode = 'V'.
      DELETE lt_vis_lc WHERE table_line = 'batch'.
      DELETE lt_vis_lc WHERE table_line = 'storagelocation'.
    ENDIF.

    " Yêu cầu user 27/05/2026 (V0.7.8): KHÔNG còn mandatory dims.
    " Trust user hoàn toàn — họ ẩn cột nào thì sum trên cột đó.

    " ---- Map: lowercase concat (OData) ↔ snake_case (ty_report_row) ----
    TYPES: BEGIN OF ty_dim_map,
             lc TYPE string,
             sn TYPE string,
           END OF ty_dim_map.
    DATA lt_dim_map TYPE STANDARD TABLE OF ty_dim_map.
    lt_dim_map = VALUE #(
      ( lc = `material`            sn = `material` )
      ( lc = `materialdescription` sn = `material_description` )
      ( lc = `companycode`         sn = `company_code` )
      ( lc = `plant`               sn = `plant` )
      ( lc = `storagelocation`     sn = `storage_location` )
      ( lc = `batch`               sn = `batch` )
      ( lc = `baseunit`            sn = `base_unit` )
      ( lc = `alternativeunit`     sn = `alternative_unit` )
      ( lc = `characteristics01`   sn = `characteristics01` )
      ( lc = `characteristics02`   sn = `characteristics02` )
      ( lc = `characteristics03`   sn = `characteristics03` )
      ( lc = `characteristics04`   sn = `characteristics04` )
      ( lc = `characteristics05`   sn = `characteristics05` )
      ( lc = `characteristics06`   sn = `characteristics06` )
      ( lc = `characteristics07`   sn = `characteristics07` )
      ( lc = `characteristics08`   sn = `characteristics08` )
      ( lc = `characteristics09`   sn = `characteristics09` )
      ( lc = `characteristics10`   sn = `characteristics10` )
      ( lc = `characteristics11`   sn = `characteristics11` )
      ( lc = `characteristics12`   sn = `characteristics12` )
      ( lc = `characteristics13`   sn = `characteristics13` )
      ( lc = `characteristics14`   sn = `characteristics14` )
      ( lc = `characteristics15`   sn = `characteristics15` )
      ( lc = `characteristics16`   sn = `characteristics16` )
      ( lc = `characteristics17`   sn = `characteristics17` )
      ( lc = `characteristics18`   sn = `characteristics18` )
      ( lc = `characteristics19`   sn = `characteristics19` )
      ( lc = `characteristics20`   sn = `characteristics20` )
      ( lc = `characteristics21`   sn = `characteristics21` )
      ( lc = `characteristics22`   sn = `characteristics22` )
      ( lc = `characteristics23`   sn = `characteristics23` )
      ( lc = `characteristics24`   sn = `characteristics24` )
      ( lc = `characteristics25`   sn = `characteristics25` )
      ( lc = `characteristics26`   sn = `characteristics26` )
      ( lc = `characteristics27`   sn = `characteristics27` )
      ( lc = `characteristics28`   sn = `characteristics28` )
      ( lc = `characteristics29`   sn = `characteristics29` )
      ( lc = `characteristics30`   sn = `characteristics30` )
      ( lc = `characteristics31`   sn = `characteristics31` )
      ( lc = `characteristics32`   sn = `characteristics32` )
      ( lc = `characteristics33`   sn = `characteristics33` )
      ( lc = `characteristics34`   sn = `characteristics34` )
      ( lc = `characteristics35`   sn = `characteristics35` )
      ( lc = `characteristics36`   sn = `characteristics36` )
      ( lc = `characteristics37`   sn = `characteristics37` )
      ( lc = `characteristics38`   sn = `characteristics38` )
      ( lc = `characteristics39`   sn = `characteristics39` )
      ( lc = `characteristics40`   sn = `characteristics40` )
      ( lc = `characteristics41`   sn = `characteristics41` )
      ( lc = `characteristics42`   sn = `characteristics42` )
      ( lc = `characteristics43`   sn = `characteristics43` )
      ( lc = `characteristics44`   sn = `characteristics44` )
      ( lc = `characteristics45`   sn = `characteristics45` )
      ( lc = `characteristics46`   sn = `characteristics46` )
      ( lc = `characteristics47`   sn = `characteristics47` )
      ( lc = `characteristics48`   sn = `characteristics48` )
      ( lc = `characteristics49`   sn = `characteristics49` )
      ( lc = `characteristics50`   sn = `characteristics50` )
      ( lc = `characteristics51`   sn = `characteristics51` )
      ( lc = `characteristics52`   sn = `characteristics52` )
      ( lc = `characteristics53`   sn = `characteristics53` )
      ( lc = `characteristics54`   sn = `characteristics54` )
      ( lc = `characteristics55`   sn = `characteristics55` )
      ( lc = `characteristics56`   sn = `characteristics56` )
      ( lc = `characteristics57`   sn = `characteristics57` )
      ( lc = `characteristics58`   sn = `characteristics58` )
      ( lc = `characteristics59`   sn = `characteristics59` )
      ( lc = `characteristics60`   sn = `characteristics60` )
      ( lc = `characteristics61`   sn = `characteristics61` )
      ( lc = `characteristics62`   sn = `characteristics62` )
      ( lc = `characteristics63`   sn = `characteristics63` )
      ( lc = `characteristics64`   sn = `characteristics64` )
      ( lc = `characteristics65`   sn = `characteristics65` )
      ( lc = `characteristics66`   sn = `characteristics66` )
      ( lc = `characteristics67`   sn = `characteristics67` )
      ( lc = `characteristics68`   sn = `characteristics68` )
      ( lc = `characteristics69`   sn = `characteristics69` )
      ( lc = `characteristics70`   sn = `characteristics70` )
      ( lc = `characteristics71`   sn = `characteristics71` )
      ( lc = `characteristics72`   sn = `characteristics72` )
      ( lc = `characteristics73`   sn = `characteristics73` )
      ( lc = `characteristics74`   sn = `characteristics74` )
      ( lc = `characteristics75`   sn = `characteristics75` )
      ( lc = `characteristics76`   sn = `characteristics76` )
      ( lc = `characteristics77`   sn = `characteristics77` )
      ( lc = `characteristics78`   sn = `characteristics78` )
      ( lc = `characteristics79`   sn = `characteristics79` )
      ( lc = `characteristics80`   sn = `characteristics80` )
      ( lc = `characteristics81`   sn = `characteristics81` )
      ( lc = `characteristics82`   sn = `characteristics82` )
      ( lc = `characteristics83`   sn = `characteristics83` )
      ( lc = `characteristics84`   sn = `characteristics84` )
      ( lc = `characteristics85`   sn = `characteristics85` )
      ( lc = `characteristics86`   sn = `characteristics86` )
      ( lc = `characteristics87`   sn = `characteristics87` )
      ( lc = `characteristics88`   sn = `characteristics88` )
      ( lc = `characteristics89`   sn = `characteristics89` )
      ( lc = `characteristics90`   sn = `characteristics90` )
      ( lc = `characteristics91`   sn = `characteristics91` )
      ( lc = `characteristics92`   sn = `characteristics92` )
      ( lc = `characteristics93`   sn = `characteristics93` )
      ( lc = `characteristics94`   sn = `characteristics94` )
      ( lc = `characteristics95`   sn = `characteristics95` )
      ( lc = `characteristics96`   sn = `characteristics96` )
      ( lc = `characteristics97`   sn = `characteristics97` )
      ( lc = `characteristics98`   sn = `characteristics98` )
      ( lc = `characteristics99`   sn = `characteristics99` )
    ).

    " ---- Process rows: clear non-visible dims, COLLECT to aggregate ----
    DATA lt_agg TYPE zif_gm_by_charact_types_1=>tt_report_row.
    LOOP AT it_rows INTO DATA(ls_row).
      " line_key: build_report_rows đã KHÔNG assign (giữ '0000000000').
      " Do đó tất cả input rows đều có line_key=0 → không cản trở COLLECT
      " group theo các non-numeric field còn lại.
      " CLEAR ở đây làm safeguard phòng trường hợp ai đó add line_key về sau.
      CLEAR ls_row-line_key.

      LOOP AT lt_dim_map INTO DATA(ls_dim).
        IF NOT line_exists( lt_vis_lc[ table_line = ls_dim-lc ] ).
          ASSIGN COMPONENT ls_dim-sn OF STRUCTURE ls_row TO FIELD-SYMBOL(<fs>).
          IF sy-subrc = 0.
            CLEAR <fs>.
          ENDIF.
        ENDIF.
      ENDLOOP.

      " COLLECT — non-numeric fields = key (auto-group), numeric = sum.
      " 8 numeric measure: opening_stock_base, total_receipt_base,
      " total_issue_base, closing_stock_base, opening_stock_alt,
      " total_receipt_alt, total_issue_alt, closing_stock_alt.
      COLLECT ls_row INTO lt_agg.
    ENDLOOP.

    " Note: line_key sẽ được assign sequential ở FINAL step trong main select
    " method (sau aggregate + sort, trước paginate).  KHÔNG assign ở đây.

    rt_rows = lt_agg.
  ENDMETHOD.


  METHOD get_stock_snapshot.
    " Đọc tồn kho tại key date.  Đã thêm CompanyCode + MaterialBaseUnit vào
    " kết quả để build_report_rows có master data cho stock-only rows.
    DATA lr_material TYPE RANGE OF matnr.
    DATA lr_plant    TYPE RANGE OF werks_d.
    DATA lr_storloc  TYPE RANGE OF zif_gm_by_charact_types_1=>storloc_t.
    DATA lr_batch    TYPE RANGE OF zif_gm_by_charact_types_1=>batch_t.
    DATA lr_company  TYPE RANGE OF bukrs.

    LOOP AT it_material_range ASSIGNING FIELD-SYMBOL(<f>).
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_material.
    ENDLOOP.
    LOOP AT it_plant_range ASSIGNING <f>.
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_plant.
    ENDLOOP.
    LOOP AT it_storloc_range ASSIGNING <f>.
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_storloc.
    ENDLOOP.
    LOOP AT it_batch_range ASSIGNING <f>.
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_batch.
    ENDLOOP.
    LOOP AT it_company_range ASSIGNING <f>.
      APPEND VALUE #( sign = <f>-sign option = <f>-option
                      low  = <f>-low  high   = <f>-high ) TO lr_company.
    ENDLOOP.

    IF lr_material IS INITIAL.
      lr_material = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.
    IF lr_plant IS INITIAL.
      lr_plant    = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.
    IF lr_storloc IS INITIAL.
      lr_storloc  = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.
    IF lr_batch IS INITIAL.
      lr_batch    = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.
    IF lr_company IS INITIAL.
      lr_company  = VALUE #( ( sign = 'I' option = 'CP' low = '*' ) ).
    ENDIF.

    " ---- Run Mode 'V' — exclude plant đuôi 'K' (yêu cầu user 27/05/2026) ----
    " Plant xxxK là plant không có giá trị (no valuation) → khi tính
    " Opening/Closing Stock cho Valuated Stock thì loại bỏ.
    " Range thêm Exclude entry '*K' — sẽ apply trong Plant IN @lr_plant.
    IF is_par-run_mode = 'V'.
      APPEND VALUE #( sign = 'E' option = 'CP' low = '*K' ) TO lr_plant.
    ENDIF.

    " Base unit rows (MaterialBaseUnit = AlternativeUnit)
    SELECT
        stk~Product           AS material,
        stk~Plant             AS plant,
        stk~StorageLocation   AS storage_location,
        stk~Batch             AS batch,
        stk~CompanyCode       AS company_code,
        stk~MaterialBaseUnit  AS material_base_unit,
        SUM( stk~MatlWrhsStkQtyInMatlBaseUnit )  AS stock_qty_base,
        CAST( 0 AS QUAN( 13, 3 ) )               AS stock_qty_alt
      FROM i_matlstkatkeydateinaltuom( p_keydate = @iv_key_date ) AS stk
      WHERE stk~MaterialBaseUnit = stk~AlternativeUnit
        AND stk~Product         IN @lr_material
        AND stk~Plant           IN @lr_plant
        AND stk~StorageLocation IN @lr_storloc
        AND stk~Batch           IN @lr_batch
        AND stk~CompanyCode     IN @lr_company
      GROUP BY stk~Product, stk~Plant, stk~StorageLocation, stk~Batch,
               stk~CompanyCode, stk~MaterialBaseUnit
      INTO TABLE @DATA(lt_base).

    " Alt unit rows (MaterialBaseUnit <> AlternativeUnit)
    SELECT
        stk~Product           AS material,
        stk~Plant             AS plant,
        stk~StorageLocation   AS storage_location,
        stk~Batch             AS batch,
        SUM( stk~MatlWrhsStkQtyInAltUoM )        AS stock_qty_alt
      FROM i_matlstkatkeydateinaltuom( p_keydate = @iv_key_date ) AS stk
      WHERE stk~MaterialBaseUnit <> stk~AlternativeUnit
        AND stk~Product         IN @lr_material
        AND stk~Plant           IN @lr_plant
        AND stk~StorageLocation IN @lr_storloc
        AND stk~Batch           IN @lr_batch
        AND stk~CompanyCode     IN @lr_company
      GROUP BY stk~Product, stk~Plant, stk~StorageLocation, stk~Batch
      INTO TABLE @DATA(lt_alt).

    " Merge into rt_snap
    LOOP AT lt_base INTO DATA(ls_base).
      APPEND VALUE #( material           = ls_base-material
                      plant              = ls_base-plant
                      storage_location   = ls_base-storage_location
                      batch              = ls_base-batch
                      company_code       = ls_base-company_code
                      material_base_unit = ls_base-material_base_unit
                      stock_qty_base     = ls_base-stock_qty_base ) TO rt_snap.
    ENDLOOP.
    LOOP AT lt_alt INTO DATA(ls_alt).
      READ TABLE rt_snap ASSIGNING FIELD-SYMBOL(<x>)
        WITH KEY material         = ls_alt-material
                 plant            = ls_alt-plant
                 storage_location = ls_alt-storage_location
                 batch            = ls_alt-batch.
      IF sy-subrc = 0.
        <x>-stock_qty_alt = ls_alt-stock_qty_alt.
      ELSE.
        APPEND VALUE #( material         = ls_alt-material
                        plant            = ls_alt-plant
                        storage_location = ls_alt-storage_location
                        batch            = ls_alt-batch
                        stock_qty_alt    = ls_alt-stock_qty_alt ) TO rt_snap.
      ENDIF.
    ENDLOOP.

    " Yêu cầu user 27/05/2026 (refactor V0.7.7):
    " V-mode collapse to (Material, Plant) ĐÃ BỎ ở đây.  Stock snapshot luôn
    " trả về granularity (Material, Plant, StorLoc, Batch) → build_report_rows
    " lookup characteristics theo Batch đúng → sau đó aggregate_by_visible mới
    " collapse + clear batch/storloc cho V mode.
    " K-plant exclusion vẫn áp dụng ở tầng SELECT bên trên qua lr_plant range.

  ENDMETHOD.


  METHOD read_charc_config.
    SELECT column_position,
           class_type,
           characteristic,
           column_label
      FROM zgm_char_cfg
      WHERE config_variant = @iv_variant
        AND is_active      = 'X'
      ORDER BY column_position
      INTO TABLE @rt_cfg.
  ENDMETHOD.


  METHOD get_charc_value.
    DATA lv_result TYPE string.

    IF iv_class_type = '001'.
      " Product characteristic — ZC_Product_Characteristic (parameterized P_KeyDate)
      SELECT pc~CharcValue
        FROM zc_product_characteristic( p_keydate = @iv_key_date ) AS pc
        WHERE pc~Product        = @iv_material
          AND pc~Characteristic = @iv_charc_name
        INTO TABLE @DATA(lt_vals).
    ELSEIF iv_class_type = '023'.
      " Batch characteristic — ZC_Batch_Characteristic (parameterized P_KeyDate)
      IF iv_batch IS INITIAL.
        RETURN.
      ENDIF.
      SELECT bc~CharcValue
        FROM zc_batch_characteristic( p_keydate = @iv_key_date ) AS bc
        WHERE bc~Material       = @iv_material
          AND bc~Batch          = @iv_batch
          AND bc~Characteristic = @iv_charc_name
        INTO TABLE @lt_vals.
    ELSE.
      RETURN.
    ENDIF.

    LOOP AT lt_vals INTO DATA(ls_v).
      IF lv_result IS INITIAL.
        lv_result = ls_v-charcvalue.
      ELSE.
        lv_result = |{ lv_result }, { ls_v-charcvalue }|.
      ENDIF.
    ENDLOOP.

    rv_value = lv_result.
  ENDMETHOD.


  METHOD build_report_rows.
    " ---- 1) Collect all unique materials across movement + stock data ----
    DATA lt_mats TYPE zif_gm_by_charact_types_1=>tt_material.
    LOOP AT it_agg ASSIGNING FIELD-SYMBOL(<a1>).
      INSERT <a1>-material INTO TABLE lt_mats.
    ENDLOOP.
    LOOP AT it_opening ASSIGNING FIELD-SYMBOL(<m1>).
      INSERT <m1>-material INTO TABLE lt_mats.
    ENDLOOP.
    LOOP AT it_closing ASSIGNING FIELD-SYMBOL(<m2>).
      INSERT <m2>-material INTO TABLE lt_mats.
    ENDLOOP.
    SORT lt_mats.
    DELETE ADJACENT DUPLICATES FROM lt_mats.

    " ---- 2) Pre-read master data (descriptions, alt unit factors) ----
    DATA(lt_alt_map) = read_primary_alt_units( lt_mats ).
    DATA(lt_desc)    = read_material_descriptions( lt_mats ).

    " ---- 2b) FS 2.4.7 (V0.7.13d): pre-read batch-specific factors ----
    " Priority 1 source.  Key date = to_date của kỳ báo cáo (consistent với
    " characteristic value lookup).
    " V0.7.13d: config table zgm_bch_uom_cf1 chỉ list characteristic, không
    " phụ thuộc variant → read_batch_uom_cfg không cần param.
    DATA(lt_batch_uom_cfg) = read_batch_uom_cfg( ).
    DATA(lt_batch_factors) = read_batch_factors(
                               it_materials = lt_mats
                               it_batch_cfg = lt_batch_uom_cfg
                               iv_key_date  = is_par-to_date ).

    " LINE_KEY: KHÔNG assign ở đây — để '0000000000' cho mọi row.
    " Lý do: line_key luôn nằm trong $select (vì là key của Custom Entity),
    " nếu unique per row sẽ KHÔNG GROUP được khi COLLECT trong
    " aggregate_by_visible.  Line_key được assign sequential ở FINAL step
    " trong main select method (sau aggregate + sort, trước paginate).

    " ---- 3) Process movement-driven rows ----
    LOOP AT it_agg ASSIGNING FIELD-SYMBOL(<a>).

      DATA ls_row TYPE zif_gm_by_charact_types_1=>ty_report_row.
      CLEAR ls_row.

      ls_row-material             = <a>-material.
      ls_row-material_description = <a>-material_description.
      ls_row-company_code         = <a>-company_code.
      ls_row-plant                = <a>-plant.
      ls_row-storage_location     = <a>-storage_location.
      ls_row-batch                = <a>-batch.
      ls_row-base_unit            = <a>-material_base_unit.
      ls_row-total_receipt_base   = <a>-total_receipt_base.
      ls_row-total_issue_base     = <a>-total_issue_base.
      ls_row-from_date            = is_par-from_date.
      ls_row-to_date              = is_par-to_date.

      " Fallback: material_description từ I_ProductText nếu CDS join bị miss
      IF ls_row-material_description IS INITIAL.
        READ TABLE lt_desc WITH KEY material = <a>-material
                          ASSIGNING FIELD-SYMBOL(<d1>).
        IF sy-subrc = 0.
          ls_row-material_description = <d1>-material_description.
        ENDIF.
      ENDIF.

      " Alt unit enrichment (FS 2.4.7 V0.7.13)
      READ TABLE lt_alt_map WITH KEY material = <a>-material
                            ASSIGNING FIELD-SYMBOL(<alt>).
      IF sy-subrc = 0.
        ls_row-has_alt_unit     = abap_true.
        ls_row-alternative_unit = <alt>-alternative_unit.

        " Resolve factor base-per-alt: priority Batch → Material master fallback
        DATA(lv_factor) = resolve_factor_b_per_a(
                            iv_material    = <a>-material
                            iv_batch       = <a>-batch
                            iv_alt_unit    = <alt>-alternative_unit
                            it_batch_map   = lt_batch_factors
                            iv_numerator   = <alt>-quantity_numerator
                            iv_denominator = <alt>-quantity_denominator ).

        ls_row-total_receipt_alt = compute_alt_quantity(
                                     iv_base_qty       = <a>-total_receipt_base
                                     iv_factor_b_per_a = lv_factor ).
        ls_row-total_issue_alt   = compute_alt_quantity(
                                     iv_base_qty       = <a>-total_issue_base
                                     iv_factor_b_per_a = lv_factor ).
      ELSE.
        ls_row-has_alt_unit = abap_false.
        CLEAR: ls_row-alternative_unit,
               ls_row-total_receipt_alt,
               ls_row-total_issue_alt.
      ENDIF.

      " Opening stock
      READ TABLE it_opening ASSIGNING FIELD-SYMBOL(<op>)
        WITH KEY material         = <a>-material
                 plant            = <a>-plant
                 storage_location = <a>-storage_location
                 batch            = <a>-batch.
      IF sy-subrc = 0.
        ls_row-opening_stock_base = <op>-stock_qty_base.
        IF ls_row-has_alt_unit = abap_true.
          ls_row-opening_stock_alt = compute_alt_quantity(
                                       iv_base_qty       = <op>-stock_qty_base
                                       iv_factor_b_per_a = lv_factor ).
        ENDIF.
      ENDIF.

      " Closing stock
      READ TABLE it_closing ASSIGNING FIELD-SYMBOL(<cl>)
        WITH KEY material         = <a>-material
                 plant            = <a>-plant
                 storage_location = <a>-storage_location
                 batch            = <a>-batch.
      IF sy-subrc = 0.
        ls_row-closing_stock_base = <cl>-stock_qty_base.
        IF ls_row-has_alt_unit = abap_true.
          ls_row-closing_stock_alt = compute_alt_quantity(
                                       iv_base_qty       = <cl>-stock_qty_base
                                       iv_factor_b_per_a = lv_factor ).
        ENDIF.
      ELSE.
        " Fallback: Closing = Opening + Receipt - Issue
        ls_row-closing_stock_base = ls_row-opening_stock_base
                                   + ls_row-total_receipt_base
                                   - ls_row-total_issue_base.
        IF ls_row-has_alt_unit = abap_true.
          ls_row-closing_stock_alt = ls_row-opening_stock_alt
                                    + ls_row-total_receipt_alt
                                    - ls_row-total_issue_alt.
        ENDIF.
      ENDIF.

      " Characteristics pivot
      LOOP AT it_charc_cfg ASSIGNING FIELD-SYMBOL(<cfg>).
        DATA(lv_val) = get_charc_value(
                         iv_material   = <a>-material
                         iv_batch      = <a>-batch
                         iv_class_type = <cfg>-class_type
                         iv_charc_name = <cfg>-characteristic
                         iv_key_date   = is_par-to_date ).
        " Dynamic pivot: component CHARACTERISTICS + 2-digit column_position
        " (N(2)); supports up to 99 columns.
        ASSIGN COMPONENT |CHARACTERISTICS{ <cfg>-column_position WIDTH = 2 PAD = '0' }|
               OF STRUCTURE ls_row TO FIELD-SYMBOL(<fs_ch1>).
        IF sy-subrc = 0.
          <fs_ch1> = lv_val.
        ENDIF.
      ENDLOOP.

      APPEND ls_row TO rt_rows.
    ENDLOOP.

    " ---- 4) Stock-only rows (material có tồn nhưng không có movement) ----
    LOOP AT it_opening ASSIGNING <op>.
      READ TABLE it_agg TRANSPORTING NO FIELDS
        WITH KEY material         = <op>-material
                 plant            = <op>-plant
                 storage_location = <op>-storage_location
                 batch            = <op>-batch.
      IF sy-subrc <> 0.

        DATA ls_extra TYPE zif_gm_by_charact_types_1=>ty_report_row.
        CLEAR ls_extra.
        " line_key intentionally left '0000000000' (assigned at final step).
        ls_extra-material           = <op>-material.
        ls_extra-plant              = <op>-plant.
        ls_extra-storage_location   = <op>-storage_location.
        ls_extra-batch              = <op>-batch.
        ls_extra-company_code       = <op>-company_code.
        ls_extra-base_unit          = <op>-material_base_unit.
        ls_extra-opening_stock_base = <op>-stock_qty_base.
        ls_extra-closing_stock_base = <op>-stock_qty_base.
        ls_extra-from_date          = is_par-from_date.
        ls_extra-to_date            = is_par-to_date.

        " Material description từ master data lookup
        READ TABLE lt_desc WITH KEY material = <op>-material
                          ASSIGNING FIELD-SYMBOL(<d2>).
        IF sy-subrc = 0.
          ls_extra-material_description = <d2>-material_description.
        ENDIF.

        " Alt unit enrichment (FS 2.4.7 V0.7.13)
        READ TABLE lt_alt_map WITH KEY material = <op>-material
                              ASSIGNING FIELD-SYMBOL(<alt2>).
        IF sy-subrc = 0.
          ls_extra-has_alt_unit     = abap_true.
          ls_extra-alternative_unit = <alt2>-alternative_unit.
          DATA(lv_factor2) = resolve_factor_b_per_a(
                               iv_material    = <op>-material
                               iv_batch       = <op>-batch
                               iv_alt_unit    = <alt2>-alternative_unit
                               it_batch_map   = lt_batch_factors
                               iv_numerator   = <alt2>-quantity_numerator
                               iv_denominator = <alt2>-quantity_denominator ).
          ls_extra-opening_stock_alt = compute_alt_quantity(
                                         iv_base_qty       = <op>-stock_qty_base
                                         iv_factor_b_per_a = lv_factor2 ).
          ls_extra-closing_stock_alt = ls_extra-opening_stock_alt.
        ELSE.
          ls_extra-has_alt_unit = abap_false.
        ENDIF.

        " Characteristics pivot (cũng cần cho stock-only rows)
        LOOP AT it_charc_cfg ASSIGNING <cfg>.
          DATA(lv_val2) = get_charc_value(
                            iv_material   = <op>-material
                            iv_batch      = <op>-batch
                            iv_class_type = <cfg>-class_type
                            iv_charc_name = <cfg>-characteristic
                            iv_key_date   = is_par-to_date ).
          ASSIGN COMPONENT |CHARACTERISTICS{ <cfg>-column_position WIDTH = 2 PAD = '0' }|
                 OF STRUCTURE ls_extra TO FIELD-SYMBOL(<fs_ch2>).
          IF sy-subrc = 0.
            <fs_ch2> = lv_val2.
          ENDIF.
        ENDLOOP.

        APPEND ls_extra TO rt_rows.
      ENDIF.
    ENDLOOP.

    " ---- 5) Clean-up: bỏ rows không hợp lệ (yêu cầu user 27/05/2026) ----
    " (a) Bỏ row không có Material (data corrupt từ source CDS / stock snapshot
    "     hoặc plant transfer reverse entries không gắn Material).
    " (b) Bỏ row có TẤT CẢ qty (opening/receipt/issue/closing base) = 0 — row
    "     không mang thông tin di chuyển hay tồn → không cần hiển thị.
    DELETE rt_rows WHERE material IS INITIAL
                      OR ( opening_stock_base = 0
                       AND total_receipt_base = 0
                       AND total_issue_base   = 0
                       AND closing_stock_base = 0 ).
  ENDMETHOD.


  METHOD map_to_response.
    " Format alt quantities as strings (empty khi has_alt_unit = abap_false).
    rt_resp = VALUE #(
      FOR <r> IN it_rows
      ( linekey                = <r>-line_key
        material               = <r>-material
        materialdescription    = <r>-material_description
        companycode            = <r>-company_code
        plant                  = <r>-plant
        storagelocation        = <r>-storage_location
        batch                  = <r>-batch
        openingstockbase       = <r>-opening_stock_base
        totalreceiptbase       = <r>-total_receipt_base
        totalissuebase         = <r>-total_issue_base
        closingstockbase       = <r>-closing_stock_base
        baseunit               = <r>-base_unit
        openingstockalt        = format_alt_qty( iv_qty = <r>-opening_stock_alt
                                                 iv_has_alt_unit = <r>-has_alt_unit )
        totalreceiptalt        = format_alt_qty( iv_qty = <r>-total_receipt_alt
                                                 iv_has_alt_unit = <r>-has_alt_unit )
        totalissuealt          = format_alt_qty( iv_qty = <r>-total_issue_alt
                                                 iv_has_alt_unit = <r>-has_alt_unit )
        closingstockalt        = format_alt_qty( iv_qty = <r>-closing_stock_alt
                                                 iv_has_alt_unit = <r>-has_alt_unit )
        alternativeunit        = <r>-alternative_unit
        characteristics01      = <r>-characteristics01
        characteristics02      = <r>-characteristics02
        characteristics03      = <r>-characteristics03
        characteristics04      = <r>-characteristics04
        characteristics05      = <r>-characteristics05
        characteristics06      = <r>-characteristics06
        characteristics07      = <r>-characteristics07
        characteristics08      = <r>-characteristics08
        characteristics09      = <r>-characteristics09
        characteristics10      = <r>-characteristics10
        characteristics11      = <r>-characteristics11
        characteristics12      = <r>-characteristics12
        characteristics13      = <r>-characteristics13
        characteristics14      = <r>-characteristics14
        characteristics15      = <r>-characteristics15
        characteristics16      = <r>-characteristics16
        characteristics17      = <r>-characteristics17
        characteristics18      = <r>-characteristics18
        characteristics19      = <r>-characteristics19
        characteristics20      = <r>-characteristics20
        characteristics21      = <r>-characteristics21
        characteristics22      = <r>-characteristics22
        characteristics23      = <r>-characteristics23
        characteristics24      = <r>-characteristics24
        characteristics25      = <r>-characteristics25
        characteristics26      = <r>-characteristics26
        characteristics27      = <r>-characteristics27
        characteristics28      = <r>-characteristics28
        characteristics29      = <r>-characteristics29
        characteristics30      = <r>-characteristics30
        characteristics31      = <r>-characteristics31
        characteristics32      = <r>-characteristics32
        characteristics33      = <r>-characteristics33
        characteristics34      = <r>-characteristics34
        characteristics35      = <r>-characteristics35
        characteristics36      = <r>-characteristics36
        characteristics37      = <r>-characteristics37
        characteristics38      = <r>-characteristics38
        characteristics39      = <r>-characteristics39
        characteristics40      = <r>-characteristics40
        characteristics41      = <r>-characteristics41
        characteristics42      = <r>-characteristics42
        characteristics43      = <r>-characteristics43
        characteristics44      = <r>-characteristics44
        characteristics45      = <r>-characteristics45
        characteristics46      = <r>-characteristics46
        characteristics47      = <r>-characteristics47
        characteristics48      = <r>-characteristics48
        characteristics49      = <r>-characteristics49
        characteristics50      = <r>-characteristics50
        characteristics51      = <r>-characteristics51
        characteristics52      = <r>-characteristics52
        characteristics53      = <r>-characteristics53
        characteristics54      = <r>-characteristics54
        characteristics55      = <r>-characteristics55
        characteristics56      = <r>-characteristics56
        characteristics57      = <r>-characteristics57
        characteristics58      = <r>-characteristics58
        characteristics59      = <r>-characteristics59
        characteristics60      = <r>-characteristics60
        characteristics61      = <r>-characteristics61
        characteristics62      = <r>-characteristics62
        characteristics63      = <r>-characteristics63
        characteristics64      = <r>-characteristics64
        characteristics65      = <r>-characteristics65
        characteristics66      = <r>-characteristics66
        characteristics67      = <r>-characteristics67
        characteristics68      = <r>-characteristics68
        characteristics69      = <r>-characteristics69
        characteristics70      = <r>-characteristics70
        characteristics71      = <r>-characteristics71
        characteristics72      = <r>-characteristics72
        characteristics73      = <r>-characteristics73
        characteristics74      = <r>-characteristics74
        characteristics75      = <r>-characteristics75
        characteristics76      = <r>-characteristics76
        characteristics77      = <r>-characteristics77
        characteristics78      = <r>-characteristics78
        characteristics79      = <r>-characteristics79
        characteristics80      = <r>-characteristics80
        characteristics81      = <r>-characteristics81
        characteristics82      = <r>-characteristics82
        characteristics83      = <r>-characteristics83
        characteristics84      = <r>-characteristics84
        characteristics85      = <r>-characteristics85
        characteristics86      = <r>-characteristics86
        characteristics87      = <r>-characteristics87
        characteristics88      = <r>-characteristics88
        characteristics89      = <r>-characteristics89
        characteristics90      = <r>-characteristics90
        characteristics91      = <r>-characteristics91
        characteristics92      = <r>-characteristics92
        characteristics93      = <r>-characteristics93
        characteristics94      = <r>-characteristics94
        characteristics95      = <r>-characteristics95
        characteristics96      = <r>-characteristics96
        characteristics97      = <r>-characteristics97
        characteristics98      = <r>-characteristics98
        characteristics99      = <r>-characteristics99
        fromdate               = <r>-from_date
        todate                 = <r>-to_date ) ).
  ENDMETHOD.
ENDCLASS.
