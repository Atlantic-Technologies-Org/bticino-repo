({
    doInit: function (component,event,helper){
        var recordId = component.get("v.recordId")

        var action = component.get("c.valorizzaDatiEconomici");
        action.setParams({projectId:recordId});
        action.setCallback(this,function(response){

            //alert("risposta "+ JSON.stringify(response.getReturnValue()));

            var state=response.getState();
            if(component.isValid() && state==="SUCCESS") {

                var returnObject = response.getReturnValue();
                if(returnObject!=null && returnObject.returnCode!=null){
                    component.set('v.responseType',returnObject.returnCode);
                }
                if(returnObject!=null && returnObject.returnTitle!=null){
                    component.set('v.responseTitle',returnObject.returnTitle);
                }

                 if(returnObject!=null && returnObject.returnMessage!=null){
                    component.set('v.responseMessage',returnObject.returnMessage);
                }
                //console.log(returnObject.returnCode + ' ' + returnObject.returnMessage);
                //component.set("v.person",response.getReturnValue());

            } else if (state === "ERROR") {
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if(errors && Array.isArray(errors) && errors.length > 0)
                    message = errors[0].message;

                //component.set('v.stringErrorMessage',errorMessage);
                alert("risposta "+ message);
                console.log('ERROR!');
                component.set('v.responseType','error');
                component.set('v.responseTitle','Errore');
                component.set('v.responseMessage',message);


            }
            else {
                console.log('Unknown error getting person information, state: ' + state);
                component.set('v.responseType','warning');
                component.set('v.responseTitle','Attenzione, si è verificato un errore non gestito, contattare l\'Amministraotre di Sistema');
                component.set('v.responseMessage',state);
               //component.set("v.errorMessage","Unknown error State "+state);
            }

            component.set('v.loaded', true);
        });
        $A.enqueueAction(action);
    },
});