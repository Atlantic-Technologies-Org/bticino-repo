({
	overRender : function(component,event,helper){
			helper.responsiveCSSBS(component, event, helper);
	},

	toggleMoreInfo: function(component, event, helper){
			var toggleSection = component.find("moreInfo");
			$A.util.toggleClass(toggleSection, "toggle");

			var toggleButtonDown = component.find("showMoreInfo");
			$A.util.toggleClass(toggleButtonDown, "toggle");

			var toggleButtonUp = component.find("hideMoreInfo");
			$A.util.toggleClass(toggleButtonUp, "inverseToggle");
	},

	doInit : function(component, event, helper) {
        console.log("BOBH2O - DO INIT");
        
        // Definisco la action per il controllo del profilo
        //var actionCheckProfile = component.get("c.checkProfile");
        var actionCheckProfile = component.get("c.erogaInteroRecupero");
        actionCheckProfile.setParams({idTrattativa : component.get("v.recordId")});

        actionCheckProfile.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                component.set("v.retval", response.getReturnValue());
            }
            else if (state === "INCOMPLETE") {
                component.set("v.retval",'INCOMPLETO - Errore erogazione Intero Recupero');
            }
                else if (state === "ERROR") {
                    component.set("v.retval",'ERRORE - Errore erogazione Intero Recupero');
                }
        });
        $A.enqueueAction(actionCheckProfile);
	},

	close : function(component,event,helper){
			var dismissActionPanel = $A.get("e.force:closeQuickAction");
			dismissActionPanel.fire();
	}
})