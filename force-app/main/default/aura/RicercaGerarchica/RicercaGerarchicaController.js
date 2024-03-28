/**
 * Created by Mattia on 19/02/2021.
 */

({
    init: function (component, event, helper) {
        var columns = [
            {
                type: 'text',
                fieldName: 'nameProduct',
                label: 'Nome Prodotto'
            }

        ];

        component.set('v.gridColumns', columns);

        helper.setProduct(component, event, helper);
    },

    selectRow : function (component,event, helper){
        var listId = [];
        var selectedRows = event.getParam('selectedRows');
        console.log('testiamo ' + JSON.stringify(selectedRows));
        var message = 'Impossibile selezionare:';
        var errore = false;
        for(var ind in selectedRows){
            if(selectedRows[ind].selectable){
                listId.push(selectedRows[ind].idProduct);
            }else{
                errore = true;
                message += '\n' +  selectedRows[ind].nameProduct;
            }
        }
        component.set('v.idNewOli',listId);
        component = component.find("tableProduct");
        component.set('v.selectedRows', listId);
        if(errore){
            var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": "Errore",
                "message": message,
                "type": "ERROR"
            });
            toastEvent.fire();
        }

    }
});