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
    showToastError: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Error",
            "type": "error",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    retrieveColumnsName: function (component) {
        var columnsNameAction = component.get('c.getColumnsName');
		var helper = this;
        columnsNameAction.setParams({});

        columnsNameAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                console.log('Columns Name: - ' + JSON.stringify(result.getReturnValue()));
                var columnsName = result.getReturnValue();
                component.set("v.columnsName", columnsName);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during setColumnsName: " + errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });

        $A.enqueueAction(columnsNameAction);
    },
    retrieveHelpText: function (component) {
        var helpTextAction = component.get('c.getHelpText');
		var helper = this;
        helpTextAction.setParams({});

        helpTextAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                console.log('Columns Name: - ' + JSON.stringify(result.getReturnValue()));
                var helpText = result.getReturnValue();
                component.set("v.helpText", helpText);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during setHelpText: " + errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });

        $A.enqueueAction(helpTextAction);
    },
    retrieveProgetto: function (component) {
        var progettoAction = component.get('c.getProgetto');
        var idParameter = component.get("v.recordId");
        var helper = this;
		progettoAction.setParams({parameterId:idParameter});
        progettoAction.setCallback(this, function (result) {
            var state = result.getState();
            console.log(state);
            if (state === "SUCCESS") {
                console.log('SUCCESS');
                component.set("v.prog", result.getReturnValue());
            }
            else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during get Progetto Action : " + errors[0].message);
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
		$A.enqueueAction(progettoAction);        
    },
    retrievePotenziali: function (component) {
        var potenzialiAction = component.get('c.getPotenziali');
        var idParameter = component.get("v.recordId");
        var helper = this;
        potenzialiAction.setParams({progettoId:idParameter});
        potenzialiAction.setCallback(this, function (result) {
            var state = result.getState();
            console.log(state);
            if (state === "SUCCESS") {
                console.log('SUCCESS1');
                component.set("v.potenzialiList", result.getReturnValue());
                var potListSize = result.getReturnValue().length;
                if(potListSize <= 0){
                	component.set("v.pageNumber", -1);
                    component.set("v.prevPageNumber", -1);
                }
                else{
                    /*
                    component.set("v.indexFirstShowed", 1);
                    component.set("v.indexLastShowed", 5);
                    component.set("v.currentWindow", 0);
                    component.set("v.sizePotList", potListSize);
                    helper.buildProdTable(component, event); 
                    */
                }

            }
            else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during get Potenziali Action : " + errors[0].message);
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
        $A.enqueueAction(potenzialiAction);
    },
    retrievePermissionField: function (component) {
        var permissionFieldAction = component.get('c.getPermissionField');
        var helper = this;

        permissionFieldAction.setParams({});

        permissionFieldAction.setCallback(component, function (result) {
            var state = result.getState();
            console.log(state);
            if (state === "SUCCESS") {
                console.log('SUCCESS2');
                component.set("v.permFieldWr", result.getReturnValue());
                var str = JSON.stringify(result.getReturnValue());
                var map = component.get("v.permFieldWr");
                var lunghezza = map.length;
                console.log('### str: ' +str);

                console.log('### lunghezza: ' +lunghezza);
            }
            else if (state === "ERROR") {
                console.log('ERROR2');
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during get Potenziali Action : " + errors[0].message);
                    }
                }
                else {
                    console.log('ERROR4');
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            }
            else {
                console.log('ERROR3');
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }            
        });
        $A.enqueueAction(permissionFieldAction);
    },
    retrieveListVendor: function (component) {
		var helper = this;
		var getInVendorAction = component.get('c.getInVendor');

		getInVendorAction.setParams({});

		getInVendorAction.setCallback(component, function (result) {
			var state = result.getState();
			if (component.isValid() && state === "SUCCESS") {
				var vendorPicklist = result.getReturnValue();
                
				var emptyElement = {
					'label' : '',
					'value' : ''
				};
                vendorPicklist.splice(0,0,emptyElement);
                var myList = [];
                for(var ind in vendorPicklist){
                    myList.push(vendorPicklist[ind].value);
                }
				//component.set("v.listVendor", vendorPicklist);
                component.set("v.listVendor", myList);
                console.log('##MIRKOSIMONE::component.get(v.listVendor):::'+JSON.stringify(component.get("v.listVendor")));
			} else if (state === "ERROR") {
				var errors = result.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						helper.showToastError(component, errors[0].message);
						console.log("Error during retrieveListVendor: " + errors[0].message);
					}
				} else {
					helper.showToastError(component, "An unknown error has occurred");
					console.log("Unknown error");
				}
			} else {
				helper.showToastError(component, "The operation was not completed");
				console.log("Operation Incomplete");
			}
		});

		$A.enqueueAction(getInVendorAction);        
    },
    retrieveListCapitolato: function (component) {
        console.log('### retrieveListCapitolato');
		var helper = this;
		var getInCapitolatoAction = component.get('c.getInCapitolato');

		getInCapitolatoAction.setParams({});

		getInCapitolatoAction.setCallback(component, function (result) {
			var state = result.getState();
            console.log('### retrieveListCapitolato:::' + state);
			if (component.isValid() && state === "SUCCESS") {
				var capitolatoPicklist = result.getReturnValue();
				var emptyElement = {
					'label' : '',
					'value' : ''
				};
                capitolatoPicklist.splice(0,0,emptyElement);
                var myList = [];
                for(var ind in capitolatoPicklist){
                    myList.push(capitolatoPicklist[ind].value);
                }
                component.set("v.listCapitolato", myList);                
				//component.set("v.listCapitolato", capitolatoPicklist);
                console.log('### capitolatoPicklist:::' + capitolatoPicklist);
                console.log('### listCapitolato:::' + component.get("v.listCapitolato"));
			} else if (state === "ERROR") {
				var errors = result.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						helper.showToastError(component, errors[0].message);
						console.log("Error during retrieveListCapitolato: " + errors[0].message);
					}
				} else {
					helper.showToastError(component, "An unknown error has occurred");
					console.log("Unknown error");
				}
			} else {
				helper.showToastError(component, "The operation was not completed");
				console.log("Operation Incomplete");
			}
		});

		$A.enqueueAction(getInCapitolatoAction);          
    },
	buildProdTable: function (component, event) {
        console.log('buildProdTable: start');
        var fullList = component.get("v.potenzialiList");
        var showedList = component.get("v.potenzialiShowed");
        var indexStart = component.get("v.indexFirstShowed");
        var indexEnd = component.get("v.indexLastShowed");
        var listSize = component.get("v.sizePotList");
        var windowSize = component.get("v.windowSize");
        var currentWindow = component.get("v.currentWindow");

        var newStart = 1 + (windowSize * currentWindow);
        var newEnd = windowSize + (windowSize * currentWindow);
        var newIndex = (windowSize * currentWindow);

        var currentWindowSize = windowSize;
        var newShowedList = [];

        if (newEnd > listSize) {
            newEnd = listSize;
            currentWindowSize = listSize - newStart + 1;
        }

        for (var i = 0; i < currentWindowSize; i++) {
            newShowedList[i] = fullList[newIndex];
            newIndex++;
        }

        component.set("v.potenzialiShowed", newShowedList);
        component.set("v.indexFirstShowed", newStart);
        component.set("v.indexLastShowed", newEnd);
        console.log('buildProdTable: end');
    },
    salva: function (component, event) {
        var helper = this;
        var potList = component.get("v.potenzialiList");
        var potListString = JSON.stringify(potList);
        var saveAction = component.get('c.savePotenziali');
        saveAction.setParams({list2UpdateString : potListString});

		saveAction.setCallback(component, function (result) {
			var state = result.getState();
            console.log('### saveAction:::' + state);
			if (component.isValid() && state === "SUCCESS") {
                var navEvt = $A.get("e.force:navigateToSObject");
                navEvt.setParams({
                    "recordId": component.get('v.recordId'),
                    "slideDevName": "related"
                });
                navEvt.fire();
			}
            else if (state === "ERROR") {
				var errors = result.getError();
                console.log('###MIRKO:::AAAA:::'+JSON.stringify(errors));
                //console.log('###MIRKO:::errors[0].pageErrors[0].message:::'+errors[0].pageErrors[0].message);
				if (errors) {
                    //fieldErrors
                    //console.log('###MIRKO:::errors[0].pageErrors[0].message:::'+errors[0].pageErrors[0].message);
					if (errors[0] && errors[0].pageErrors[0].message) {
                        component.set("v.messaggioErrore",errors[0] && errors[0].pageErrors[0].message);
						helper.showToastError(component, errors[0].pageErrors[0].message);
						console.log("###MIRKO Error during salva: " + errors[0].pageErrors[0].message);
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
        $A.enqueueAction(saveAction);

    },
    nuovo: function (component, event) {
        var helper = this;
        //component.set("v.pageNumber", 1);
        component.set("v.messaggioInsertPot", "");
        component.set("v.bNewLine","true");
    },
    salvaNuovoPotenziale: function (component, event){
        console.log('##MIRKO INIZIO salvaNuovoPotenziale');
        var helper = this;
        component.set("v.messaggioInsertPot","");
        var famigliaId = component.find("famigliaId").get("v.value");
        
        var salvaNuovoAction = component.get('c.saveNewPotenziale');
        var idParameter = component.get("v.recordId");
        salvaNuovoAction.setParams({parameterId:idParameter,famiglia:famigliaId});
        salvaNuovoAction.setCallback(component, function (result) {
            var state = result.getState();
            console.log(state);
            if (state === "SUCCESS") {
                console.log('SUCCESS');
                var ret = result.getReturnValue();
                if(ret!=''){
                    component.set("v.messaggioInsertPot", ret);
                }
                else{
                    helper.reload(component);
                }
                
            }
            else if (state === "ERROR") {
                console.log('ERROR');
                var errors = result.getError();
                if (errors) {
					if (errors[0] && errors[0].pageErrors[0].message) {
                        component.set("v.messaggioErrore",errors[0] && errors[0].pageErrors[0].message);
						helper.showToastError(component, errors[0].pageErrors[0].message);
						console.log("###MIRKO Error during salva: " + errors[0].pageErrors[0].message);
					}
                }
                else {
                    console.log('ERROR4');
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            }
                else {
                    console.log('ERROR3');
                    helper.showToastError(component, "The operation was not completed");
                    console.log("Operation Incomplete");
                }                 
        });
        $A.enqueueAction(salvaNuovoAction);
            // 
    },
    annullaNuovo: function (component, event) {
        var helper = this;
        var prev = component.get("v.prevPageNumber");
        var listPotenziali = component.get("v.potenzialiList"); + 
        console.log('### MIRKO POtenziali: '+ JSON.stringify(listPotenziali));
        console.log('### MIRKO VALORE::' + listPotenziali.length);
        if(listPotenziali.length>0){
            component.set("v.pageNumber", 0);
        }
        else{
        	component.set("v.pageNumber", prev);    
        }
        
        component.set("v.bNewLine", "false");
    },
	retrieveWritePermission: function (component) {    
        var writePermissionAction = component.get('c.getWritePermission');
		var idParameter = component.get("v.recordId");
        var helper = this;
        writePermissionAction.setParams({parameterId:idParameter});

        writePermissionAction.setCallback(component, function (result) {
            var state = result.getState();
            console.log(state);
            if (state === "SUCCESS") {
                console.log('SUCCESS');
                var ret = result.getReturnValue();
                console.log('MIRKO: ret boolean::: ' + ret);
                if(!ret){
                    component.set("v.pageNumber", -2);
                }

            }
            else if (state === "ERROR") {
                console.log('ERROR');
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during writePermissionAction : " + errors[0].message);
                    }
                }
                else {
                    console.log('ERROR4');
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            }
            else {
                console.log('ERROR3');
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }            
        });
        $A.enqueueAction(writePermissionAction);
    },
    retrieveListStato: function (component) {
		var helper = this;
		var getStatoAction = component.get('c.getStato');

		getStatoAction.setParams({});

		getStatoAction.setCallback(component, function (result) {
			var state = result.getState();
			if (component.isValid() && state === "SUCCESS") {
				var statoPicklist = result.getReturnValue();
				var emptyElement = {
					'label' : '',
					'value' : ''
				};
                statoPicklist.splice(0,0,emptyElement);
                var myList = [];
                for(var ind in statoPicklist){
                    myList.push(statoPicklist[ind].value);
                }
                component.set("v.listStato", myList); 
                //component.set("v.listStato", statoPicklist);
			} else if (state === "ERROR") {
				var errors = result.getError();
				if (errors) {
					if (errors[0] && errors[0].message) {
						helper.showToastError(component, errors[0].message);
					}
				} else {
					helper.showToastError(component, "An unknown error has occurred");
					console.log("Unknown error");
				}
			} else {
				helper.showToastError(component, "The operation was not completed");
				console.log("Operation Incomplete");
			}
		});

		$A.enqueueAction(getStatoAction);          
    },
    retrieveListFamiglia: function (component) {
		var helper = this;
		var getFamigliaAction = component.get('c.getFamiglia');
		getFamigliaAction.setParams({});
        getFamigliaAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                var famigliaPicklist = result.getReturnValue();
                var emptyElement = {
                    'label' : '',
                    'value' : ''
                };
                famigliaPicklist.splice(0,0,emptyElement);
                var myList = [];
                for(var ind in famigliaPicklist){
                    myList.push(famigliaPicklist[ind].value);
                }
                component.set("v.famigliaList", myList); 
            }
            else if(state === "ERROR"){
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            }
            else{
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(getFamigliaAction);     
    },    
    retrieveListConcorrenti: function (component) {
        var helper = this;
        var getConcorrentiAction = component.get('c.getConcorrenti');
        
        getConcorrentiAction.setParams({});
        
        getConcorrentiAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                var concorrentiPicklist = result.getReturnValue();
                var emptyElement = {
                    'label' : '',
                    'value' : ''
                };
                concorrentiPicklist.splice(0,0,emptyElement);
                var myList = [];
                for(var ind in concorrentiPicklist){
                    myList.push(concorrentiPicklist[ind].value);
                }
                component.set("v.listConcorrenti", myList); 
                //component.set("v.listConcorrenti", concorrentiPicklist);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        
        $A.enqueueAction(getConcorrentiAction);          
    },
    responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBS"]');
		console.log(responsiveTableBS);
		console.log(JSON.stringify(responsiveTableBS));
		$A.util.addClass(responsiveTableBS, 'slds-table');
		$A.util.addClass(responsiveTableBS, 'slds-table_bordered');
		$A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
		$A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
		$A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
		$A.util.addClass(responsiveTableBS, 'slds-wrap');


		var isMobile = $A.get("$Browser.isPhone");
		console.log('isMobile ' +isMobile);
		if(!isMobile){
			var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

			for (var i = 0; i < dynamicTruncates.length; i++) {
			  $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
			}
		}
	},
    reload : function(component, event, helper) {
        var helper = this;
        component.set("v.pageNumber", 0);
        helper.retrieveWritePermission(component);
        helper.retrieveColumnsName(component);
        helper.retrieveProgetto(component);
        helper.retrievePotenziali(component);
        helper.retrievePermissionField(component);
        helper.retrieveListVendor(component);
        helper.retrieveListCapitolato(component);
        helper.retrieveListConcorrenti(component);
        helper.retrieveListStato(component);
        helper.retrieveListFamiglia(component);
        helper.retrieveInitialTotFTC(component);
        helper.retrieveInitialTotPrev(component);
        helper.retrieveInitialTotBase(component);
        helper.retrieveInitialTotVenduto(component);
        helper.retrieveInitialTotVendutoManuale(component);
        helper.retrieveInitialTotVendutoTotale(component);
        helper.retrieveInitialTotPres(component);
    },
    retrieveInitialTotFTC : function(component, event, helper) {
        var helper = this;
        var getInitialTotFTCAction = component.get('c.getInitialTotFTC');
        var idParameter = component.get("v.recordId");
        getInitialTotFTCAction.setParams({parameterId:idParameter});
        
        getInitialTotFTCAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                component.set("v.totalPotenzialeFTC", result.getReturnValue()); 
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        
        $A.enqueueAction(getInitialTotFTCAction);  
    },
    retrieveInitialTotPrev : function(component, event, helper) {
        var helper = this;
        var getInitialTotPrevAction = component.get('c.getInitialTotPrev');
        var idParameter = component.get("v.recordId");
        getInitialTotPrevAction.setParams({parameterId:idParameter});
        
        getInitialTotPrevAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                component.set("v.totalPreventivato", result.getReturnValue());
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });

        $A.enqueueAction(getInitialTotPrevAction);
    },
    retrieveInitialTotBase : function(component, event, helper) {
        var helper = this;
        var getInitialTotBaseAction = component.get('c.getInitialTotBase');
        var idParameter = component.get("v.recordId");
        getInitialTotBaseAction.setParams({parameterId:idParameter});
        
        getInitialTotBaseAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                component.set("v.totalBaseNegoziata", result.getReturnValue()); 
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        
        $A.enqueueAction(getInitialTotBaseAction);
    },
    retrieveInitialTotVenduto : function(component, event, helper) {
        var helper = this;
        var getInitialTotVendutoAction = component.get('c.getInitialTotVenduto');
        var idParameter = component.get("v.recordId");
        getInitialTotVendutoAction.setParams({parameterId:idParameter});
        
        getInitialTotVendutoAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                component.set("v.totalVenduto", result.getReturnValue()); 
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(getInitialTotVendutoAction);
    },
    retrieveInitialTotVendutoManuale : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.getInitialTotVendutoManuale');
        var idParameter = component.get("v.recordId");
        action.setParams({parameterId:idParameter});
        
        action.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                component.set("v.totalVendutoManuale", result.getReturnValue()); 
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(action);
    },
    retrieveInitialTotVendutoTotale : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.getInitialTotVendutoSum');
        var idParameter = component.get("v.recordId");
        action.setParams({parameterId:idParameter});
        
        action.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                component.set("v.totalVendutoTotale", result.getReturnValue()); 
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(action);
    },
    retrieveInitialTotPres : function(component, event, helper) {
              var helper = this;
              var getInitialTotPresAction = component.get('c.getInitialTotPres');
              var idParameter = component.get("v.recordId");
              getInitialTotPresAction.setParams({parameterId:idParameter});

              getInitialTotPresAction.setCallback(component, function (result) {
                  var state = result.getState();
                  if (component.isValid() && state === "SUCCESS") {
                      component.set("v.totalPrescritto", result.getReturnValue());
                  } else if (state === "ERROR") {
                      var errors = result.getError();
                      if (errors) {
                          if (errors[0] && errors[0].message) {
                              helper.showToastError(component, errors[0].message);
                          }
                      } else {
                          helper.showToastError(component, "An unknown error has occurred");
                          console.log("Unknown error");
                      }
                  } else {
                      helper.showToastError(component, "The operation was not completed");
                      console.log("Operation Incomplete");
                  }
              });

              $A.enqueueAction(getInitialTotPresAction);
          }
    
})