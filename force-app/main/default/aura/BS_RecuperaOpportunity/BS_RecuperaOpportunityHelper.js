({
	getOptyList : function(component, event, helper) { //function richiamata al doInit

		console.log('H: BS_RecuperaOpportunityController - getOptyList');
		var recordId = component.get('v.recordId');
		var optyType = component.get('v.optyType');
		var action = component.get('c.getOpty');

		action.setParams({
				optyType : optyType,
				recordId : recordId

		});
		action.setCallback(this, function(response) {
        	var state = response.getState();
        	if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				component.set("v.optyList", storeResponse);

				var selectedRowsIds = [];
				var selectedOptys = [];
				for(var ind in storeResponse){
					if(storeResponse[ind].Sincronizzato__c){
						selectedRowsIds.push(storeResponse[ind].Id);
						selectedOptys.push(storeResponse[ind]);
					}
				}

				if(selectedRowsIds.length>0){
					//component.find("optyListDT").set("v.selectedRows", selectedRowsIds);
	 			   	component.set('v.selectedOptyList',selectedOptys);
				}

			} else if (state === "INCOMPLETE") {
				// do something
        	} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},

	updateOptyList: function(component, event, helper) { //function richiamata alla selezione di opportunità dal dataloader
		/*console.log('C: BS_RecuperaOpportunityController - updateSelectedOptyList');
		var selectedOptyList = event.getParam('selectedRows');
		console.log('selectedOptyList ' + selectedOptyList);*/
		var selectedRows = [], checkboxes = component.find("checkboxOpty");
		if(!checkboxes) {   // Find returns zero values when there's no items
			checkboxes = [];
		} else if(!checkboxes.length) { // Find returns a normal object with one item
			checkboxes = [checkboxes];
		}
		checkboxes
		.filter(checkbox => checkbox.get("v.value"))    // Get only checked boxes
		.forEach(checkbox => selectedRows.push(checkbox.get("v.name")));   // And get the labels

		console.log('mychecks ' + selectedRows);
		component.set('v.selectedOptyList',selectedRows);
	},
	responsiveCSSOpty : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableOpty"]');
		console.log(responsiveTableBS);
		console.log(JSON.stringify(responsiveTableBS));
		$A.util.addClass(responsiveTableBS, 'slds-table');
		$A.util.addClass(responsiveTableBS, 'slds-table_bordered');
		$A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
		$A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
		$A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
		$A.util.addClass(responsiveTableBS, 'slds-wrap');


		var isMobile = $A.get("$Browser.isPhone");
		console.log('isMobile ' +isMobile);
		if(!isMobile){
			var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

			for (var i = 0; i < dynamicTruncates.length; i++) {
			  $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
			}
		}
	}
})