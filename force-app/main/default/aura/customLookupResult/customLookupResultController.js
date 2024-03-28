({
	selectProduct : function(component, event, helper){  // evento onclick, la funzione scatta quando viene selezionato un record dalla lista
	//recupero il prodotto appena selezionato e lo aggiungo alla lista di quelli già selezionati
	var getSelectProduct = component.get("v.oProduct");
	var getSelectListProduct = component.get("v.oProductList");
	getSelectListProduct.push(getSelectProduct);
	component.set('v.disableScroll',false);
	// configuro gli attributi nell'evento + fire
	var compEvent = component.getEvent("oSelectedProductEvent");
	compEvent.setParams({"productByEvent" : getSelectProduct });
	compEvent.setParams({"listOfProductByEvent" : getSelectListProduct });
	compEvent.fire();
	},
})