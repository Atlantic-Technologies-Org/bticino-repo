/**
 * Created by dgagliardi on 29/10/2020.
 */

({

    doInit: function(component, event, helper){
        var recordId = component.get("v.recordId");
        console.log('recordId: ' + recordId);
        var action = component.get("c.getRecord");
        action.setParams({
            "recordId" : recordId
            });
        action.setCallback(this, function(response) {
           var state = response.getState();
           console.log('state: ' + state);
           if (state === "SUCCESS") {
               var caso = response.getReturnValue();
               component.set('v.record', caso);

               if(caso.Z_Caso_Oggetto__c == 'Doc. Tecnica' || caso.Z_Caso_Oggetto__c == 'Doc. Commerciale'){
                   component.set("v.checkOggetto", true);
               }

           }else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error during bCheckMacrocategoria: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
    },

    salvaDoc: function(component, event, helper){

        var casoId = component.get("v.recordId");
        var checkOgg = component.get("v.checkOggetto");

        var action = component.get("c.getRecord");
        action.setParams({
            "recordId" : casoId
            });
        action.setCallback(this, function(response) {
           var state = response.getState();
           console.log('state: ' + state);
           if (state === "SUCCESS") {
               var caso = response.getReturnValue();

                var action2 = component.get("c.aggiuntaDocumentazioneTecncicaTkt");
                action2.setParams({
                   "caseOrig" : caso,
                   "caseClone" : caso
                });
                action2.setCallback(this, function(response) {
                    var state = response.getState();
                    console.log('state: ' + state);
                    if (state === "SUCCESS") {
        
                    if(checkOgg == false){
                        var oggettoSelected = component.find("oggettoId").get("v.value");
        
                        var a1 = component.get("c.saveOggettoCase");
                            a1.setParams({
                            "caseId" : casoId,
                            "oggetto" : oggettoSelected
                        });
                        a1.setCallback(this, function(response) {
                            var state = response.getState();
                            console.log('state: ' + state);
                            if (state === "SUCCESS") {
        
                            }else if (state === "ERROR") {
                                var errors = response.getError();
                                if (errors) {
                                    if (errors[0] && errors[0].message) {
                                        console.log("Error during bCheckMacrocategoria: " + errors[0].message);
                                    }
                                } else {
                                    console.log("Unknown error");
                                }
                            }
                        });
                        $A.enqueueAction(a1);
                    }
        
                    $A.get('e.force:refreshView').fire();
                  }else if (state === "ERROR") {
                       var errors = response.getError();
                       if (errors) {
                           if (errors[0] && errors[0].message) {
                               console.log("Error during bCheckMacrocategoria: " + errors[0].message);
                           }
                       } else {
                           console.log("Unknown error");
                       }
                   }
               });
               $A.enqueueAction(action2);

           }else if (state === "ERROR") {
                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error during bCheckMacrocategoria: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);
        
    },

    annulla: function(component, event, helper){
        $A.get('e.force:refreshView').fire();
    }
});