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
        var nameRt= component.get('v.opty.RecordTypeDevName__c');

        var idAllRT= component.get('v.idAllRT');
        if(idAllRT != null && idAllRT != undefined && idAllRT != '' && nameRt != null && nameRt != undefined && nameRt != ''){
            if(nameRt.includes('Chius') || nameRt.includes('chius')){
                nameRt = nameRt.substr(0,nameRt.length-7);
            }
            console.log(' testiamo ' +nameRt);
            console.log(' testiamo ' +JSON.stringify(idAllRT));
            console.log(' testiamo ' +idAllRT[nameRt]);

            component.set('v.idRT',idAllRT[nameRt]);
        }
    }
})