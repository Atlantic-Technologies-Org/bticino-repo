({
    doInitCall : function(component)
	{
		console.log('Helper doInitCall start');
		var erogaArticoliAction = component.get('c.erogaArticoli');
		erogaArticoliAction.setParams({idTrattativa : component.get("v.recordId")});
        console.log('Helper setParams idTrattativa: '+component.get("v.recordId"));
        
		erogaArticoliAction.setCallback(this, function(response)
		{
			var message = response.getReturnValue();
			var state = response.getState();
			
			if(component.isValid() && state === 'SUCCESS')
			{
                console.log(state+': '+message);
                if(message.startsWith('URL:'))
                {   // set the URL for redirect
                    var URLredirect = message.slice(4);
                    console.log('URLredirect: '+URLredirect);
                    window.location.href=URLredirect+'?idTrattativa='+component.get("v.recordId")+'&provenienza=ErogaArticoli';
                }
                else
                {   // show the Toast Message
                    component.set('v.message',message);
                }

                if(message.startsWith('Errore:'))
                {
                    component.set('v.type','error');
                    component.set('v.title','Errore');
                }
                /*else
                {
                    component.set('v.type','success');
                    component.set('v.title','Successo');
                }*/
			}
            else if (component.isValid() && state === "INCOMPLETE")
            {
                var error = 'User is offline, device doesn\'t support drafts.';
                console.log(state+': '+error);
                // show the Toast Message
                component.set('v.message',error);
                component.set('v.type','warning');
                component.set('v.title','Incompleto');
            }
			else if (component.isValid() && state === "ERROR")
			{
				var errors = response.getError();
				var error = '';
				if(errors)
				{
					if(errors[0] && errors[0].message)
						error = "Error message: " + errors[0].message;
				}
				else
					error = "Errore sconosciuto";
				
				console.log(state+': '+error);
                // show the Toast Message
                component.set('v.message',error);
                component.set('v.type','error');
                component.set('v.title','Errore');
            }
            
            var spinnerDiv = component.find('spinnerDiv');
            $A.util.addClass(spinnerDiv,'slds-hide');
            var messageDiv = component.find('messageDiv');
            $A.util.removeClass(messageDiv,'slds-hide');
		});
		$A.enqueueAction(erogaArticoliAction);
	}
})