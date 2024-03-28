/**
 * Created by gvitanza on 18/09/2020.
 */

({
    init : function(component, event, helper){
        helper.retrieveRecord(component, event, helper);
    },

    enableButton : function(component, event, helper){
        var sv = component.get("v.value0");
        if(sv != ""){
            component.set("v.isChanged", false);
        } else{
            component.set("v.isChanged", true);
        }
    },

    handleClick : function(component, event, helper){
       var toastEvent = $A.get("e.force:showToast");
       toastEvent.setParams({
           title : 'Success',
           message: 'Record successfully updated!',
           messageTemplate: 'Record {0} created! See it {1}!',
           duration:' 5000',
           key: 'info_alt',
           type: 'success',
           mode: 'pester'
       });
       var recordId = component.get("v.recordId");
       var selectedValues = component.get("v.value0");
       console.log('handleClick ----> ' + selectedValues);
       var action = component.get("c.updateCase");
       action.setParams({
                             "recordId" : recordId,
                             "selectedValue" : selectedValues
                        });
       action.setCallback(this, function(response) {  //SENDING THE RECORD ID FOR UPDATING THE FIELD
           var state = response.getState();
           if (state === "SUCCESS") {
               var rId = component.get("v.recordId");
               toastEvent.fire();
               window.open('/apex/Clona_Singolo_Caso?id='+ rId); //LAUNCHING THE VF PAGE FOR CLONING THE CASE
           }
           // error handling when state is "INCOMPLETE" or "ERROR"
       });
            $A.enqueueAction(action);
    }
});