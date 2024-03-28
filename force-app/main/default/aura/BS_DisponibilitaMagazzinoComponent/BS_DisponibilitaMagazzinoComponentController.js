({
	doInit : function(component, event, helper) {
		console.log('resultFromWsList ' + JSON.stringify(component.get('v.resultFromWsList')));
		component.set('v.columns', [
			{label: 'Nome', fieldName: 'wrNomeProdotto', type: 'text'},
			{label: 'Codice Prodotto', fieldName: 'wrCodiceProdotto'},
			{label: 'Quantità', fieldName: 'wrQuantitaProdotto'},
			{label: 'Stato', fieldName: 'wrDescrizioneResponse'},
			{label: 'Disponibile dal', fieldName: 'wrDescrizioneData'},
		]);

	},

	goToConfiguraRichiestaProdotti : function(component, event, helper) {
		component.set('v.from1to2',false);
		component.set('v.viewComponent',2);
	},

	goToRicercaProdotti : function(component, event, helper) {
		component.set('v.oProductList',[]);
		component.set('v.from1to2',true);
		component.set('v.viewComponent',1);
	},
    
    overRender : function(component,event,helper){
    	helper.responsiveCSSBS(component, event, helper);
    },

})