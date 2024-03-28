({
	selectImg : function(component, event, helper) {
        console.log("[ProductImgController.js][selectImg] click");
		var product = component.get("v.product");
        console.log("[ProductImgController.js][selectImg] product: " + JSON.stringify(product));
        product.selected = !product.selected;
        console.log("[ProductImgController.js][selectImg] product: " + JSON.stringify(product));
        component.set("v.product",product);
        
        if(product.selected)
            helper.addProdottoAllestimento(component, product);
        else
            helper.removeProdottoAllestimento(component, product);
        
        console.log("[ProductImgController.js][selectImg] end");
	}
})