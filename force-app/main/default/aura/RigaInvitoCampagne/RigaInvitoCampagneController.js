({
	init : function(component, event, helper) {
        var checked = component.get("v.checked");
        //console.log("init:checked: "+checked)
	},
    inputChanged : function(component, event, helper) {
        var isChecked = component.get("v.checked");
        console.log("§§§checked: "+isChecked)
		var campaign = component.get("v.item");
        var campaignsInv = component.get("v.campaignsForInvite");
        
        if(isChecked)
            campaignsInv.push(campaign);
        else{
			var index = campaignsInv.indexOf(campaign);
            if (index > -1)
                campaignsInv.splice(index, 1);
        }
        console.log("CampaignsForInvite: " + JSON.stringify(campaignsInv.length));
        component.set("v.campaignsForInvite", campaignsInv);
	},
    updateCheckboxValue : function(component, event) {
        var value = event.getParam("value");
        component.set("v.checked", value);
    }
})