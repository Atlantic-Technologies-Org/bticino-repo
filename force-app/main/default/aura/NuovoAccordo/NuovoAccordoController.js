({
	creaAccStd : function(component, event, helper) {
		  component.set("v.showAccStd",true);
        component.set("v.cliSel",null);
			//component.set("v.showAccImm",false);
	},

	creaAccImm : function(component, event, helper) {
		component.set("v.showAccStd",false);
        component.set("v.cliSel",null);
		//component.set("v.showAccImm",true);
	},

	goToCreaAccordo : function(component, event, helper) {
		helper.goToCreaHelper(component, helper);
	},


	doInit : function(component, event, helper) {
		//recuperare il ruolo dell'utente che esegue l'operazione
		// recuperare il valori dei ruoli ammessi
		//If per verificare se può o meno vedere il pulsante
		 console.log("sono in doinit");
		 var action = component.get("c.getUserInfo");
		 action.setCallback(this, function(response)
		 {
				 var state = response.getState();
				 if (state === "SUCCESS") {
						 console.log(JSON.stringify(response.getReturnValue()));

						 component.set("v.flagCreaAccImm", response.getReturnValue());
						 
						 console.log("Ciao pippo");

				 	} else if (state === "ERROR") {
						console.log("sono Errore");
					}

			})
			$A.enqueueAction(action);
} //doinit


})