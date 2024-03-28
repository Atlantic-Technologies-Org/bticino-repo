({
	recordUpdate: function(component, event, helper) {
		var Trattativa = component.get("v.trattativaFields");
		if(Trattativa!=null && Trattativa!=undefined){
            window.location.href='/apex/selezioneMacrofamiglie?idTrattativa='+component.get("v.recordId");
		}
		else{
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