({
	next: function (component, event, helper) {
		helper.previousNextFunction(component, event, helper, 'next');	
	},
	previous: function (component, event, helper) {
		helper.previousNextFunction(component, event, helper, 'previous');
	}
})