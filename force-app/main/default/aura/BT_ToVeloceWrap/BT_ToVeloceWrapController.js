({
	navigateToView : function(component, event, helper) {
        var destination = "c:" + event.getParam("view");
		var params=event.getParam("params");
		console.log('PARAMS ' + JSON.stringify(params));
         $A.createComponent(destination, { trattativa:params.trattativa,RigheMDN:params.RigheMDN,idCampaign:params.idCampaign,idContatto:params.idContatto,idAccount:params.idAccount},
            function(view) {
               var content = component.find("content");
               content.set("v.body", view);
//                component.set("v.body", view);
        });
     },
    doInit:function(component){
                var evt = $A.get("e.force:navigateToComponent");
                evt.setParams({
                    componentDef : "c:BT_ToVeloceWrap",
                    componentAttributes: {
                        recordId : component.get("v.recordId")
                    }
		        });
                evt.fire();
    }
})