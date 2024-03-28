/**
 * Created by Mattia on 06/05/2021.
 */

({
	responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableClonaOpty"]');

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
	setRecordType:function(component, event) {
	    console.log('tst 1');
        var idAllRT= component.get('v.idAllRT');
        console.log('tst 2');
        if(idAllRT != null && idAllRT != undefined && idAllRT != '' ){
            console.log('tst 3');
                        console.log('tst 4 ' +JSON.stringify(component.get('v.record')));
            component.set('v.idRT',idAllRT['Lavoro']);
            console.log('tst 4 ' + idAllRT['Lavoro']);
            console.log('tst 4 ' +component.get('v.idRT'));
        }
    }
})