# Reference Data - setup manual

## Installation requirements

COMMON (application 135) is installed in schema XXFUSION in the install order of `db/manifest.json` (prerequisites check 00a first; 00b stops an install in the wrong schema).

## Roles and privileges

Privileges `LOOKUPS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature; VIEW opens its pages, CREATE adds, MANAGE changes and deletes). The earlier `FLEXFIELDS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Pages

- 101 Lookups
- 102 Lookup Type
- 150 Value Sets
- 151 Value Set
- 152 Descriptive Flexfields
- 153 Descriptive Flexfield

## Database objects

- tables: `XXFND_DF_CONTEXTS`, `XXFND_DF_FLEXFIELDS`, `XXFND_DF_SEGMENTS`, `XXFND_LOOKUP_TYPES`, `XXFND_LOOKUP_VALUES`, `XXFND_VALUE_SETS`
- views: `XXFND_DF_CONTEXTS_VL`, `XXFND_DF_SEGMENTS_VL`, `XXFND_LOOKUP_VALUES_VL`
- packages: `XXFND_DFF_PKG`, `XXFND_DFF_SETUP_PKG`, `XXFND_LOOKUP_PKG`
- triggers: `XXFND_DF_CONTEXTS_PROTECT`, `XXFND_DF_FLEXFIELDS_CHK`, `XXFND_DF_SEGMENTS_CHK`, `XXFND_LOOKUP_VALUES_LVL`

## Connecting an application

See `app-guide.md` (what to register and how to link to the pages).
