({
	doInit : function(component, event, helper) {
		console.log('C: BS_RecuperaOpportunityController - doInit');
		/*component.set('v.columns', [
			{label: 'Nome', fieldName: 'Name', type: 'text'},
			{label: 'Ammontare', fieldName: 'TotaleIQ__c', type: 'currency'},
			{label: 'Stage', fieldName: 'StageName', type: 'text'},
			{label: 'Sincronizzato', fieldName: 'SincronizzataIcon__c',  type: 'image'},
			{label: 'Titolare', fieldName: 'AccountNameFormula__c', type: 'Text'}
		]);*/
		helper.getOptyList(component, event, helper);
	},
	overRender : function(component,event,helper){
    	helper.responsiveCSSOpty(component, event, helper);
    },
	updateSelectedOptyList: function(component, event, helper) { //function richiamata alla selezione di opportunità dal dataloader
		console.log('C: BS_RecuperaOpportunityController - updateSelectedOptyList');
		helper.updateOptyList(component, event, helper);
	}
})