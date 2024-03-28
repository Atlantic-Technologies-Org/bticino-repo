({
    doInit : function(component, event, helper) {
        helper.retrieveDestList(component);
    },
    overRender : function(component,event,helper){
        helper.responsiveCSSBS(component, event, helper);
    },
	clona : function(component, event, helper) {
		helper.clonaSelected(component, event, helper);
	}
})