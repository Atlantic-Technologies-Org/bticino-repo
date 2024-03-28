({

	responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableConfProd"]');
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
    getUtilityCS : function(component, event, helper){

        var getUtil = component.get("c.getUtility");

        getUtil.setCallback(this, function(response) {
            if (component.isValid() && response !== null && response.getState() == 'SUCCESS') {
                component.set("v.utility", response.getReturnValue());
                console.log("getUtility loaded.");
            } else {
                console.log("Failed to load getUtility.");
            }
        });
        $A.enqueueAction(getUtil);
    },
})