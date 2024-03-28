({
	doInit : function(component, event, helper) {
		//console.log('height ' + screen.height);
		var calcoloHeight =  screen.height-(screen.height*10/100);
		var screenHeight =  calcoloHeight+'px';
		//console.log('height ' + screen.height + ' calcoloHeight ' + calcoloHeight);
		component.set('v.screenHeight',screenHeight)
	},
	goToRicercaProdotti : function(component, event, helper) {
		component.set('v.viewComponent',1);
	},

	goToDisponibilitaMagazzino : function(component, event, helper) {
		console.log('prod ' + JSON.stringify(component.get('v.oProductList')));
		helper.callDisponibilitaMagazzinoWS(component, event, helper);

	},
})