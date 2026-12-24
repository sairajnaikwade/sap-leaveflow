@EndUserText.label: 'Annual balances'
@AccessControl.authorizationCheck: #CHECK
@UI.headerInfo: { typeName: 'Annual balances', typeNamePlural: 'Annual balances', title: { value: 'Employee' } }
define root view entity ZI_SLAccount as select from zsl_account
  composition [0..*] of ZI_SLRequest as _Requests
{
  @UI.facet: [{ id: 'Summary', type: #IDENTIFICATION_REFERENCE, label: 'Details', position: 10 }, { id: 'History', type: #LINEITEM_REFERENCE, targetElement: '_Requests', label: 'Requests', position: 20 }]
  @UI.lineItem: [{ position: 10 }, { type: #FOR_ACTION, dataAction: 'Apply', label: 'Apply for leave' }]
  @UI.identification: [{ position: 10 }, { type: #FOR_ACTION, dataAction: 'Apply', label: 'Apply for leave' }]
  @UI.selectionField: [{ position: 10 }]
  @EndUserText.label: 'Employee'
  key employee as Employee,
  @UI.lineItem: [{ position: 20 }]
  @UI.identification: [{ position: 20 }]
  @UI.selectionField: [{ position: 20 }]
  @EndUserText.label: 'Leave Year'
  key leaveyear as LeaveYear,
  @UI.lineItem: [{ position: 30 }]
  @UI.identification: [{ position: 30 }]
  @UI.selectionField: [{ position: 30 }]
  @EndUserText.label: 'Manager'
  manager as Manager,
  @UI.lineItem: [{ position: 40 }]
  @UI.identification: [{ position: 40 }]
  @EndUserText.label: 'Allowance'
  allowance as Allowance,
  @UI.lineItem: [{ position: 50 }]
  @UI.identification: [{ position: 50 }]
  @EndUserText.label: 'Reserved Days'
  reserveddays as ReservedDays,
  @UI.lineItem: [{ position: 60 }]
  @UI.identification: [{ position: 60 }]
  @EndUserText.label: 'Used Days'
  useddays as UsedDays,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  @UI.hidden: true
  changedat as ChangedAt,
  @EndUserText.label: 'Available days'
  @UI.lineItem: [{ position: 70 }]
  @UI.identification: [{ position: 70 }]
  allowance - reserveddays - useddays as AvailableDays,
  _Requests
}
