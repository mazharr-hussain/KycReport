# Reference Data

COMMON component, module Reference Data (feature code `LOOKUPS`, shown as "Reference Data").

## Purpose
Lists of values (lookups) used across the applications, and the value sets and descriptive flexfields that build on them.

## Usage
Pages 101 / 102: lookup types and their values. Pages 150 / 151 (value sets) and 152 / 153 (descriptive flexfields, contexts, segments).

## Benefit
Lists of values are data, maintained from the console, with translations and levels; extra fields on a record need no database change.

## Depends on (objects of these components are named in its files)
applications, attachments, communications, integrations, platform, security, workflow

## Used by (COMMON components)
applications, attachments, communications, integrations, platform, security, workflow

## Installation requirements
COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema).

## Application objects
### Pages
- 101 Lookups (`pages/p00101-lookups.apx`)
- 102 Lookup Type (`pages/p00102-lookup-type.apx`)
- 150 Value Sets (`pages/p00150-value-sets.apx`)
- 151 Value Set (`pages/p00151-value-set.apx`)
- 152 Descriptive Flexfields (`pages/p00152-descriptive-flexfields.apx`)
- 153 Descriptive Flexfield (`pages/p00153-descriptive-flexfield.apx`)

### Shared components
- `shared-components/lovs/lov-df-default-type.apx`, `lov-jurisdiction.apx` (also used by KYC), `lov-value-sets.apx`, `lov-vs-format-type.apx`, `lov-vs-validation-type.apx`

## Database objects (schema XXFUSION)
- tables: `XXFND_DF_CONTEXTS`, `XXFND_DF_FLEXFIELDS`, `XXFND_DF_SEGMENTS`, `XXFND_LOOKUP_TYPES`, `XXFND_LOOKUP_VALUES`, `XXFND_VALUE_SETS`
- views: `XXFND_DF_CONTEXTS_VL`, `XXFND_DF_SEGMENTS_VL`, `XXFND_LOOKUP_VALUES_VL`
- packages: `XXFND_DFF_PKG`, `XXFND_DFF_SETUP_PKG`, `XXFND_LOOKUP_PKG`
- triggers: `XXFND_DF_CONTEXTS_PROTECT`, `XXFND_DF_FLEXFIELDS_CHK`, `XXFND_DF_SEGMENTS_CHK`, `XXFND_LOOKUP_VALUES_LVL`

## Roles and privileges
Privileges `LOOKUPS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature; VIEW opens its pages, CREATE adds, MANAGE changes and deletes). The earlier `FLEXFIELDS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## How another application uses it
Step by step for an application: `repos/common/docs/components/reference-data/app-guide.md`.

1. The application is onboarded (Applications, or its own install with the generic script 00c-onboard-with-common.sql). 2. Its schema gets the grants (SELECT, REFERENCES, EXECUTE - no INSERT, UPDATE or DELETE) and creates synonyms for the COMMON objects (script 00c does both). 3. It registers its rows through the COMMON REGISTER_* routines and changes COMMON data only through COMMON routines (golden rule; no direct SQL). 4. It links to COMMON pages with link type "page in a different application" (`app: COMMON`, same session). 5. Its users get the privileges through roles in the COMMON console.

Lookups: `XXFND_LOOKUP_PKG.REGISTER_LOOKUP_TYPE` / `REGISTER_LOOKUP_VALUE`. Flexfields: `XXFND_DFF_PKG.REGISTER_FLEXFIELD`, `REGISTER_CONTEXT`, `REGISTER_VALUE_SET`, then `RENDER` on the page.

### Public routines
- `XXFND_LOOKUP_PKG`: ASSERT_LOOKUP, IS_VALID_LOOKUP, LOOKUP_MEANING, REGISTER_LOOKUP_TYPE, REGISTER_LOOKUP_VALUE, UNREGISTER_APPLICATION, UNREGISTER_LOOKUP_TYPE, UNREGISTER_LOOKUP_VALUE (registration: REGISTER_LOOKUP_TYPE, REGISTER_LOOKUP_VALUE)
- `XXFND_DFF_PKG`: ADMIN_SQL_ERROR, CHECK_FLEXFIELD, CHECK_SEGMENT, DERIVE_CONTEXT, FLEXFIELD_FOR_TABLE, GENERATE_ALL_DFV_VIEWS, GENERATE_DFV_VIEW, LOOKUP_VALUE_SET, REGISTER_CONTEXT, REGISTER_FLEXFIELD, REGISTER_VALUE_SET, RENDER, SAVE, SAVE_FLEXFIELD_NAME, UNREGISTER_APPLICATION, UNREGISTER_CONTEXT, UNREGISTER_FLEXFIELD, UNREGISTER_VALUE_SET, VALIDATE, VALUE_LIST (registration: REGISTER_CONTEXT, REGISTER_FLEXFIELD, REGISTER_VALUE_SET)

## Tests
- in `../../tests/` (whole application)

## Files
See `repos/common/docs/components/reference-data/technical.md` (generated on every build): pages, database objects, shared components, configuration and tests.
