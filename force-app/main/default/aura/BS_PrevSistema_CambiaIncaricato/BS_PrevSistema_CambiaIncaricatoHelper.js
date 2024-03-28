({
	responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBS"]');
		console.log(responsiveTableBS);
		console.log(JSON.stringify(responsiveTableBS));
		$A.util.addClass(responsiveTableBS, 'slds-table');
		$A.util.addClass(responsiveTableBS, 'slds-table_bordered');
		$A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
		$A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
		$A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
		$A.util.addClass(responsiveTableBS, 'slds-wrap');


		var isMobile = $A.get("$Browser.isPhone");
		console.log('isMobile ' +isMobile);
		if(!isMobile){
			var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

			for (var i = 0; i < dynamicTruncates.length; i++) {
				$A.util.addClass(dynamicTruncates[i], 'slds-truncate');
			}
		}
	},

showToast : function(component, event, helper, errmsg, type, title ) {

	var toastEvent = $A.get("e.force:showToast");
	toastEvent.setParams({
		"title": title,
		"message": errmsg,
		"type" : type,
		"duration" : 8000
	});
	toastEvent.fire();
}
})