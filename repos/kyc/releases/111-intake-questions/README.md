# KYC 111 - the five intake questions

On top of KYC 110.

| Issue | Change |
|---|---|
| I-123 (#314), I-007 (#142) | The screening questions of the request screen are replaced by the five business questions with their points (script 18n): Country of Origin; Third Party Type / Geographic Origin and Ownership Structure; Third Party Business Relationship Type; Contractual Financial Exposure; Related Party Relationship Disclosure - in both requester questionnaires. A total score of 8 or more = KYC required, 7 or less = KYC not required (low risk max score 7, no gate questions). Risk tiers: Low from 0, Medium from 9, High from 17. The earlier questions are switched off; requests not yet submitted get the new questions; submitted requests keep their answers. The officer investigation questions are unchanged. Tests and test answers follow the five questions. |
| I-108 to I-111, I-113, I-114 (#292-#295, #297, #298) | Code clean-up, no change for users: the `SELECT *` queries of the case, request, request UI, party and monitoring packages list their columns (or read the row by its key into a typed variable where the whole row is passed on), and the CSS of the questionnaire page (202) moved from the page to `kyc-app.css`. |

Deleting the old questions with the old requests, parties and cases is done by separate scripts the user runs by hand (#320); they are not part of this release.
