/**
 * Created by dgagliardi on 25/09/2020.
 */

({
    conferma : function(component, event, helper){
        var recordId = component.get('v.recordId');
        var action = component.get("c.aggiorna");
        action.setParams({recordId:recordId});
        action.setCallback(this, function(a) {
            var state = a.getState();
            console.log("STATE::"+state);
            if (state === "SUCCESS") {
                console.log("SUCCESS::");
                $A.get('e.force:refreshView').fire();
            }
            else if (state === "ERROR") {
                console.log("ERROR::");
                var errors = a.getError();
                console.log('###MIRKOSIMONE::errors::'+JSON.stringify(errors));
            }
            else {
                console.log("BO");
            }

        });
        $A.enqueueAction(action);
        /*
                 system.debug('&&&& Account ');
                 account = [Select 	Z_IDCliente__c, Z_DataOraFreschezza__c, Z_Freschezza__c
                         From Account
                         Where account.Z_IDCliente__c = :caso.Z_Codice_Cliente__c];

                 account.Z_DataOraFreschezza__c = datetime.now();
                 account.Z_Freschezza__c  = '1';
                 update account;
                }
        */
    }
    /*selectAggiornaFreschezza : function( cmp, event, helper) {
        var actionAPI = cmp.find("quickActionAPI");
        var args = {actionName: "Account.AggiornaFreschezza"};
        actionAPI.selectAction(args).then(function(result){
            //Action selected; show data and set field values
        }).catch(function(e){
            if(e.errors){
                console.error(e.errors);
                //If the specified action isn't found on the page, show an error message in the my component
            }
        });
    },

    updateCaseStatusAction : function( cmp, event, helper ) {
        var actionAPI = cmp.find("quickActionAPI");
        var accountId = cmp.get("v.caso.AccountId");
        console.log(accountId);
        var fields = {accountName: {Id: accountId}};
        var args = {actionName: "Account.AggiornaFreschezza", entityName: "Account", targetFields: fields};
        actionAPI.setActionFieldValues(args).then(function(){
            actionAPI.invokeAction(args);
        }).catch(function(e){
            console.error(e.errors);
        });
    }*/
})