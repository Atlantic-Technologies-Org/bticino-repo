({
	verifyCheck : function(component, event, helper) {
		var bChoice = component.get('v.bChoice');  
        component.set('v.riga.Prezzo_Netto__c',bChoice);
        var riga = component.get('v.riga');
	}
})