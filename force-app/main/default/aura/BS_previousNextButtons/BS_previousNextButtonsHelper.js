({
	previousNextFunction: function (component, event, helper, stepAction) { //azioni sui pulsanti previous next per la paginazione dei risultati
		var sObjectList = component.get("v.productList");


		var end = component.get("v.endPage");
		var start = component.get("v.startPage");
		var pageSize = component.get("v.pageSize");
		var PagList = [];
		var counter = 0;
		console.log('sObjectList ' + JSON.stringify(sObjectList))
		if(stepAction=='next'){
			for(var i=end+1; i<end+pageSize+1; i++) {
				if(sObjectList.length>i) {
					PagList.push(sObjectList[i]);
				}
				counter++;
			}
			start = start+counter;
			end = end+counter;
		} else if(stepAction=='previous'){
			for(var i=start-pageSize; i<start; i++) {
				if(i>-1) {
					PagList.push(sObjectList[i]);
					counter++;
				} else {
					start++;
				}
			}
			start = start-counter;
			end = end-counter;
		}
		component.set("v.startPage", start);
		component.set("v.endPage", end);
		component.set('v.paginationList', PagList);
 	},
})