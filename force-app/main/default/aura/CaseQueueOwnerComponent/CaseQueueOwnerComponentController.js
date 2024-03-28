/**
 * Created by mmarinelli on 23/09/2020.
 */

({
    doInit : function(component, event, helper) {
        var servizioInput = component.get('v.servizio');
        if(servizioInput == null ||servizioInput == ''){
            component.set('v.showButton',true);
            var getRecordAction = component.get('c.getCase');
            getRecordAction.setParams({recordId:component.get('v.recordId')});
            getRecordAction.setCallback(component, function (result) {
            var stateRecord = result.getState();
            if (component.isValid() && stateRecord === "SUCCESS") {
                var ticket = result.getReturnValue();
                component.set("v.ticket",ticket);
                component.set("v.servizio",ticket.Z_Caso_Servizio__c);
                helper.retrieveQueue(component);
/*
                var getAction2 = component.get('c.getQueue');
                getAction2.setParams({servizio:component.get('v.servizio')});
                getAction2.setCallback(component, function (result) {
                    var state2 = result.getState();
                    if (component.isValid() && state2 === "SUCCESS") {
                        let lista = result.getReturnValue();
                        component.set("v.picklistValues",lista);
                        if(lista.length ==1){
                            component.set("v.ownerFirst",lista[0].value);
                        }

                    }
                    else if (state2 === "ERROR") {
                        var errors = result.getError();
                        if (errors) {
                            if (errors[0] && errors[0].pageErrors[0].message) {}
                        }
                        else {
                            console.log("Unknown error");
                        }
                    }
                    else {
                        console.log("Operation Incomplete");
                    }

                });
                $A.enqueueAction(getAction2);
*/



            }
            else if (stateRecord === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].pageErrors[0].message) {
                    }
                }
                else {
                    console.log("Unknown error");
                }
            }
            else {
                console.log("Operation Incomplete");
            }

            });
            $A.enqueueAction(getRecordAction);
        }
        else{
            component.set('v.showButton',false);
            helper.retrieveQueue(component);
/*
            var getAction = component.get('c.getQueue');
            getAction.setParams({servizio:component.get('v.servizio')});
            getAction.setCallback(component, function (result) {
                var state = result.getState();
                if (component.isValid() && state === "SUCCESS") {
                    let lista = result.getReturnValue();
                    component.set("v.picklistValues",lista);
                    if(lista.length ==1){
                        component.set("v.ownerFirst",lista[0].value);
                    }

                }
                else if (state === "ERROR") {
                    var errors = result.getError();
                    if (errors) {
                        if (errors[0] && errors[0].pageErrors[0].message) {}
                    }
                    else {
                        console.log("Unknown error");
                    }
                }
                else {
                    console.log("Operation Incomplete");
                }

            });
            $A.enqueueAction(getAction);
*/
        }

    },
    salva: function(component, event, helper) {
        helper.updateRecord(component);
    }
});