({
	checkBoxEvent : function(component, event, helper) {
		var selectedPreventiviList = component.get('v.selectedPreventiviList');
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

			selectedPreventiviList.push(checkboxes[0].get("v.name"));
			component.set('v.showPrevDocs',true);
		} else {
			selectedPreventiviList.splice(selectedPreventiviList.indexOf(checkboxes[0].get("v.name")),1);
			component.set('v.showPrevDocs',false);
		}

		console.log('selectedPreventiviList ' + JSON.stringify(selectedPreventiviList));
		component.set('v.selectedPreventiviList',selectedPreventiviList);
	},

	viewSelectedDocs : function(component, event, helper) {
		var selectedDocPrevList = component.get('v.selectedDocPrevList');
		console.log('documenti preventivo modificati ' + JSON.stringify(selectedDocPrevList));
		var myObject = {};
		myObject.preventivo = component.get('v.preventivo');
		myObject.listaDocs =component.get('v.selectedDocPrevList');

		var selectedPreventiviAndDocsList = component.get('v.selectedPreventiviAndDocsList');
		selectedPreventiviAndDocsList.push(myObject);


		component.set('v.selectedPreventiviAndDocsList',selectedPreventiviAndDocsList);
	},

	doInit : function(component, event, helper) {
		console.log('INIT riga caricata');
		var preventivoAndDocs = component.get('v.preventivoAndDocs');

		console.log('my prev ' + JSON.stringify(preventivoAndDocs.preventivo));
		console.log('my docs ' + JSON.stringify(preventivoAndDocs.listaDocs));
		component.set('v.docPrevList',preventivoAndDocs.listaDocs);
		component.set('v.preventivo',preventivoAndDocs.preventivo);

        if(component.get('v.rtOpty')!= undefined && component.get('v.rtOpty')!=null && component.get('v.rtOpty') !='' && component.get('v.rtOpty').includes('Cliente')){
            component.find("checkbox").set('v.value',true);
            var selectedPreventiviList = component.get('v.selectedPreventiviList');
            selectedPreventiviList.push(component.find("checkbox").get("v.name"));
            console.log('selectedPreventiviList ' + JSON.stringify(selectedPreventiviList));
            component.set('v.selectedPreventiviList',selectedPreventiviList);
        }
	},
	setCheckbox: function(component, event, helper) {
	    var prev = component.get('v.preventivo');
        console.log('preventivo controller ' + JSON.stringify(prev));
        console.log('rtOpty controller ' + component.get('v.rtOpty'));

        if(component.get('v.rtOpty')!= undefined && component.get('v.rtOpty')!=null && component.get('v.rtOpty') !='' && component.get('v.rtOpty').includes('Cliente')  && prev!=null && prev!=undefined && (prev.Sincronizzato__c==true || prev.Sincronizzato__c=='true')){
            component.find("checkbox").set('v.value',true);
            var selectedPreventiviList = component.get('v.selectedPreventiviList');
            selectedPreventiviList.push(component.find("checkbox").get("v.name"));
            console.log('selectedPreventiviList ' + JSON.stringify(selectedPreventiviList));
            component.set('v.selectedPreventiviList',selectedPreventiviList);
        }
        helper.disableCheck(component,event,helper);
    },


})