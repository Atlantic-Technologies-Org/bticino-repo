({
	doInit : function(component, event, helper) {

		var listProduct = component.get('v.oProductList');
		var listProductToSet = [];
		if(component.get('v.from1to2')){
			if(listProduct.length>0){
				for (var i = 0; i < listProduct.length; i++) {
					var productToset = listProduct[i];
					productToset.qtaToSet = productToset.Z_Quantit_confezione__c;
					//component.set(listProduct[x].qtaToSet,listProduct[x].Z_Quantit_confezione__c);
					listProductToSet.push(productToset);
				}
			}
		}
		console.log(JSON.stringify(listProductToSet));
		component.set('v.oProductList',listProductToSet);
		console.log('listProduct ' + JSON.stringify(listProduct));
		console.log('from1to2 ' + component.get('v.from1to2'));
        //06/07/2021::GNapoli::BICSWT-1188 - Inserire il limite a 6 cifre per il campo quantità nella pagina di negoziaizone
        helper.getUtilityCS(component, event, helper);
        //
	},

	overRender : function(component,event,helper){
    	helper.responsiveCSSBS(component, event, helper);
    },


	goToDisponibilitaMagazzino : function(component, event, helper) {
		console.log('prod ' + JSON.stringify(component.get('v.oProductList')));
		helper.callDisponibilitaMagazzinoWS(component, event, helper);

	},
})