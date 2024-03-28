({
	addProdottoAllestimento : function(cmp, product) {
        var helper = this;
        var prodottiAllestimentoToDelete = cmp.get("v.prodottiAllestimentoToDelete");
		var prodottoAllestimento = helper.getProdottoAllestimentoFromDeleted(cmp, product.Id) || {
            "sobjectType" : "Z_ProdottoAllestimento__c",
            "Z_AllestimentoPuntoVendita__c" : null,
            "Z_ImmagineProdotto__c" : product.Id,
            "Z_ImmagineProdotto__r" : product
        };
        
        if(prodottoAllestimento.Id)
        	cmp.set("v.prodottiAllestimentoToDelete", helper.removeElementFromArray(prodottiAllestimentoToDelete, prodottoAllestimento));
        
        var prodottiAllestimento = cmp.get("v.prodottiAllestimento");
        prodottiAllestimento.push(prodottoAllestimento);
        cmp.set("v.prodottiAllestimento", prodottiAllestimento);
        console.log("[ProductImgHelper.js][addProdottoAllestimento] prodottiAllestimento: " + JSON.stringify(prodottiAllestimento));
	},
    removeProdottoAllestimento : function(cmp, product) {
        var helper = this;
        var prodottiAllestimento = cmp.get("v.prodottiAllestimento");
        var prodottiAllestimentoToDelete = cmp.get("v.prodottiAllestimentoToDelete");
        for(var i=0; i<prodottiAllestimento.length; i++){
            if(prodottiAllestimento[i].Z_ImmagineProdotto__c == product.Id){
                if(prodottiAllestimento[i].Id)
                    prodottiAllestimentoToDelete.push(prodottiAllestimento[i]);
                prodottiAllestimento = helper.removeElementFromArray(prodottiAllestimento, prodottiAllestimento[i])
                break;
            }
        }
        
        cmp.set("v.prodottiAllestimento", prodottiAllestimento);
        cmp.set("v.prodottiAllestimentoToDelete", prodottiAllestimentoToDelete);
	},
    getProdottoAllestimentoFromDeleted : function(cmp, productId){
        var prodottiAllestimentoToDelete = cmp.get("v.prodottiAllestimentoToDelete");
        for(var i=0; i<prodottiAllestimentoToDelete.length; i++)
            if(prodottiAllestimentoToDelete[i].Z_ImmagineProdotto__c == productId)
                return prodottiAllestimentoToDelete[i];
        return null;
    },
    removeElementFromArray : function(array, element){
        var index = array.indexOf(element);
        if (index > -1) {
          array.splice(index, 1);
        }
        return array;
    }
})