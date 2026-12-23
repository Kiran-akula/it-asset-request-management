CLASS lhc_Request DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR Request RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Request RESULT result.

    METHODS earlynumbering_create FOR NUMBERING
      IMPORTING entities FOR CREATE Request.

    METHODS earlynumbering_cba_Items FOR NUMBERING
      IMPORTING entities FOR CREATE Request\_Items.

    METHODS setInitialValues FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Request~setInitialValues.

    METHODS submitRequest FOR MODIFY
      IMPORTING keys FOR ACTION Request~submitRequest RESULT result.

ENDCLASS.

CLASS lhc_Request IMPLEMENTATION.
**********AUTHORIZATION**********
  METHOD get_instance_authorizations.
    READ ENTITIES OF zi_it_asset_request819 in LOCAL MODE
      ENTITY request
      fields ( RequesterId ) with CORRESPONDING #( keys )
      RESULT data(requests).
    data(current_user) = cl_abap_context_info=>get_user_technical_name( ).
    loop at requests into data(ls_req).
      data(lv_auth) = cond #( WHEN ls_req-RequesterId is not initial and ls_req-RequesterId <> current_user
                              then if_abap_behv=>auth-unauthorized
                              else if_abap_behv=>auth-allowed ).
      APPEND value #( %tky = ls_req-%tky
                      %update = lv_auth
                      %delete = lv_auth
*                     %action-submitRequest = lv_auth
                    ) TO Result.
      if lv_auth = if_abap_behv=>auth-unauthorized.
        append value #( %tky = ls_req-%tky
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error
                                                      text = 'You are not authorized.' )
                      ) TO reported-request.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
**********AUTHORIZATION METHOD END**********
**********Instance Features**********
  METHOD get_instance_features.
    read ENTITIES OF zi_it_asset_request819 in local mode
      ENTITY request
      all fields
      with CORRESPONDING #( keys )
      RESULT data(requests).
    data(current_user) = cl_abap_context_info=>get_user_technical_name( ).
    loop at requests into data(ls_req).
      data(is_submitted) = xsdbool( ls_req-Status = 'SUBMITTED' ).
      data(is_not_owner) = xsdbool( ls_req-RequesterId is not initial and ls_req-RequesterId <> current_user ).
      data(is_disabled) = xsdbool( is_submitted = abap_true or is_not_owner = abap_true ).
      append value #(
        %tky = ls_req-%tky
        %update = COND #( when is_submitted = abap_true then if_abap_behv=>fc-o-disabled
                          else if_abap_behv=>fc-o-enabled )
        %delete = COND #( when is_submitted = abap_true then if_abap_behv=>fc-o-disabled
                          else if_abap_behv=>fc-o-enabled )
        %assoc-_Items = COND #( when is_submitted = abap_true then if_abap_behv=>fc-o-disabled
                                else if_abap_behv=>fc-o-enabled )
        %action-submitRequest = COND #( when ls_req-Status = 'SUBMITTED' then if_abap_behv=>fc-o-disabled else if_abap_behv=>fc-o-enabled )
        %action-Edit = COND #( when is_submitted = abap_true then if_abap_behv=>fc-o-disabled
                               else if_abap_behv=>fc-o-enabled ) ) TO result.
    ENDLOOP.
  ENDMETHOD.
**********Early Numbering for Request Id**********
  METHOD earlynumbering_create.
    data : lv_max_num type i.
    SELECT MAX( request_id ) from zit_asset_hdr819 into @data(lv_max_active).
    SELECT MAX( request_id ) from zit_asset_hdr19d into @data(lv_max_draft).
    data(lv_max_char) = COND #( when lv_max_active > lv_max_draft then lv_max_active else lv_max_draft ).
    if lv_max_char is initial.
      lv_max_num = '100000'.
    else.
      lv_max_num = lv_max_char.
    endif.
    loop at entities into data(entity).
      lv_max_num += 1.
      append value #( %cid = entity-%cid
                      %is_draft = entity-%is_draft
                      RequestId = |{ lv_max_num }| ) to mapped-request.
    endloop.
  ENDMETHOD.
