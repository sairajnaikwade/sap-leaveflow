@EndUserText.label: 'Request timeline'
@AccessControl.authorizationCheck: #CHECK
define view entity ZI_SLAudit as select from zsl_request
{
  @UI.lineItem: [{ position: 40 }]
  key requestid as RequestId,
  @UI.lineItem: [{ position: 20 }]
  key cast( 'SUBMITTED' as abap.char(10) ) as EventType,
  @UI.lineItem: [{ position: 10 }]
  submittedat as EventTime,
  @UI.lineItem: [{ position: 30 }]
  employee as Actor,
  employee as Employee,
  manager as Manager
}
union all select from zsl_request
{
  key requestid as RequestId,
  key state as EventType,
  decidedat as EventTime,
  decidedby as Actor,
  employee as Employee,
  manager as Manager
} where state <> 'PENDING'
