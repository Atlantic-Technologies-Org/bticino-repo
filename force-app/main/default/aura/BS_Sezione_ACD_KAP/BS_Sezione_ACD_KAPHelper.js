({
    showToastInfo: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Info",
            "type": "info",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    showToastSuccess: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success",
            "type": "success",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    showToastWarning: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Warning",
            "type": "warning",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    retrievePermission : function(component){
        var helper = this;
        var getPermissionAction = component.get('c.getUsePermission');
        getPermissionAction.setParams({});
        getPermissionAction.setCallback(this, function (result) {
            var state = result.getState();
            if (state === "SUCCESS") {
                component.set("v.pageNumber", result.getReturnValue());
            }
            else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].pageErrors[0].message) {
                        component.set("v.messaggioErrore",errors[0] && errors[0].pageErrors[0].message);
                        helper.showToastError(component, errors[0].pageErrors[0].message);
                    }
                }
                else{
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }

            }
            else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
           	}
        });
		$A.enqueueAction(getPermissionAction);
    },
    retrieveTheme : function(component){
        var action = component.get("c.getUIThemeDescription");
        action.setCallback(this, function(result) {
            console.log('###MIRKO::result::'+result.getReturnValue());
            component.set("v.mode",result.getReturnValue());
            if(result.getReturnValue()=='Theme3' || result.getReturnValue()=='Theme2'){
				component.set("v.isLightning",false);
            }
            else if(result.getReturnValue()=='Theme4d'){
				component.set("v.isLightning",true);

            }
			else if(result.getReturnValue()=='Theme4t'){
				//component.set("v.isLEX",false);
                component.set("v.isLightning",true);
            }
        });
        $A.enqueueAction(action);
    },
    retrieveProgetto : function(component){
        var helper = this;
        var getProgettoAction = component.get('c.getProgetto');
        var idParameter = component.get('v.recordId');
        getProgettoAction.setParams({parameterId:idParameter});
        getProgettoAction.setCallback(this, function (result) {
            var state = result.getState();

            console.log(state);
            if (state === "SUCCESS") {
                console.log('SUCCESS');

                var progetto = result.getReturnValue();
                console.log('progetto query ' + JSON.stringify(progetto));
                component.set("v.prog", result.getReturnValue());
                component.set("v.annoFirst",progetto.Z_Anno_di_competenza__c);
                component.set("v.userId",progetto.Z_ACD_KAP__c);
				helper.retrieveUser(component);
            }
            else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].pageErrors[0].message) {
                        component.set("v.messaggioErrore",errors[0] && errors[0].pageErrors[0].message);
                        helper.showToastError(component, errors[0].pageErrors[0].message);
                    }
                }
                else{
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            }
            else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(getProgettoAction);
    },
    retrieveUser : function(component){
        var helper = this;
        var getUserAction = component.get('c.getUser');
        var idParameter = component.get('v.userId');
        console.log('###MIRKO retrieveUser::'+idParameter);

        getUserAction.setParams({parameterId:idParameter});
        getUserAction.setCallback(this, function (result) {
            var state = result.getState();

            console.log('###MIRKO retrieveUser::'+state);
            if (state === "SUCCESS") {
                console.log('SUCCESS');
                var user = result.getReturnValue();
                component.set("v.selectedUser", result.getReturnValue());
                console.log('###MIRKO retrieveUser::'+JSON.stringify(component.get("v.selectedUser")));
            }
            else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].pageErrors[0].message) {
                        component.set("v.messaggioErrore",errors[0] && errors[0].pageErrors[0].message);
                        helper.showToastError(component, errors[0].pageErrors[0].message);
                    }
                }
                else{
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            }
            else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(getUserAction);

    },
	retrieveAnno : function(component) {
		var helper = this;
		var getAnnoAction = component.get('c.getAnno');

		getAnnoAction.setParams({});

		getAnnoAction.setCallback(component, function (result) {
			var state = result.getState();
			if (component.isValid() && state === "SUCCESS") {
				var annoPicklist = result.getReturnValue();
 				console.log('###MIRKO::mirko2::'+JSON.stringify(annoPicklist));
				var emptyElement = {
					'label' : '',
					'value' : ''
				};
                annoPicklist.splice(0,0,emptyElement);
                var myList = [];
                for(var ind in annoPicklist){
                    myList.push(annoPicklist[ind].value);
                }

                component.set("v.listAnno", myList);
                var marinelli = component.get("v.listAnno");
                console.log('###MIRKO::marinelli::'+JSON.stringify(marinelli));
			}
            else if (state === "ERROR") {
				var errors = result.getError();
				if (errors) {
                    if (errors[0] && errors[0].pageErrors[0].message) {
                        component.set("v.messaggioErrore",errors[0] && errors[0].pageErrors[0].message);
                        helper.showToastError(component, errors[0].pageErrors[0].message);
                    }
				}
                else {
					helper.showToastError(component, "An unknown error has occurred");
					console.log("Unknown error");
				}
			}
            else {
				helper.showToastError(component, "The operation was not completed");
				console.log("Operation Incomplete");
			}
		});
		$A.enqueueAction(getAnnoAction);
    },
    salva : function(component,event){
        console.log('salva function 1');
        var helper = this;
        var prog = component.get("v.recordId");

        var isLightning = component.get("v.isLightning");
        var utente = component.get("v.selectedUser");
        var sAnno = component.get("v.annoFirst");
        component.set('v.prog.Z_Anno_di_competenza__c',sAnno);
        var idUtente = null;
        if(utente != null){
        	idUtente = utente.Id;
        }
        console.log('salva function 2 isLightning ' + isLightning);
        if(isLightning){
            console.log('salva function 3');
            var saveAction = component.get('c.saveProject');
            saveAction.setParams({project : component.get("v.prog")});
            saveAction.setCallback(component, function (result) {
                var state = result.getState();
                console.log('##MIRKO:::state::'+state);

                if (component.isValid() && state === "SUCCESS") {
                    $A.get('e.force:refreshView').fire();
                    $A.get("e.force:closeQuickAction").fire();
                }  else if (state === "INCOMPLETE") {
                    helper.showToastError(component, "The operation was not completed");
                    console.log("Operation Incomplete");
    				// do something
    			} else if (state === "ERROR") {
                    var errors = result.getError();
                    console.log('##MIRKO:::errors::'+JSON.stringify(errors));
                    if (errors) {
                        if (errors[0] && errors[0].pageErrors[0].message) {
                            component.set("v.messaggioErrore",errors[0] && errors[0].pageErrors[0].message);
                            helper.showToastError(component, errors[0].pageErrors[0].message);
                        }
                    }
                    else{
                        helper.showToastError(component, "An unknown error has occurred");
                        console.log("Unknown error");
                        }
        			}

                });
                $A.enqueueAction(saveAction);
        } else {
            console.log('sono in classic');
            var salvaAction = component.get('c.saveProject');
            salvaAction.setParams({project : component.get("v.prog")});
            //var salvaAction = component.get('c.salvaProject');
            //salvaAction.setParams({prgId : prog,userId : idUtente, sAnno : sAnno});
            salvaAction.setCallback(component, function (result) {
                var state = result.getState();
                if (component.isValid() && state === "SUCCESS") {
                    console.log('sono in classic SUCCESS');
                    //$A.get('e.force:refreshView').fire();
					//$A.get("e.force:closeQuickAction").fire();
                    var navEvt = $A.get("e.force:navigateToSObject");
                    navEvt.setParams({
                        "recordId": component.get('v.recordId'),
                        "slideDevName": "related"
                    });
                    navEvt.fire();
                } else if (state === "INCOMPLETE") {
                    //helper.showToastError(component, "The operation was not completed");
                    console.log("Operation Incomplete");
    				// do something
    			}  else if (state === "ERROR") {
                    var errors = result.getError();
                    console.log('sono in classic errors ' + JSON.stringify(errors[0]));
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            component.set("v.messaggioErrore",errors[0].message);
                            //helper.showToastError(component, errors[0].pageErrors[0].message);
                        }
                    }
                    else{
                        //helper.showToastError(component, "An unknown error has occurred");
                        console.log("Unknown error");
                    }
                }

            });
            $A.enqueueAction(salvaAction);
        }

    }
})