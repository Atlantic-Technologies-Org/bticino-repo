({
	doInit : function(component, event, helper) {
		console.log('C: BS_CalcolaPrescritto - doInit');
		helper.disabledBut(component, event, helper);
		component.set('v.columnsPotenziale', [
			{label: 'Nome', fieldName: 'Name', type: 'text'},
			{label: 'Mercato', fieldName: 'Mercato__c', type: 'text'},
			{label: 'Famiglia', fieldName: 'Famiglia__c', type: 'text'},
			{label: 'Prescritto', fieldName: 'PrescrittoRR__c', type: 'currency'}
		]);


	},

	calcolaPrescritto: function(component, event, helper) { //function richiamat al click del calcola prescritto
		console.log('C: BS_CalcolaPrescritto - calcolaPrescritto');
		helper.calcola(component, event, helper);
	}
})