({
	checkBoxEvent : function(component, event, helper) {
		var selectedDocList = component.get('v.selectedDocList');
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
		if(checkboxes[0].get("v.value")){
			//alert(JSON.stringify(checkboxes[0].get("v.name")));
			selectedDocList.push(checkboxes[0].get("v.name"));
		} else {
			selectedDocList.splice(selectedDocList.indexOf(checkboxes[0].get("v.name")),1);
		}

		component.set('v.selectedDocList',selectedDocList);
	}
})