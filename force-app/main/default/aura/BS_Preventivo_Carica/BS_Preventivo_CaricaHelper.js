({
	doInitCall : function(component) {
        var urlEvent = $A.get("e.force:navigateToURL");
        urlEvent.setParams({"url": '/apex/Preventivo_Carica'});
        urlEvent.fire();
	}
})