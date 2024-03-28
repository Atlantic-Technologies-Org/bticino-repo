({
	responsiveCSSBS : function(component, event, helper) {
		var isMobile = $A.get("$Browser.isPhone");
		//console.log('isMobile ' +isMobile);
		if(!isMobile){
			var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

			for (var i = 0; i < dynamicTruncates.length; i++) {
			  $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
			}
		}
	},
})