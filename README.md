# IT Asset Request Management — SAP RAP & Fiori Elements

An enterprise self-service **IT Asset Request Management** application built on **SAP S/4HANA** using the **ABAP RESTful Application Programming Model (RAP)** (Managed Business Object with Draft) and consumed via an **OData V4 SAP Fiori Elements** frontend.

## Project Details

| Field | Value |
| :--- | :--- |
| **Project Title** | IT Asset Request Management |
| **Topics** | ABAP, CDS, SAP RAP / Fiori Elements |

## Architecture Overview

```mermaid
flowchart TD
    UI["SAP Fiori Elements (List Report / Object Page)"] --> SB["Service Binding: ZUI_IT_ASSET_SB (OData V4 - UI)"]
    SB --> SD["Service Definition: ZUI_IT_ASSET"]
    SD --> ZC["Projection Views: ZC_IT_ASSET_REQUEST / ZC_IT_ASSET_ITEM"]
    ZC --> MDE["Metadata Extensions: ZC_IT_ASSETREQ_MDE / ZC_IT_ASSETITEM_MDE"]
    ZC --> BDEF["Managed RAP BO with Draft: ZI_IT_ASSET_REQUEST"]
    BDEF --> BP["Behavior Pool: ZBP_I_IT_ASSET_REQUEST"]
    BDEF --> ZI["Interface Views: ZI_IT_ASSET_REQUEST / ZI_IT_ASSET_ITEM"]
    ZI --> DB["Tables: ZIT_ASSET_HDR / ZIT_ASSET_ITEM (+ Draft Tables)"]
```

## Technical Flow

The application models a **1:N composition** linking a root Request Header entity (`ZI_IT_ASSET_REQUEST`) to child Asset Items (`ZI_IT_ASSET_ITEM`), exposed through CDS projection views and UI metadata extensions:

- **Early Numbering**: Generates sequential Request IDs (checking both active and draft tables) and child Item IDs (`000010`, `000020`, ...).
- **Determinations**: `setInitialValues` automatically derives `RequesterId`, `RequestDate`, and initial `DRAFT` status on creation using `cl_abap_context_info`.
- **Validations**: Enforces mandatory Asset Type (`validateAssetType`), `Quantity > 0` (`validateQuantity`), and mandatory Justification (`validateJustification`) on save and during draft `Prepare`.
- **Custom Action (`submitRequest`)**: Validates ownership, header description, item presence, and item completeness before transitioning status from `DRAFT` to `SUBMITTED` and activating the draft.
- **Dynamic Feature Control**: Locks `SUBMITTED` requests (header updates, deletes, submit action, item creation via `_Items`, and child item edits/deletes).
- **Instance Authorization**: Restricts modifications so employees can only maintain their own requests.
- **Value Help**: `AssetType` uses `ZI_IT_ASSETTYPE` for dropdown selection.

## Repository Structure

```text
it-asset-request-management-rap/
├── README.md
└── src/
    ├── tabl/
    │   ├── zit_asset_hdr.ddic.sql
    │   └── zit_asset_item.ddic.sql
    ├── ddls/
    │   ├── zi_it_asset_request.ddls.asddls
    │   ├── zc_it_asset_request.ddls.asddls
    │   ├── zi_it_asset_item.ddls.asddls
    │   └── zc_it_asset_item.ddls.asddls
    ├── bdef/
    │   ├── zi_it_asset_request.bdef.asbdef
    │   └── zc_it_asset_request.bdef.asbdef
    ├── ddlx/
    │   ├── zc_it_assetreq_mde.ddlx.asddlxs
    │   └── zc_it_assetitem_mde.ddlx.asddlxs
    ├── clas/
    │   └── zbp_i_it_asset_request.clas.locals_imp.abap
    └── srvd/
        └── zui_it_asset.srvd.assrvd
```

## SAP Objects Created

| Object Name | Type | Description |
| :--- | :--- | :--- |
| `ZIT_ASSET_HDR` | Database Table | Stores asset request header data. |
| `ZIT_ASSET_ITEM` | Database Table | Stores asset request items linked to the header. |
| `ZI_IT_ASSET_REQUEST` | CDS View Entity | Root interface entity for the asset request. |
| `ZI_IT_ASSET_ITEM` | CDS View Entity | Child interface entity linked to the root. |
| `ZC_IT_ASSET_REQUEST` | CDS Projection View | Root projection entity exposed for consumption. |
| `ZC_IT_ASSET_ITEM` | CDS Projection View | Child projection entity exposed with the root. |
| `ZI_IT_ASSET_REQUEST` | BDEF | Base managed behavior definition with draft. |
| `ZC_IT_ASSET_REQUEST` | BDEF Projection | Behavior definition projection. |
| `ZBP_I_IT_ASSET_REQUEST` | Implementation Class | Behavior pool (`lhc_Request` and `lhc_Item`). |
| `ZUI_IT_ASSET` | Service Definition | Exposes `AssetRequest`, `AssetItem`, and `AssetType`. |
| `ZUI_IT_ASSET_SB` | Service Binding | Publishes the `OData V4 - UI` service (`1.0.0`). |
