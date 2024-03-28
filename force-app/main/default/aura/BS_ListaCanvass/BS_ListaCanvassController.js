({
	doInit : function(component, event, helper) {
		var recordId = component.get('v.recordId');
		var preventiviSelezionatiList = component.get('v.preventiviSelezionatiList');

		var action = component.get('c.verifyCanvass');
		action.setParams({
			'preventiviList' : preventiviSelezionatiList
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {

				if(storeResponse != 'undefined'){

					var divCanvassListId = component.find('divCanvassList');
		   			$A.util.removeClass(divCanvassListId, 'hiddenDiv');
					$A.util.addClass(divCanvassListId, 'showDiv');
				}

				var storeResponse = response.getReturnValue();
				component.set('v.righeCanvassList',storeResponse);
				//component.set('v.loaded',true);
				//console.log('storeResponse ' + storeResponse);
			} else if (state === "INCOMPLETE") {
				component.set('v.loaded',true);
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
				component.set('v.loaded',true);
			}
		});
		$A.enqueueAction(action);
	},

	overRender : function(component,event,helper){
 	   helper.responsiveCSSBS(component, event, helper);
    },

	righeSelezionateList: function(component,event,helper){
		var selectedRows = [], checkboxes = component.find("checkboxCanvass");
		if(!checkboxes) {
			checkboxes = [];
		} else if(!checkboxes.length) {
			checkboxes = [checkboxes];
		}
		checkboxes
		.filter(checkbox => checkbox.get("v.value"))
		.forEach(checkbox => selectedRows.push(checkbox.get("v.name")));

		//console.log('mychecks selectedCanvass ' + JSON.stringify(selectedRows));

		var righeCanvass = component.get('v.righeCanvassList');
		var righeCanvassOriginale = component.get('v.righeCanvassList');
		//console.log('lista originale ' + JSON.stringify(righeCanvass));
		if(selectedRows.length>0){

			for(var sel in selectedRows){
				for(var ind in righeCanvass){
					//console.log('Originale ' + righeCanvass[ind].Z_CodiceProdotto__c + ' ' +  righeCanvass[ind].Id);
					//console.log('Selezionata ' + selectedRows[sel].Z_CodiceProdotto__c+ ' ' +  selectedRows[sel].Id);
					if(righeCanvass[ind].Id === selectedRows[sel].Id){
					righeCanvass.splice(ind, 1);
					break;
					}
				}
			}
		for(var ind in righeCanvass){
			//console.log('Originale non selezionata ' + righeCanvass[ind].Z_CodiceProdotto__c);
			righeCanvass[ind].Canvass__c = false;
		}

		righeCanvass.push.apply(righeCanvass, selectedRows);
		} else {
			for(var ind in righeCanvass){
				righeCanvass[ind].Canvass__c = false;
			}
		}

		righeCanvass.sort(function(a, b){return a.Name - b.Name}); //collegato all'order by della query in BS_UnisciPreventivi.verifyCanvassAndCountOLI
		//console.log('righe canvass modificate ' + JSON.stringify(righeCanvass));
		component.set('v.righeCanvassList', righeCanvass);
	},
})