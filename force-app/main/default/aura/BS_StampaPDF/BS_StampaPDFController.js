({
	doInit : function(component, event, helper) {
		component.set('v.columns', [
			{label: 'Elenchi correlati selezionabili', fieldName: 'label', type: 'text'},
		]);

		var action = component.get("c.getElenchiCorrelatiMap");
	   	action.setCallback(this, function(response){

			console.log('response ' + JSON.stringify(response.getReturnValue()));
			component.set("v.allElenchiCorrelati", response.getReturnValue());
		});
	   	$A.enqueueAction(action);
	},

	updateLinkParameters: function(component, event, helper) {
		var selectedRows = event.getParam('selectedRows'); //lista prodotti flaggati dall'elenco
		component.set('v.selectedElenchiCorrelati',selectedRows)
		//console.log('cl ' + JSON.stringify(selectedRows));
		//var linkStampaPDF = component.get('v.linkStampaPDF');
	},

	goToSTampaPDF: function(component, event, helper) {
		var recordId = component.get('v.recordId');

		var elenchiSelezionati = component.get('v.selectedElenchiCorrelati');
		var paramUrls='';
		if(elenchiSelezionati.length>0){
			for(var ind in elenchiSelezionati){
				paramUrls+='&'+elenchiSelezionati[ind].value+'=true';
			}
		}

		var redirectToUrl = '/apex/PrintPrg?idPRG='+recordId+paramUrls;
		window.open(redirectToUrl, '_blank');
		$A.get("e.force:closeQuickAction").fire()
		console.log('redirectToUrl ' + redirectToUrl);
	}
})