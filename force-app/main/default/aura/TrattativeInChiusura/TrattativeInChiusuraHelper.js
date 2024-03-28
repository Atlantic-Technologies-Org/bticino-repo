/**
 * Created by Mattia on 10/05/2021.
 */

({
    retrieveTrattative : function(component, event, helper) {
        var action = component.get('c.getTrattative');
        console.log('test trattative ');
        action.setParams({
            idOpty : component.get('v.recordId')
        });
        console.log('test trattative 1');

        action.setCallback(this,function(response){
            console.log('test trattative 2');

            var state = response.getState();
            console.log('test trattative 2 ' + state);
            if(state === "SUCCESS") {
                var listTratt = response.getReturnValue();
                console.log('test trattative ' + JSON.stringify(listTratt));
                component.set('v.listTrattative', listTratt);
                this.setTableHeader(component);
            }else{
                var errors = response.getError();
                if(errors) {
                    console.log('error ' + JSON.stringify(errors));
                }
            }
        });
        $A.enqueueAction(action);

    },

    setTableHeader : function(component) {
        var headerColumns = [
            {"label": 'Name', "fieldName": 'idTratt', "type": 'url', "typeAttributes": { "label": { "fieldName": 'nameTratt' },"tooltip": { "fieldName": 'Name' }, "target": '_blank',  },"editable": false },
            {"label": 'Fase', "fieldName": "fase", "type": "text", "editable": false}
        ];
        component.set("v.tableHeader", headerColumns);
    },
});