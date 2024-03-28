({
    loadItemsToApproveList : function(component, event, helper) {
        var stringError = '';
        var action = component.get("c.loadItemsToApproveList");
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var listITAMap = response.getReturnValue();
                //console.log(JSON.stringify(listITAMap));
                 //console.log('listITAMap!=null ' + listITAMap!=null);
                 //console.log(' listITAMap.length all ' + Object.keys(listITAMap.All).length);

                 //console.log('listITAMap.length>0 ' + listITAMap.size>0);
                if(listITAMap!=null && Object.keys(listITAMap.All).length>0){

                    var itaWrapperTrattativeList = listITAMap.Trattative;
                    var itaWrapperList = listITAMap.All;
                    if(itaWrapperList!=null && itaWrapperList.length>0){
                        //console.log('ITA list ALL ' + JSON.stringify(itaWrapperList));
                        var itaWrapperListToShow = itaWrapperList.slice(0, 3);
                        component.set('v.itaWrapperListToShow',itaWrapperListToShow);
                        component.set('v.numberOfIAT',itaWrapperList.length);
                    }
                    if(itaWrapperTrattativeList!=null && itaWrapperTrattativeList.length>0){
                        //console.log('ITA list Trattative ' + JSON.stringify(itaWrapperTrattativeList));
                        //component.set('v.itaWrapperTrattativeList',itaWrapperTrattativeList);
                        component.set('v.isTrattativeItems',true);
                    }
                } else {

                    component.set('v.noItems',true);
                }
                console.log('ci sono item? ' + !component.get('v.noItems'));
                component.set('v.showSpinner',false);
            } else if (state === "INCOMPLETE") {
                stringError = "Errore sconosciuto (INCOMPLETE)";
            } else if (state === "ERROR") {

                var errors = response.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error message: " + errors[0].message);
                        stringError = errors[0].message;
                    }
                } else {
                    console.log("Unknown error");
                    stringError = "Errore sconosciuto";
                }
                component.set('v.showSpinner',false);
                component.set('v.showError',true);
                component.set('v.errorMessage',stringError);
            }
        });
        $A.enqueueAction(action);
    }
});