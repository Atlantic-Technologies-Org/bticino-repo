({
	doInit : function(component, event, helper)
	{
		console.log('v.recordId: '+component.get('v.recordId'));
		console.log('RecordName: '+component.get('v.sObjectName'));
	},

	recordUpdate: function(component, event, helper) {
		var Trattativa = component.get("v.trattativaFields");
		console.log('Trattativa: '+Trattativa);
		console.log('Trattativa.Tipo_Trattativa__c: '+Trattativa.Tipo_Trattativa__c);
		if(Trattativa!=null && Trattativa!=undefined)
		{
			if(Trattativa.Tipo_Trattativa__c>=0 && Trattativa.Tipo_Trattativa__c<=12)
			{
				window.location.href='/apex/mdn'+Trattativa.Tipo_Trattativa__c+'?idTrattativa='+component.get("v.recordId");
			}
			else
			{
				component.set('v.message','Errore: il Tipo Trattativa non prevede il dettaglio righe.');
				component.set('v.type','warning');
				component.set('v.title','Attenzione');
				var spinnerDiv = component.find('spinnerDiv');
				$A.util.addClass(spinnerDiv,'slds-hide');
				var messageDiv = component.find('messageDiv');
				$A.util.removeClass(messageDiv,'slds-hide');
			}
		}
		else
		{
			component.set('v.message','Errore: Trattativa non valida!');
			component.set('v.type','error');
			component.set('v.title','Errore');
			var spinnerDiv = component.find('spinnerDiv');
			$A.util.addClass(spinnerDiv,'slds-hide');
			var messageDiv = component.find('messageDiv');
			$A.util.removeClass(messageDiv,'slds-hide');
		}
	}
})