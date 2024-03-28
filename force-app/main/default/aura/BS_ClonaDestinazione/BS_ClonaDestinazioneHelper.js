({
    responsiveCSSBS : function(component, event, helper) {
        var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBS"]');
        console.log(responsiveTableBS);
        console.log(JSON.stringify(responsiveTableBS));
        $A.util.addClass(responsiveTableBS, 'slds-table');
        $A.util.addClass(responsiveTableBS, 'slds-table_bordered');
        $A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
        $A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
        $A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
        $A.util.addClass(responsiveTableBS, 'slds-wrap');
        var isMobile = $A.get("$Browser.isPhone");

        if(!isMobile){
            var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

            for (var i = 0; i < dynamicTruncates.length; i++) {
                $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
            }
        }
    },
    retrieveDestList : function(component, event, helper) {
		var helper = this;
		var action = component.get('c.getListDestMerce');
        var recId = component.get('v.recordId');
        action.setParams({parameterId : recId});
        action.setCallback(component, function (result) {
            var state = result.getState();
            if (state === "SUCCESS") {
                component.set("v.destinazioneListWR", result.getReturnValue());
                var lista = component.get("v.destinazioneListWR");
                if(lista.length < 1){
                    component.set("v.messaggioErrore","Il cliente non ha Destinazioni Merci da clonare.");
                }
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");
            }
            else if(state === "ERROR"){
                var errors = result.getError();
                console.log("Operation Error::"+JSON.stringify(errors));
            }
        });
        $A.enqueueAction(action);
    },
    clonaSelected : function(component, event, helper) {
        var helper = this;
        var action = component.get('c.clonaDestinazioni');
        var destinazioniList = component.get('v.destinazioneListWR');
        var list2Clone = [];
        
        for (var j = 0; j < destinazioniList.length; j++) {
            if((destinazioniList[j].bSelezionato)==true){
                list2Clone.push(destinazioniList[j].idDest);
            }
        }
        console.log('##MIRKO::'+JSON.stringify(list2Clone));
        action.setParams({listId:list2Clone});
        action.setCallback(component, function (result) {
            var state = result.getState();
            if (state === "SUCCESS") {
                $A.get('e.force:refreshView').fire();
                $A.get("e.force:closeQuickAction").fire();
            }
            else if (state === "INCOMPLETE") {
                console.log("Operation Incomplete");
            }
			else if(state === "ERROR"){
				var errors = result.getError();
				console.log("Operation Error::"+JSON.stringify(errors));
			}
			            
        });
		$A.enqueueAction(action);
    }
})