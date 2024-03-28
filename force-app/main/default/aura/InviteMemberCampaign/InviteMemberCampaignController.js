({
	doInit : function(component, event, helper) {
        helper.retrieveCampaign(component);
        helper.retrieveEmail(component);
        helper.retrievePermission(component);
        helper.retrieveMemberStatus(component);
	},

	back: function (component, event, helper){
        var url = window.location.href;
        var value = url.substr(0,url.lastIndexOf('/') + 1);
        window.history.back();
        return false;
    },

	send : function(component, event, helper){
	    component.set("v.disabledButton", "true");
		helper.sendEmailHelper(component);
	}
})