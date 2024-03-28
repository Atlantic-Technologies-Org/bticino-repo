/**
 * Created by ftrapani on 02/02/2021.
 */

({
    formatHelper: function (component, valueRow, idRow){
        var oliList= component.get('v.oliList');
        var oliFormattedList = [];

        console.log('formatHelper ' + idRow + ' ' + valueRow);

        for(var ind in oliList){
            if(oliList[ind].ScontoBase__c==valueRow && idRow.includes('scontoBase')){
                oliList[ind].ScontoBase__c = Number(valueRow);
                console.log('oliList[ind].ScontoBase__c ' + oliList[ind].ScontoBase__c);
                console.log('oliList[ind].ScontoBase__c ' + oliList[ind].ScontoBase__c);

            } else if(oliList[ind].ScontoFinale__c==valueRow && idRow.includes('scontoFinale')){
                oliList[ind].ScontoFinale__c = Number(valueRow);
                console.log('oliList[ind].ScontoFinale__c ' + oliList[ind].ScontoFinale__c);
            } else if(oliList[ind].NettoIQ__c==valueRow &&  idRow.includes('nettoIQ')){
                oliList[ind].NettoIQ__c = Number(valueRow);
                console.log('oliList[ind].NettoIQ__c ' + oliList[ind].NettoIQ__c);
            }
            oliFormattedList.push(oliList[ind]);
        }
        component.set('v.oliList',oliFormattedList);
    },

    deleteOli : function(component, event, helper, idRow) {
        var idOliToDelete = idRow;
        var action = component.get('c.deleteOli');
        action.setParams({
            'idOliToDelete' : idOliToDelete
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                this.showToast(component, event, helper, storeResponse, 'La riga è stata cancellata con successo', 'success');
                //$A.get('e.force:refreshView').fire();

            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if(errors && Array.isArray(errors) && errors.length > 0)
                    message = errors[0].message;



                // 'error', 'warning', 'success', or 'info'.
                this.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministratore del sistema', 'error');
                console.error(message);
                //$A.get("e.force:closeQuickAction").fire();
            }
        });
        $A.enqueueAction(action);
    },

    showToast : function(component, event, helper, messageTitle, message, type ) {

        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": messageTitle,
            "message": message,
            "type" : type
        });
        toastEvent.fire();
    },
});