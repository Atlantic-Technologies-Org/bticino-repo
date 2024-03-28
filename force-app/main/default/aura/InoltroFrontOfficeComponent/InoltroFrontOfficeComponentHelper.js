/**
 * Created by mmarinelli on 30/10/2020.
 */

({
    retrieveQueue : function(component){
        var helper = this;
        var getAction = component.get('c.getQueue');
        getAction.setParams({
            tipoCaso:component.get('v.tipoCaso'),
            sistemi:component.get('v.sistemi')
        });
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

    },
    clonaRecord: function(component){
        var helper = this;
        var getAction = component.get('c.clonaRecordApex');
        console.log('###MIRKO:::component.get(v.esigenzaCliente):::'+component.get('v.esigenzaCliente'));
        console.log('###MIRKO:::component.get(v.statoPrev):::'+component.get('v.statoPrev'));

        getAction.setParams({
            recordId:component.get('v.recordId'),
            codaId:component.get('v.ownerFirst'),
            esiCli:component.get('v.esigenzaCliente'),
            statoPrev:component.get('v.statoPrev'),
        });
        getAction.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                $A.get('e.force:refreshView').fire();
            }
            else if (state === "ERROR") {
                var errors = result.getError();
                console.log(JSON.stringify(errors));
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