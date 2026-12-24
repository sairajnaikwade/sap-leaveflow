'use strict';
// A reference model for workshops. SAP enforces the actual access rules.
class Ledger {
  constructor(today, employee, manager, allowance = 20) {
    this.today = today;
    this.employee = employee;
    this.manager = manager;
    this.allowance = allowance;
    this.requests = [];
    this.events = [];
  }
  get balance() {
    const total = state => this.requests.reduce((n,r) => n + (r.state === state ? r.days : 0), 0);
    const used = total('Approved'), held = total('Pending');
    return {used, held, free:this.allowance - used - held};
  }
  record(actor,r) {
    this.events.unshift({actor,id:r.id,state:r.state,time:new Date().toISOString(),
      to:r.state==='Pending'?this.manager:this.employee});
  }
  apply(actor,start,end) {
    if(actor!==this.employee || actor===this.manager) throw Error('Only the assigned employee can apply.');
    for(const date of [start,end]) {
      if(!/^\d{4}-\d\d-\d\d$/.test(date) || !Number.isFinite(Date.parse(date)) ||
         new Date(date).toISOString().slice(0,10)!==date) throw Error('Choose valid dates.');
      if(date.slice(0,4)!==this.today.slice(0,4)) throw Error('Use the selected leave year.');
    }
    if(start<this.today || end<start) throw Error('Check the date order and start today or later.');
    const days=(Date.parse(end)-Date.parse(start))/86400000+1;
    if(days>this.balance.free) throw Error('Insufficient available days.');
    if(this.requests.some(r=>r.state!=='Rejected' && start<=r.end && end>=r.start))
      throw Error('Dates overlap an existing request.');
    const r={start,end,days,state:'Pending',id:this.requests.length+1};
    this.requests.unshift(r);
    this.record(actor,r);
    return r.id;
  }
  decide(actor,id,state) {
    if(actor!==this.manager || actor===this.employee) throw Error('Only the assigned manager can decide.');
    const r=this.requests.find(r=>r.id===id);
    if(!r || r.state!=='Pending' || !['Approved','Rejected'].includes(state)) throw Error('Invalid decision.');
    r.state=state;
    this.record(actor,r);
  }
}
if(typeof module!=='undefined') module.exports=Ledger;
