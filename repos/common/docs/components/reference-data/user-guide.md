# Reference Data - user guide

**What it is for.** Lists of values (lookups) used across the applications, and the value sets and descriptive flexfields that build on them.

**Who uses it and how.** Pages 101 / 102: lookup types and their values. Pages 150 / 151 (value sets) and 152 / 153 (descriptive flexfields, contexts, segments).

**Benefit.** Lists of values are data, maintained from the console, with translations and levels; extra fields on a record need no database change.

## Before you start

Privileges `LOOKUPS.<action>` for VIEW, CREATE, MANAGE (one set for the whole feature; VIEW opens its pages, CREATE adds, MANAGE changes and deletes). The earlier `FLEXFIELDS` privileges are retired (COMMON 145).
Roles at install: Common Administrator (COMMON_ADMIN) holds every privilege of an admin feature (19c); other roles get them from the COMMON console.

## Step by step

### Lookups (page 101)

Lookup types are shared by every application unless an application code is set.

### Lookup Type (page 102)

Lookup values and their Arabic meanings. System-level types cannot be changed; extensible types accept new values only.

### Value Sets (page 150)

Validation for additional-information segments (FND_FLEX_VALUE_SETS).

### Value Set (page 151)

How a segment is validated.

*This page is opened from another page (a dialog); it is not opened from the menu.*

### Descriptive Flexfields (page 152)

One flexfield per table. Once contexts and segments are enabled, every screen with the Additional Information region shows the fields; no page change is needed.

### Descriptive Flexfield (page 153)

EBS structure: flexfield (table) > context > segment (reserved column + value set). Character segments use ATTRIBUTEn, numbers ATTRIBUTE_NUMBERn, dates ATTRIBUTE_DATEn, date-times ATTRIBUTE_TIMESTAMPn. Global columns cannot be reused by other contexts.

## More

Video and subtitles: `video.md`, `subtitles.vtt`. For developers of another application: `app-guide.md`.
