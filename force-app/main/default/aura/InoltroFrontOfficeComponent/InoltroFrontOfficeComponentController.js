/**
 * Created by mmarinelli on 30/10/2020.
 */

({
    doInit : function(component, event, helper) {
        var getRecordAction = component.get('c.getCase');
        getRecordAction.setParams({recordId:component.get('v.recordId')});
        getRecordAction.setCallback(component, function (result) {
            var stateRecord = result.getState();
            if (component.isValid() && stateRecord === "SUCCESS") {
                var ticket = result.getReturnValue();
                component.set("v.ticket",ticket);
				component.set("v.statoPrev",ticket.StatoPrev__c);
                component.set("v.esigenzaCliente",ticket.Z_Esigenza_Cliente__c);
                component.set("v.tipoCaso",ticket.Tipo__c);
                component.set("v.sistemi",ticket.Sistemi__c);

                console.log('ticket.OwnerId: ' + ticket.OwnerId);
                if(ticket.OwnerId.startsWith("005")){
                    component.set("v.checkOwner",true);
                }
                helper.retrieveQueue(component);



            }
            else if (stateRecord === "ERROR") {
                var errors = result.getError();
                var mirko = JSON.stringify(errors);
                console.log(mirko);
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

    },
    inoltra : function(component, event, helper) {
        helper.clonaRecord(component);
    },
    cancellaOperazione : function(component, event, helper){
        $A.get('e.force:refreshView').fire();
    }

});