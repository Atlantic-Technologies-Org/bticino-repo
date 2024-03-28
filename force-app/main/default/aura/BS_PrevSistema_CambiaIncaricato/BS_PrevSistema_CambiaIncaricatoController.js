({
	doInit : function(component, event, helper) {

     var action = component.get("c.getPs");
     action.setParams({idPs : component.get("v.recordId")});

     action.setCallback(this, function(response)
     {
         var state = response.getState();

         if (state === "SUCCESS") {
             component.set("v.ps", response.getReturnValue());

						 var actiongetInc = component.get("c.getInc");
						 actiongetInc.setParams({offerta : component.get("v.ps")});

						 actiongetInc.setCallback(this, function(response2)
						 {
						 		var state2 = response2.getState();

						 		if (state2 === "SUCCESS") {
									var listPrev = [];
                	var resp = response2.getReturnValue();
                	for(var key in resp){
											listPrev.push({label:resp[key], myKey:key});
                	}
                		component.set("v.ListCamPrev", listPrev);

						 		} else if (state2 === "ERROR") {
						 			 let errors2 = response2.getError();
						 			 let message2 = 'Unknown error'; // Default error message
						 			 // Retrieve the error message sent by the server
						 			 if(errors2 && Array.isArray(errors2) && errors2.length > 0)
						 				 message2 = errors2[0].message;
						 				 console.error(message2);
						 				}
						  });

						  $A.enqueueAction(actiongetInc);
         } else if (state === "ERROR") {
					 	let errors = response.getError();
 						let message = 'Unknown error'; // Default error message
		 				// Retrieve the error message sent by the server
		 				if(errors && Array.isArray(errors) && errors.length > 0)
		 					message = errors[0].message;
		         }
      });
      $A.enqueueAction(action);
    },

		clickCambiaPreventivista: function(component, event, helper) {
			var action3 = component.get("c.CambiaPreventivista");

			action3.setParams({selPrev : component.get("v.inCaricoASelected"),off: component.get("v.ps"), isRemovePrev:component.get("v.CambiaPreventivistaCheck") });

			action3.setCallback(this, function(response3)
			{
				var state3 = response3.getState();

				if (state3 === "SUCCESS") {
				  component.set("v.retval", response3.getReturnValue());
					var isMobile = $A.get("$Browser.isPhone");
					console.log('isMobile ' +isMobile);
					if(!isMobile){
							component.set("v.errorMsgWeb","Salvataggio Avvenuto con Successo");
					 } else {
							helper.showToast(component, event, helper, "Salvataggio Avvenuto con Successo", 'success','');
					 }

					 window.setTimeout(
    		 				$A.getCallback(function() {
         				$A.get("e.force:closeQuickAction").fire();
 		 						$A.get('e.force:refreshView').fire();
    						}), 3000
							);
				} else if (state3 === "ERROR") {
					 component.set("v.retval", response3.getReturnValue());

					 // Retrieve the error message sent by the server
					 let errors = response.getError();
					 let message = 'Unknown error'; // Default error message
					 if(errors && Array.isArray(errors) && errors.length > 0) {
					    message = errors[0].message;
					 }

					if(!isMobile){
								component.set("v.errorMsgWeb","Errore nel salvataggio:" + message);
					} else {
								helper.showToast(component, event, helper, "Errore nel salvataggio:" + message, 'error','Attenzione!' );
					}
					console.error(message);
				}
			});
			$A.enqueueAction(action3);
		},

		onSingleSelectChange : function(component, event) {
			component.set("v.errorMsgWeb","");
			var myValue = event.getSource().get("v.value");
			component.set("v.inCaricoASelected", myValue);
		}
})