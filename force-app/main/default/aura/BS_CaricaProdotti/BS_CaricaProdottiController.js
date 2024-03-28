({
	recordUpdate: function(component, event, helper) {
		var preventivo = component.get("v.preventivoFields");
		if(preventivo!=null && preventivo!=undefined){
            //	{!URLFOR('/apex/Offerta_CaricaProdotti', null, [id= Z_Offerta__c.Id ])}
            window.location.href='/apex/Offerta_CaricaProdotti?id='+component.get("v.recordId");
		}
		else{
			component.set('v.message','Errore: Preventivo non valido!');
			component.set('v.type','error');
			component.set('v.title','Errore');
			var spinnerDiv = component.find('spinnerDiv');
			$A.util.addClass(spinnerDiv,'slds-hide');
			var messageDiv = component.find('messageDiv');
			$A.util.removeClass(messageDiv,'slds-hide');
		}
	}
})