({
	doInit : function(component, event, helper) {
		console.log('C: BS_CalcolaNegoziato - doInit');
		component.set('v.columnsPotenziale', [
			{label: 'Nome', fieldName: 'Name', type: 'text'},
			{label: 'Mercato', fieldName: 'Mercato__c', type: 'text'},
			{label: 'Famiglia', fieldName: 'Famiglia__c', type: 'text'},
			{label: 'Base Negoziata', fieldName: 'BaseNegoziata__c', type:'currency'}
		]);
	},

	calcolaNegoziato: function(component, event, helper) { //function richiamat al click del calcola negoziato
		console.log('C: BS_CalcolaNegoziato - calcolaNegoziato');
		helper.calcola(component, event, helper);
	}
})