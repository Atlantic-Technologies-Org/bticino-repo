({
	doInit : function(component, event, helper) {
        console.log('test rtopty' + component.get('v.rtOpty'));
	},
	checkUnchekAll: function (component, event, helper) {
		var isPN = component.get('v.isPN');
		
		if(isPN){
			var checkCmp = component.find("checkboxHeaderPN");
			component.set('v.checkAllPN',checkCmp.get("v.value"));
		} else {
			var checkCmp = component.find("checkboxHeaderNPN");
			component.set('v.checkAllNPN',checkCmp.get("v.value"));
		}

	}
})