({
	overRender : function(component,event,helper){
			helper.responsiveCSSBS(component, event, helper);
	},

	doInit : function(component, event, helper) {


		 console.log("sono in doinit");

		 var action = component.get("c.getFile");
		 action.setParams({idOpt : component.get("v.recordId")});

		 action.setCallback(this, function(response)
		 {
				 var state = response.getState();
				 if (state === "SUCCESS") {
						 console.log(JSON.stringify(response.getReturnValue()));
						 var countdoc = 0;
						 var docList;
							Object.keys(response.getReturnValue()).forEach(function(key) {
							    docList = response.getReturnValue()[key];
									countdoc = key;
									console.log(key);
							    console.log(JSON.stringify(docList));
							});

						 component.set("v.docList", docList);
						 component.set("v.countDoc", countdoc);

				 	} else if (state === "ERROR") {
						console.log("sono Errore 2");
					}

			})
			$A.enqueueAction(action);
} //doinit

})