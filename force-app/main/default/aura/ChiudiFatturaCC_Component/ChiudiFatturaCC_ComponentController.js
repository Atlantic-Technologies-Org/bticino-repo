/**
 * Created by mmarinelli on 10/09/2020.
 */

({
    doInit : function(component, event, helper) {

        var action = component.get('c.getFatturaCC');
        var recId = component.get('v.recordId');
        action.setParams({idFattura : recId});
        action.setCallback(component, function (result) {
            var state = result.getState();
            console.log('getFatturaCC::'+state);
            if (state === "SUCCESS") {
                var ret = result.getReturnValue();
                component.set("v.fattura", ret);
                if(ret.Z_Stato__c != "Aperto"){
                  component.set("v.errorMessage", "E' possibile richiedere la chiusura quando lo stato corrisponde ad Aperto");
                  component.set("v.bError",true);
                  //\' possibile richiedere la chiusura quando lo stato corrisponde a '+
                  //  						Cost.FattCC_STAGE_APERTO
                }
                else{
                    var action2 = component.get('c.chiudiFattura');
                    var recId = component.get('v.recordId');
                    action2.setParams({idFattura : recId});
                    action2.setCallback(component, function (result) {
                        var state = result.getState();
                        console.log('chiudiFattura::'+state);
                        if (state === "SUCCESS") {
                            var ret = result.getReturnValue();
                            component.set("v.errorMessage", ret);
                            console.log("###MIRKOSIMONE:::"+ ret);
                            if(ret == null){
                                component.set("v.bError",false);
                                component.set("v.errorMessage", null);
                                $A.get("e.force:closeQuickAction").fire();
                                var navEvt = $A.get("e.force:navigateToSObject");
                                navEvt.setParams({
                                  "recordId": recId,
                                  "slideDevName": "related"
                                });
                                navEvt.fire();

                                $A.get('e.force:refreshView').fire();
                                //window.open('/'+component.get('v.recordId'),'_self')

//

                            }
                            else{
                                component.set("v.bError",true);
                                component.set("v.errorMessage", ret);
                            }
                        }
                        else if (state === "INCOMPLETE") {
                            console.log("Operation Incomplete");
                            // do something
                        }
                        else if(state === "ERROR"){
                            var errors = result.getError();
                            if (errors) {

                            } else {
                                console.log("Unknown error");
                            }
                        }
                    });
                    $A.enqueueAction(action2);
                }
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");

                // do something
            }
            else if(state === "ERROR"){
                var errors = result.getError();
                console.log('###MIRKOSIMONE::errors::'+JSON.stringify(errors));
                if (errors) {

                } else {
                    console.log("Unknown error");
                }
            }
        });
        $A.enqueueAction(action);

    }
});