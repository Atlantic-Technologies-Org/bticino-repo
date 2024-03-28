({
	next: function (component, event, helper) {
		component.set('v.verifyInsert',false);
		helper.previousNextFunction(component, event, helper, 'next');	
	},
	previous: function (component, event, helper) {
		component.set('v.verifyInsert',false);
		helper.previousNextFunction(component, event, helper, 'previous');
	},
})