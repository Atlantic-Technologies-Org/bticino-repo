({
	showToastInfo: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Info",
            "type": "info",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    showToastSuccess: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success",
            "type": "success",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    showToastWarning: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Warning",
            "type": "warning",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    showToastError: function (component, message) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Error",
            "type": "error",
            "message": message,
            "duration": 10000
        });
        toastEvent.fire();
    },
    goToObject: function (component, id) {
        var objId = id;
        console.log("Object Id: " + objId);
        var context = component.get("v.UserContext");
        if (context != undefined) {
            if (context == 'Theme4t' || context == 'Theme4d') {
                console.log('VF in S1 or LEX');
                sforce.one.navigateToSObject(objId);
            } else {
                console.log('VF in Classic');
                window.location.assign('/' + objId);
            }
        } else {
            console.log('standalone Lightning Component');
            var event = $A.get("e.force:navigateToSObject");
            event.setParams({
                "recordId": objId
            });
            event.fire();
        }
    },
    setProducts: function (component) {
        console.log("[SelectProductsHelper.js][setProducts]");
        var helper = this;
        var getAllestimentoProducts = component.get("c.getAllestimentoProducts");
        getAllestimentoProducts.setParams({
            "tipologiaAllestimento" : component.get("v.tipologiaAllestimento"),
            "richiestaAllestimentoId" : component.get("v.richiestaId"),
            "allestimentoId" : component.get("v.allestimento").Id
        });
        getAllestimentoProducts.setCallback(component, function (a) {
            var state = a.getState();
            if (component.isValid() && state === "SUCCESS") {
                console.log('[SelectProductsHelper.js][setProducts] callback products: ' + JSON.stringify(a.getReturnValue()));
                var products = a.getReturnValue();
                var prodsAllMap =  component.get("v.prodottiAllestimentoMap");
                console.log('[SelectProductsHelper.js][setProducts] prodottiAllestimentoMap: ' + JSON.stringify(prodsAllMap));
                for(var i=0; i<products.length; i++){
                    if(prodsAllMap[products[i].Id])
                        products[i].selected = true;
                    else
                        products[i].selected = false;
                }
                console.log('[SelectProductsHelper.js][setProducts] selected products: ' + JSON.stringify(products));
                component.set("v.products", products);
                
            } else if (state === "ERROR") {
                var errors = a.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        helper.showToastError(component, errors[0].message);
                        console.log("Error during getAllestimentoProducts: " + errors[0].message);
                    }
                } else {
                    helper.showToastError(component, "An unknown error has occurred");
                    console.log("Unknown error");
                }
            } else {
                helper.showToastError(component, "The operation was not completed");
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(getAllestimentoProducts);
    },
    setSelectedImages : function(component){
        var products = component.get("v.products");
        var prodottiAllestimentoMap = component.get("v.prodottiAllestimentoMap");
        for(var i=0; i<products.length; i++){
            if(prodottiAllestimentoMap[products[i].Id])
                products[i].selected = true;
            else
                products[i].selected = false;
        }
        component.set("v.products", products);
    },
    setProdottiAllestimentoMap : function(component){
        console.log("[SelectProductsHelper.js][setProdottiAllestimentoMap]");
        var prodottiAllestimento = component.get("v.prodottiAllestimento");
        console.log("[SelectProductsHelper.js][setProdottiAllestimentoMap] prodottiAllestimento" + JSON.stringify(prodottiAllestimento));
        var prodottiAllestimentoMap = {};
        for(var i=0; i<prodottiAllestimento.length; i++){
            prodottiAllestimentoMap[prodottiAllestimento[i].Z_ImmagineProdotto__c] = prodottiAllestimento[i];
        }
        console.log("[SelectProductsHelper.js][setProdottiAllestimentoMap] prodottiAllestimentoMap" + JSON.stringify(prodottiAllestimentoMap));
        component.set("v.prodottiAllestimentoMap",prodottiAllestimentoMap);
    }
})