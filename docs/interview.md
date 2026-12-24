# Interview practice

### 45-second introduction

“I designed a leave workflow around a common problem. If two requests are waiting for approval, each can look affordable on its own while their total exceeds the employee’s allowance. I reserve the days at submission. Approval moves that reservation to used days and rejection releases it. I wrote a managed RAP design with an annual account as the root, CDS views for reporting, and action checks for employee and manager permissions. I tested a separate offline model and documented the SAP activation and concurrency tests.”

Only add claims about deployment, email delivery and ABAP Unit after running those checks yourself.

### Questions to rehearse

**Why is the account the root?** Two requests can have different IDs yet compete for the same balance. Both belong to one employee-year. A common parent lock is designed to serialize competing changes. Confirm it in two sessions.

**Why managed RAP?** The framework provides buffering and standard persistence. I implement the domain operations with EML. Apply creates a child and updates the hold. Decide updates both child and root. Both changes must succeed together.

**How do CDS, DCL and RAP differ?** CDS describes the data shape. DCL filters the rows a user may read. RAP defines behavior and checks who can perform an action. A hidden button alone gives no protection.

**What do OData and Fiori elements do?** The service definition chooses what to expose. The binding supplies the OData V4 UI protocol. Fiori elements reads metadata and annotations to build lists, filters and action dialogs.

**Why both locks and ETags?** A lock handles competing writes during a transaction. An ETag helps detect when a client is acting on an older representation. Rechecking PENDING prevents a repeated decision.

**How do you handle mail failure?** The dispatcher operates on committed events. A mail outage should leave the decision intact. A unique receipt helps avoid queuing the same event twice. A production worker would need delivery monitoring, bounded retries and escalation.

**Is this audit trail immutable?** No. The view reconstructs submission and decision events from request fields. A regulated implementation would require append-only event storage, restricted administration and retention rules.

**What would you change for a global employer?** Start with country-specific calendars, local business dates, half days, delegated approvers and manager changes. A cross-year request would split into two accounts and acquire locks in a consistent order.

### Whiteboard exercise

Start at 20, submit 5 and then 4. Explain why 11 remain available. Approve 5, reject 4, then retry the approval. The final account has 15 available, 5 used and zero reserved. Explain why the retry cannot consume another five.
