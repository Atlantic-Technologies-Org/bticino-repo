({
    sortData: function (component, fieldName, sortDirection) {
        var data = component.get("v.ListEsicSearch");
        var reverse = sortDirection !== 'asc';
        //sorts the rows based on the column header that's clicked
        data.sort(this.sortBy(fieldName, reverse))
        component.set("v.ListEsicSearch", data);
    },
    sortBy: function (field, reverse, primer) {
        var key = primer ?
            function(x) {return primer(x[field])} :
            function(x) {return x[field]};
        //checks if the two rows should switch places
        reverse = !reverse ? 1 : -1;
        return function (a, b) {
            return a = key(a), b = key(b), reverse * ((a > b) - (b > a));
        }
    },

    helperSort: function (component, fieldName, sortDirection ) {
       console.log("Dentro Helper Sort --> updateColumnSorting");
       var helper = this;

       // assign the latest attribute with the sorted column fieldName and sorted direction
       component.set("v.sortedBy", fieldName);
       component.set("v.sortedDirection", sortDirection);
       helper.sortData(component, fieldName, sortDirection);
    },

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

showToast : function(component, event, helper, errmsg ) {
  
		var toastEvent = $A.get("e.force:showToast");
		toastEvent.setParams({
			"title": "Attenzione!",
			"message": errmsg,
			"type" : "error"
		});
		toastEvent.fire();
  }
})