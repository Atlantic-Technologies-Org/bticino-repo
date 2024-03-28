({
	doInit : function(component, event, helper) {
		helper.initializePicklist(component,'FaseRuolo');
		helper.initializePicklist(component,'RuoloCliente');
	
	},
    waiting: function(component, event, helper) {
	  component.set("v.HideSpinner", true);
	 },
	 doneWaiting: function(component, event, helper) {
	  component.set("v.HideSpinner", false);
	},
	handleSaveCC: function(component, event, helper) {
		helper.validateAndSaveForm(component, event, helper, false);
	},

	handleSaveNewCC: function(component, event, helper) {
		helper.validateAndSaveForm(component, event, helper, true);
		
		//$A.get('e.force:refreshView').fire();
	},
	cancelButton: function(component, event, helper) {
		console.log('component.get("v.recordId") ' + component.get("v.recordId"));
		var homeEvt = $A.get("e.force:navigateToSObject");
		homeEvt.setParams({
			"recordId": component.get("v.recordId"),
      		"slideDevName": "related"
		});
		homeEvt.fire();
	},

	handleCheckBoxChange: function(component, event, helper) {
		var chkDirezioneLavori = component.find("chkDirezioneLavori").get("v.checked");
		var chkCommittente = component.find("chkCommittente").get("v.checked");
		//console.log('chkDirezioneLavori ' + chkDirezioneLavori.get("v.checked") + ' chkCommittente ' +chkCommittente.get("v.checked") );
		component.set('v.simpleNewCC.Direzione_Lavori__c',chkDirezioneLavori)
		component.set('v.simpleNewCC.Committente__c',chkCommittente)

	},

	handleComponentEvent : function(component, event, helper) {

    // get the selected Account record from the COMPONETN event
	var selectedAccountGetFromEvent = event.getParam("accountByEvent");
	var selectedUserGetFromEvent = event.getParam("userByEvent");
	var selectedProgettoGetFromEvent = event.getParam("progettoByEvent");
	var typeOfObject = event.getParam("typeOfObject");

	console.log('after event ' + typeOfObject + ' user ' + JSON.stringify(selectedUserGetFromEvent) + ' ' + ' account ' + JSON.stringify(selectedAccountGetFromEvent) + ' ' + ' progetto ' + JSON.stringify(selectedProgettoGetFromEvent) );
	if(typeOfObject=='Account')
		component.set("v.selectedAccount" , selectedAccountGetFromEvent);

	if(typeOfObject=='User')
		component.set("v.selectedUser" , selectedUserGetFromEvent);

	if(typeOfObject=='Progetto')
		component.set("v.selectedProject" , selectedProgettoGetFromEvent);
			 	//verifyFieldChange
	   console.log(typeOfObject+' u='+JSON.stringify(component.get("v.selectedUser"))+' a='+JSON.stringify(component.get("v.selectedAccount"))+' p='+JSON.stringify(component.get("v.selectedProject")));

        var forclose = component.find("lookup-pill");
           $A.util.addClass(forclose, 'slds-show');
           $A.util.removeClass(forclose, 'slds-hide');

				var forclose = component.find("labelafter");
 	           $A.util.addClass(forclose, 'slds-show');
 	           $A.util.removeClass(forclose, 'slds-hide');



        var forclose = component.find("searchRes");
           $A.util.addClass(forclose, 'slds-is-close');
           $A.util.removeClass(forclose, 'slds-is-open');

        var lookUpTarget = component.find("lookupField");
            $A.util.addClass(lookUpTarget, 'slds-hide');
            $A.util.removeClass(lookUpTarget, 'slds-show');

	},
})