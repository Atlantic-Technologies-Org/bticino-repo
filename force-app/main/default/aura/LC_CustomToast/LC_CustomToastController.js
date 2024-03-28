({
	delayCloseToast : function(component, event, helper) {
        if(component.get("v.visible"))
            window.setTimeout(
                $A.getCallback(function() {
                    if (component.isValid()) {
                        component.set("v.visible", false);
                    }
                }), component.get("v.duration")
            );
	},
    closeToast : function(component, event, helper) {
        component.set("v.text", "");
        component.set("v.visible", false);
    },
    showToast : function(component, event){
        console.log("showToast Type: " + event.getParam("type"));
        component.set("v.type", event.getParam("type"));
        console.log("showToast Text: " + event.getParam("text"));
        component.set("v.text", event.getParam("text"));
        if(!event.getParam("close")){
            if(event.getParam("duration"))
            	component.set("v.duration", event.getParam("duration"));
            component.set("v.visible", true);
            console.log("showToast");
        }
        else{
            component.set("v.visible", false);
            console.log("hideToast");
        }
    }
})