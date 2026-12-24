# From Windows to an SAP sandbox

## 1 · Establish the connection

Start with [SAP’s ABAP trial onboarding](https://developers.sap.com/tutorials/abap-environment-trial-onboarding) and [ADT installation](https://tools.hana.ondemand.com/#abap). Use the supported Eclipse release listed by SAP. In Eclipse choose Help → Install New Software, use the matching SAP update site, install ABAP Development Tools and restart. Open the ABAP perspective.

Sign into the [trial cockpit](https://cockpit.hanatrial.ondemand.com/). Complete trial setup and check the global account’s Boosters for the ABAP trial user option. Run the booster if offered, select the trial subaccount and space and obtain the ABAP service instance URL. Availability depends on the account and region. If absent, check entitlements and SAP’s onboarding guide before considering any paid plan. Keep connection details private.

In Eclipse choose File → New → Other → ABAP Cloud Project. Enter the instance URL and authenticate in your own browser. [SAP connection guide](https://developers.sap.com/tutorials/abap-environment-create-abap-cloud-project). The first milestone is a system in Project Explorer. Eclipse edits objects on the server. The server supplies the ABAP runtime and database.

## 2 · Assemble the repository objects

Use a development sandbox with synthetic data. Select a permitted parent package, for example ZLOCAL when available. Create a package such as ZSL_SN27 with language version ABAP for Cloud Development. Pick a transport if required. On shared systems check object names first. If any collide, rename all matching definitions and references consistently in a working copy before creating objects. Never overwrite another developer’s work.

These are source listings for manual ADT entry. They omit generated repository metadata and cannot be cloned as an abapGit package. In the package use New → Other ABAP Repository Object. Name each object after its filename before the first dot. Paste the source, save and activate with Ctrl+F3. Select dependent objects together for mass activation.

| Order | ADT object type | Names and notes |
|---|---|---|
| 1 | Database Table | ZSL_ACCOUNT, ZSL_REQUEST, ZSL_QUEUE. The first two store business state. The last tracks queued mail. |
| 2 | ABAP Class | ZCL_SL_RULES. Paste the testclasses file into its Test Classes tab. Run ABAP Unit before continuing. |
| 3 | Data Definition | ZA_SLAPPLY and ZA_SLDECIDE are abstract entities describing action inputs. They store no rows. |
| 4 | Data Definition | ZI_SLACCOUNT and ZI_SLREQUEST reference one another. Save both, activate together. Alternatively omit composition and _Requests on the first account activation, then restore both after activating the child. |
| 5 | Data Definition | ZI_SLREPORT and ZI_SLAUDIT. They group requests and reconstruct events respectively. |
| 6 | Access Control | All four ZR_SL* files. Activate before publishing. A #CHECK annotation alone does not define a row filter. |
| 7 | Behavior Definition | Create on ZI_SLACCOUNT, managed. Paste the BDEF. Use the implementation class quick fix for ZBP_I_SLACCOUNT. Paste its global class and Local Types implementation in the corresponding tabs, replacing generated stubs. Activate together. |
| 8 | ABAP Class | ZCL_SL_SEED and optionally ZCL_SL_NOTIFY. Keep the mail class disabled for external delivery on a shared system. |
| 9 | Service Definition | ZUI_SL exposes four entity sets. Check all objects in Problems and resolve activation errors before publication. |

The managed runtime buffers changes and persists them during save. EML is the ABAP interface for reading and changing that buffer. Local mode bypasses normal authorization checks inside the behavior pool, so the actions check identity explicitly. Never add COMMIT WORK in an action handler.

## 3 · Create test data

Use two distinct permitted test identities. Obtain the manager’s technical user name using cl_abap_context_info=>get_user_technical_name( ) in their session. Replace DEMO_MGR in the private seed class before first execution. Run ZCL_SL_SEED as the employee using F9. Check for “Created annual account”. Rerunning preserves existing balances. The account uses the system year and 20 days. The placeholder supports employee-only exploration if no second user is available. It cannot log in. Do not change the authorization code to simulate approval. With one identity use the offline lab for role switching.

## 4 · Publish and preview

Right-click ZUI_SL → New Service Binding. Use ZUI_SL_O4 and **OData V4 – UI**. Activate, open the binding, select Publish and inspect the service URL with /$metadata. Confirm Accounts, Requests, Timeline, Summary and both bound actions. SAP generates binding details in your system. [SAP service binding walkthrough](https://developers.sap.com/tutorials/abap-environment-create-cds-mde).

Select Accounts → Preview → Go. Filter Employee to your technical ID. Select your account and choose Apply for leave. Enter future dates in this year. Refresh to see the updated hold. In a separate authorized manager session preview Requests, filter Manager to the manager ID and State to PENDING. Select a row, choose Review request and enter APPROVE or REJECT. Refresh both lists. Check Summary and Timeline separately. The dashboards are list reports with filters, distinct from the custom offline cards.

## 5 · Deploy Fiori elements

Follow [SAP’s Quick Fiori Application Generator](https://developers.sap.com/tutorials/abap-environment-fiori-application-generator) from the active binding where available. Generate separate list reports for Accounts and Requests with unique IDs ZSL_MY and ZSL_TEAM. Check generated BSP and launchpad descriptor objects. Use the generated application IDs and the actual UI service in the IAM app assignments. Create and publish local business catalogs, then have an authorized administrator assign employee and manager business roles to test identities. Verify the app URLs under both users. Catalogs grant entry, while DCL and RAP control the data and actions. If generation is unavailable, use [SAP’s Fiori tools deployment tutorial](https://developers.sap.com/tutorials/abap-environment-deploy-fiori-elements-ui/) with a permitted development destination. Avoid paid provisioning. Preview alone does not prove deployment.

## 6 · Test mail separately

Run ZCL_SL_NOTIFY with F9 after saving a request. Blank addresses print previews only. In a private SMTP-enabled sandbox configure the two technical IDs, approved sender and two controlled test inboxes locally. Run after submission and after decision. The dispatcher scans visible events, sends submissions to the manager and outcomes to the employee. It reserves a unique receipt per request and event before queuing. Repeat and inspect ZSL_QUEUE plus Monitoring Email Transmissions. A receipt means queued, not delivered. Asynchronous delivery failures require manual investigation. No scheduled job is installed. Restore placeholders before exporting. [SAP mail API](https://help.sap.com/docs/ABAP_Cloud/eede1416d18c436e8810eaaeb20c38ae/c38e871189c448b0bba967f0eb3054ce.html).

## 7 · Maintain the portfolio

Clone the repository with `git clone https://github.com/sairajnaikwade/sap-leaveflow.git`. Use a feature branch for changes. Before pushing, review the diff and restore placeholders for all technical users and inboxes. Keep service keys and tenant URLs private. Add sanitized Fiori screenshots and ABAP Unit results after tenant verification.
