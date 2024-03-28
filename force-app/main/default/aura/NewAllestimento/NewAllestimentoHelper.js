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
    goToObject: function (component, id) {
        var objId = id;
        console.log("Object Id: " + objId);
        var context = component.get("v.UserContext");
        if (context != undefined) {
            if (context == 'Theme4t' || context == 'Theme4d') {
                console.log('VF in S1 or LEX');
                sforce.one.navigateToSObject(objId);
            } else {
                console.log('VF in Classic');
                window.location.assign('/' + objId);
            }
        } else {
            console.log('standalone Lightning Component');
            var event = $A.get("e.force:navigateToSObject");
            event.setParams({
                "recordId": objId
            });
            event.fire();
        }
    },
    setTipologieConfig: function (component) {
        console.log("[NewAllestimentoHelper.js][setTipologieConfig]");
        var helper = this;
        var getTipologieConfig = component.get("c.getTipologieConfig");
        getTipologieConfig.setParams({});
        getTipologieConfig.setCallback(component, function (a) {
            var state = a.getState();
            if (component.isValid() && state === "SUCCESS") {
                //console.log('[NewAllestimentoHelper.js][setTipologieConfig] callback tipologie: ' + JSON.stringify(a.getReturnValue()));
                console.log('[NewAllestimentoHelper.js][setTipologieConfig] callback allestimento: ' + JSON.stringify(component.get("v.allestimento")));
                var configurazioniTipologia = a.getReturnValue();
                component.set("v.configurazioniTipologia", configurazioniTipologia);
              	var keys = [];
               	for(var key in configurazioniTipologia)
                   	keys.push(key);
                component.set("v.tipologieAllestimento", keys);
                component.set("v.allestimento", component.get("v.allestimento"));
                if(component.get("v.allestimento").Id){
                    helper.typeChanged(component, true);
                    if(component.get("v.configurazioneSelezionata").Z_ImmagineProdotto__c)
                        helper.loadProdottiAllestimento(component);
                }
            } else if (state === "ERROR") {
                var errors = a.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during getTipologieConfig: " + errors[0].message);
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
        $A.enqueueAction(getTipologieConfig);
    },
    loadProdottiAllestimento: function(component){
        console.log("[NewAllestimentoHelper.js][loadProdottiAllestimento]" + JSON.stringify(component.get("v.allestimento")));
        var helper = this;
        var getProdottiAllestimento = component.get("c.getProdottiAllestimento");
        var isNew = (component.get("v.allestimento").Id) ? false : true;
        getProdottiAllestimento.setParams({
            "allestimentoId" : component.get("v.allestimento").Id
        });
        getProdottiAllestimento.setCallback(component, function (a) {
            var state = a.getState();
            if (component.isValid() && state === "SUCCESS") {
                console.log('[NewAllestimentoHelper.js][loadProdottiAllestimento] ProdottiAllestimento: ' + JSON.stringify(a.getReturnValue()));
                var prodottiAllestimento = a.getReturnValue();
                component.set("v.prodottiAllestimento", prodottiAllestimento);
            } else if (state === "ERROR") {
                var errors = a.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during loadProdottiAllestimento: " + errors[0].message);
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
        $A.enqueueAction(getProdottiAllestimento);
    },
    upsertAllestimento: function (component, openNew) {
        console.log("[NewAllestimentoHelper.js][upsertAllestimento] allestimento: " + JSON.stringify(component.get("v.allestimento")));
        var helper = this;
        var upsertAllestimento = component.get("c.upsertAllestimento");
        var isNew = (component.get("v.allestimento").Id) ? false : true;
        var allestimento = helper.concatProdottiCodes(component);
        upsertAllestimento.setParams({
            "allestimento" : allestimento,
            "richiestaId" : component.get("v.richiestaId")
        });
        upsertAllestimento.setCallback(component, function (a) {
            var state = a.getState();
            if (component.isValid() && state === "SUCCESS") {
                console.log('[NewAllestimentoHelper.js][upsertAllestimento] allestimento: ' + JSON.stringify(a.getReturnValue()));
                var allestimento = a.getReturnValue();
                var allestimenti = component.get("v.allestimenti");
                if(isNew){
                    allestimenti.push(allestimento);
                } else {
                    allestimenti = allestimenti.map(obj => (obj.Id == allestimento.Id) ? allestimento : obj);
                }
                component.set("v.allestimento", allestimento);
                component.set("v.allestimenti", allestimenti);
                helper.upsertProdottiAllestimento(component, openNew)
            } else if (state === "ERROR") {
                var errors = a.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during upsertAllestimento: " + errors[0].message);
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
        $A.enqueueAction(upsertAllestimento);
    },
    concatProdottiCodes: function(component){
        console.log("[NewAllestimentoHelper.js][concatProdottiCodes] Start");
        var allestimento = component.get("v.allestimento");
        console.log("[NewAllestimentoHelper.js][concatProdottiCodes] allestimento: " + JSON.stringify(allestimento));
        var prodottiAllestimento = component.get("v.prodottiAllestimento");
        console.log("[NewAllestimentoHelper.js][concatProdottiCodes] prodottiAllestimento: " + JSON.stringify(prodottiAllestimento));
        allestimento.Z_Prodotti__c = '';
        for(var i=0; i<prodottiAllestimento.length; i++){
            allestimento.Z_Prodotti__c += (allestimento.Z_Prodotti__c == '') ? 
                prodottiAllestimento[i].Z_ImmagineProdotto__r.Z_Codice__c : "; " + 
                prodottiAllestimento[i].Z_ImmagineProdotto__r.Z_Codice__c;
        }
        console.log("[NewAllestimentoHelper.js][concatProdottiCodes] allestimento: " + JSON.stringify(allestimento));
        component.set("v.allestimento", allestimento);
        return allestimento;
    },
    upsertProdottiAllestimento: function (component, openNew) {
        var helper = this;
        component.set("v.prodottiAllestimentoToDelete", helper.cleanProdottiAllestimento(component.get("v.prodottiAllestimentoToDelete")));
        component.set("v.prodottiAllestimento", helper.cleanProdottiAllestimento(component.get("v.prodottiAllestimento")));
        console.log("[NewAllestimentoHelper.js][upsertProdottiAllestimento] prodottiAllestimento: " + JSON.stringify(component.get("v.prodottiAllestimento")));
        console.log("[NewAllestimentoHelper.js][upsertProdottiAllestimento] prodottiAllestimentoToDelete: " + JSON.stringify(component.get("v.prodottiAllestimentoToDelete")));
        
        var updateProdottiAllestimento = component.get("c.updateProdottiAllestimento");
        var isNew = (component.get("v.allestimento").Id) ? false : true;
        updateProdottiAllestimento.setParams({
            "allestimentoId" : component.get("v.allestimento").Id,
            "prodottiAllestimento" : component.get("v.prodottiAllestimento"),
            "prodottiAllestimentoToDelete" : (component.get("v.prodottiAllestimentoToDelete").length > 0) ? component.get("v.prodottiAllestimentoToDelete") : null
        });
        updateProdottiAllestimento.setCallback(component, function (a) {
            var state = a.getState();
            if (component.isValid() && state === "SUCCESS") {
                console.log('[NewAllestimentoHelper.js][upsertProdottiAllestimento] result: ' + a.getReturnValue());
                var result = a.getReturnValue();
                
                helper.showToastSuccess(component, "Allestimento salvato");
                var closeModal;
        		console.log("[NewAllestimentoController.js][upsertAllestimento] openNew: " + openNew);
                if(openNew)
                    closeModal = component.get("v.closeModalAndOpenNew");
                else
                	closeModal = component.get("v.closeModal");
                $A.enqueueAction(closeModal);
            } else if (state === "ERROR") {
                var errors = a.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during upsertProdottiAllestimento: " + errors[0].message);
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
        $A.enqueueAction(updateProdottiAllestimento);
    },
    cleanProdottiAllestimento: function(prodottiAllestimento){
        for(var i=0; i<prodottiAllestimento.length; i++){
            delete prodottiAllestimento[i].Z_ImmagineProdotto__r;
        }
        return prodottiAllestimento;
	},
    openProducts: function(cmp){
    	$A.createComponent(
            "c:SelectProducts",
            {
                "aura:id" : "addProductsCmp",
                "prodottiAllestimento" : cmp.getReference("v.prodottiAllestimento"),
                "tipologiaAllestimento" : cmp.get("v.allestimento").Z_TipologiaAllestimento__c,
                "prodottiAllestimentoToDelete" : cmp.getReference("v.prodottiAllestimentoToDelete"),
                "richiestaId" : cmp.get("v.richiestaId"),
                "allestimento" : cmp.getReference("v.allestimento")
            },
            function(addProductsCmp, status, errorMessage){
                //Add the new button to the body array
                if (status === "SUCCESS") {
                    var body = cmp.get("v.productsModalBody");
                    body = addProductsCmp ;
                    cmp.set("v.productsModalBody", body);
                }
                else if (status === "INCOMPLETE") {
                    console.log("No response from server or client is offline.")
                    // Show offline error
                }
                else if (status === "ERROR") {
                    console.log("Error: " + errorMessage);
                    // Show error message
                }
            }
        );
	},
    clearProdotti : function(cmp){
        cmp.find("addProductsCmp").destroy();
    },
    typeChanged : function(cmp, exist) {
        var allestimento = cmp.get("v.allestimento");
        console.log("[NewAllestimentoController.js][typeChanged] allestimento: " + JSON.stringify(allestimento));
        if(!exist)
        	cmp.set("v.allestimento", {'sobjectType':'Z_AllestimentoPV__c', 'Z_TipologiaAllestimento__c':allestimento.Z_TipologiaAllestimento__c});
        var configs = cmp.get("v.configurazioniTipologia");
        var selectedConfig = (allestimento.Z_TipologiaAllestimento__c) ? configs[allestimento.Z_TipologiaAllestimento__c] : this.getEmptyConfig();
        selectedConfig = (selectedConfig) ? selectedConfig : this.getEmptyConfig();
        console.log("[NewAllestimentoController.js][typeChanged] configurazioneSelezionata: " + JSON.stringify(selectedConfig));
       
        cmp.set("v.configurazioneSelezionata", selectedConfig);
        cmp.set("v.Z_ValoriCaratteristicaAllestimento__c", 
                (selectedConfig.Z_ValoriCaratteristicaAllestimento__c) ? 
                selectedConfig.Z_ValoriCaratteristicaAllestimento__c.split(";") : 
               []
        );
        cmp.set("v.Z_ValoriInstallazione__c",
                (selectedConfig.Z_ValoriInstallazione__c) ? 
                selectedConfig.Z_ValoriInstallazione__c.split(";") : 
               []
        );
        cmp.set("v.Z_ValoriDimensione__c",
                (selectedConfig.Z_ValoriDimensione__c) ? 
                selectedConfig.Z_ValoriDimensione__c.split(";") :
               []
        );
        cmp.set("v.showDetails", (allestimento.Z_TipologiaAllestimento__c != 'hide'));
        cmp.set("v.disableSave", (allestimento.Z_TipologiaAllestimento__c == 'hide'));
    },
    removeProdottoAllestimento : function(cmp, immagineProdotto) {
        var helper = this;
        var prodottiAllestimento = cmp.get("v.prodottiAllestimento");
        var prodottiAllestimentoToDelete = cmp.get("v.prodottiAllestimentoToDelete");
        for(var i=0; i<prodottiAllestimento.length; i++){
            if(prodottiAllestimento[i].Z_ImmagineProdotto__c == immagineProdotto){
                if(prodottiAllestimento[i].Id)
                    prodottiAllestimentoToDelete.push(prodottiAllestimento[i]);
                prodottiAllestimento = helper.removeElementFromArray(prodottiAllestimento, prodottiAllestimento[i]);
                break;
            }
        }
        
        cmp.set("v.prodottiAllestimento", prodottiAllestimento);
        cmp.set("v.prodottiAllestimentoToDelete", prodottiAllestimentoToDelete);
	},
    removeElementFromArray : function(array, element){
        var index = array.indexOf(element);
        if (index > -1) {
          array.splice(index, 1);
        }
        return array;
    },
    getEmptyConfig : function(){
        return {
            'sobjectType':'Z_TipologiaAllestimento__c',
			'Z_CaratteristicaAllestimento__c': false,
            'Z_DimensionePersonalizzata__c': false,
            'Z_ImmagineProdotto__c': false,
            'Z_ValoriCaratteristicaAllestimento__c' : null
		};
    }
})