**********Early Numbering for Item Id**********
  METHOD earlynumbering_cba_Items.
    READ ENTITIES OF zi_it_asset_request819 in local mode
      entity request by \_Items
      fields ( ItemId )
      with CORRESPONDING #( entities )
      result data(lt_existing_items).
    loop at entities into data(ls_entity).
      data(lv_max_item) = 0.
      loop at lt_existing_items into data(ls_item) where RequestId = ls_entity-RequestId.
        if ls_item-ItemId > lv_max_item.
          lv_max_item = ls_item-ItemId.
        endif.
      endloop.
      loop at ls_entity-%target into data(ls_target).
        lv_max_item += 10.
        append value #( %cid = ls_target-%cid
                        %is_draft = ls_target-%is_draft
                        RequestId = ls_entity-RequestId
                        ItemId = |{ lv_max_item WIDTH = 6 PAD = '0' }| ) to mapped-item.
      endloop.
    endloop.
  ENDMETHOD.
********** Setting initial values for some fields based on user information automatically**********
  METHOD setInitialValues.
    READ ENTITIES OF zi_it_asset_request819 in LOCAL MODE
      ENTITY request
      fields ( RequesterId RequestDate Status )
      with CORRESPONDING #( keys )
      RESULT data(requests).
    data(current_user) = cl_abap_context_info=>get_user_technical_name( ).
    data(current_date) = cl_abap_context_info=>get_system_date( ).
    modify entities of zi_it_asset_request819 in LOCAL MODE
      entity request
      update fields ( RequesterId RequestDate Status )
      with value #( for req in requests (
        %tky = req-%tky
        RequesterId = COND #( when req-RequesterId is initial then current_user else req-RequesterId )
        RequestDate = COND #( when req-RequestDate is initial then current_date else req-RequestDate )
        Status = COND #( when req-Status is initial then 'DRAFT' else req-Status )
      ) ).
  ENDMETHOD.
**********Submit Button Actions and Validations**********
  METHOD submitRequest.
    read ENTITIES OF zi_it_asset_request819 in local mode
      entity request
      ALL FIELDS WITH CORRESPONDING #( keys )
      result data(requests).
    read ENTITIES OF zi_it_asset_request819 in local mode
      entity request by \_Items
      ALL FIELDS WITH CORRESPONDING #( keys )
      result data(items).
    data(current_user) = cl_abap_context_info=>get_user_technical_name( ).
    loop at requests into data(ls_req).
      if ls_req-RequesterId is not initial and to_upper( ls_req-RequesterId ) <> to_upper( current_user ).
        append value #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = 'You are not authorized to modify this request.'
                               ) ) to reported-request.
        append value #( %tky = ls_req-%tky
                        %param = CORRESPONDING #( ls_req ) ) to result.
        CONTINUE.
      ENDIF.

      if ls_req-Description is initial.
*       append value #( %tky = ls_req-%tky ) TO failed-request.
        append value #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = 'Header Description missing.'
                               ) ) to reported-request.
        append value #( %tky = ls_req-%tky
                        %param = CORRESPONDING #( ls_req ) ) to result.
        CONTINUE.
      ENDIF.
      if not line_exists( items[ RequestId = ls_req-RequestId ] ).
        append value #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = 'Mandatory info missing.'
                               ) ) to reported-request.
        append value #( %tky = ls_req-%tky
                        %param = CORRESPONDING #( ls_req ) ) to result.
        CONTINUE.
      ENDIF.
      data(lv_item_error) = abap_false.
      data(lv_error_text) = ||.
      loop at items into data(ls_item) where RequestId = ls_req-RequestId.
        if ls_item-AssetType is initial.
          lv_item_error = abap_true.
          lv_error_text = 'Asset type is mandatory'.
          exit.
        elseif ls_item-Quantity <= 0.
          lv_item_error = abap_true.
          lv_error_text = 'Quantity must be greater than 0'.
          exit.
        elseif ls_item-Justification is initial.
          lv_item_error = abap_true.
          lv_error_text = 'Justification is mandatory'.
          exit.
        endif.
      endloop.
      if lv_item_error = abap_true.
        APPEND value #( %tky = ls_req-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = lv_error_text ) ) to reported-request.
        append value #( %tky = ls_req-%tky
                        %param = CORRESPONDING #( ls_req ) ) to result.
        CONTINUE.
      ENDIF.
      modify entities of zi_it_asset_request819 in local mode
        entity request
        update fields ( Status )
        with value #( ( %tky = ls_req-%tky Status = 'SUBMITTED' ) ).
      append value #( %tky = ls_req-%tky
                      %param = CORRESPONDING #( ls_req ) ) to result.
      if ls_req-%is_draft = if_abap_behv=>mk-on.
        modify entities of zi_it_asset_request819 in local mode
          entity request
          EXECUTE Activate from value #( ( %key = ls_req-%key ) )
          failed data(act_failed) reported data(act_reported).
      endif.
      read entities of zi_it_asset_request819 in local mode
        entity request
        ALL FIELDS with VALUE #( ( %key = ls_req-%key
                                   %is_draft = if_abap_behv=>mk-off ) )
        RESULT data(updated_requests).
      APPEND value #( %tky = ls_req-%tky
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-success
                               text = |Your request has been submitted!| ) ) to reported-request.
    endloop.
  ENDMETHOD.
