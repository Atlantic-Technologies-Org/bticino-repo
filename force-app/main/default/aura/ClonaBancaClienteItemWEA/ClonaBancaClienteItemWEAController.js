/**
 * Created by ftrapani on 10/12/2019.
 */

({
    checkBoxEvent: function(component, event, helper) {

        var selectedRigheList = component.get('v.selectedRigheList');
        var selectedRows = [], checkboxes = component.find("checkbox");

        if(!checkboxes) {   // Find returns zero values when there's no items
            checkboxes = [];
        } else if(!checkboxes.length) { // Find returns a normal object with one item
            checkboxes = [checkboxes];
        }
        checkboxes
        .filter(checkbox => checkbox.get("v.value"))    // Get only checked boxes
        .forEach(checkbox => selectedRows.push(checkbox.get("v.name")));   // And get the labels
        //component.set("v.selectedCities", selected);    // Set to display
        //console.log('mychecks  ' + JSON.stringify(checkboxes[0].get("v.value")) + ' ' + JSON.stringify(checkboxes[0].get("v.name")));


        if(checkboxes[0].get("v.value")){
            selectedRigheList.push(checkboxes[0].get("v.name"));
        } else {
            selectedRigheList.splice(selectedRigheList.indexOf(checkboxes[0].get("v.name")),1);
        }


        component.set('v.selectedRigheList',selectedRigheList);

    },
});