/**
 * Created by mmarinelli on 25/09/2020.
 */

({
    retrieveQueue : function(component){
        var helper = this;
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
                console.log('###ERROR::'+JSON.stringify(errors));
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
        $A.enqueueAction(getAction);

    },
    updateRecord: function(component){
        var helper = this;
        var getAction = component.get('c.saveRecord');
        getAction.setParams({ticket:component.get('v.ticket'),codaId:component.get('v.ownerFirst')});
        getAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                $A.get('e.force:refreshView').fire();
                //$A.get("e.force:closeQuickAction").fire();


            }
            else if (state === "ERROR") {
                var errors = result.getError();
                console.log('###ERRORAAA::'+JSON.stringify(errors));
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
    }
});