ENDCLASS.
**********LOCAL CLASS for ITEMS**********
CLASS lhc_Item DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Item RESULT result.

    METHODS validateAssetType FOR VALIDATE ON SAVE
      IMPORTING keys FOR Item~validateAssetType.

    METHODS validateJustification FOR VALIDATE ON SAVE
      IMPORTING keys FOR Item~validateJustification.

    METHODS validateQuantity FOR VALIDATE ON SAVE
      IMPORTING keys FOR Item~validateQuantity.

ENDCLASS.

CLASS lhc_Item IMPLEMENTATION.
**********Instance features for submission after asset item record created**********
  METHOD get_instance_features.
    READ ENTITIES OF zi_it_asset_request819 in local mode
      entity Item by \_Header
      fields ( Status )
      with CORRESPONDING #( keys )
      RESULT data(headers).
    loop at keys into data(key).
      read table headers with key RequestId = key-RequestId into data(ls_hdr).
      data(is_sub) = xsdbool( sy-subrc = 0 and ls_hdr-Status = 'SUBMITTED' ).
      append value #(
        %tky = key-%tky
        %update = COND #( when is_sub = abap_true then if_abap_behv=>fc-o-disabled else if_abap_behv=>fc-o-enabled )
        %delete = COND #( when is_sub = abap_true then if_abap_behv=>fc-o-disabled else if_abap_behv=>fc-o-enabled )
      ) TO result.
    ENDLOOP.
  ENDMETHOD.
**********Validating asset type on save**********
  METHOD validateAssetType.
    read entities of zi_it_asset_request819 in local mode
      entity Item
      fields ( AssetType )
      with CORRESPONDING #( keys )
      result data(items).
    loop at items into data(item).
      if item-AssetType is INITIAL.
        APPEND value #( %tky = item-%tky ) to failed-item.
        APPEND value #( %tky = item-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = 'Asset type is mandatory.' )
                        %element-assettype = if_abap_behv=>mk-on ) TO reported-item.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
**********Validating asset type on save**********
  METHOD validateJustification.
    read entities of zi_it_asset_request819 in local mode
      entity Item
      fields ( Justification )
      with CORRESPONDING #( keys )
      result data(items).
    loop at items into data(item).
      if item-Justification is INITIAL.
        APPEND value #( %tky = item-%tky ) to failed-item.
        append value #( %tky = item-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = 'Justification is mandatory.' )
                        %element-assettype = if_abap_behv=>mk-on ) TO reported-item.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
**********Validating Quantity on save**********
  METHOD validateQuantity.
    read entities of zi_it_asset_request819 in local mode
      entity Item
      fields ( Quantity )
      with CORRESPONDING #( keys )
      result data(items).
    loop at items into data(item).
      if item-Quantity <= 0.
        APPEND value #( %tky = item-%tky ) to failed-item.
        append value #( %tky = item-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text = 'Quantity must be greater than 0.' )
                        %element-assettype = if_abap_behv=>mk-on ) TO reported-item.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.
