({
	setup : function(component, event, helper) {
	},
    changeLine : function(component, event, helper) {
        var stato = component.find("statoId").get("v.value");
        var concorrenti = component.find("concorId").get("v.value");
        if((stato == '' || stato == null || stato == 'undefined') && concorrenti != '' && concorrenti != null && concorrenti != 'undefined'){
            component.set("v.concorrentiObblBool",false);
			component.find("concorId").set("v.value","");
        }
        else if(stato == 'KO' && (concorrenti == '' || concorrenti == null || concorrenti == 'undefined')){
            component.set("v.concorrentiObblBool",true);
        }
        else{
            component.set("v.concorrentiObblBool",false);          
        }
    },
    changeCurrencyValue : function(component, event, helper){
        console.log('###MIRKO::changeCurrencyValue');
        if(component.find("potFTC")!=null){
            console.log('###MIRKO::changeCurrencyValuePOT');
             var potFTC = component.find("potFTC").get("v.value");
             component.set("v.potenzialeItem.PotenzialeFTC__c",potFTC);
        }
        
        if(component.find("vendutoMan")!=null){
            console.log('###MIRKO::changeCurrencyValueVEND');
            var vendutoMan = component.find("vendutoMan").get("v.value");
             component.set("v.potenzialeItem.Venduto_Manuale__c",vendutoMan);
        }
        
        if(component.find("potFTC")!=null || component.find("vendutoMan")!=null){
         var rowModified = component.get("v.potenzialeItem");
                var editEvent = component.getEvent("editRowEvent");
                editEvent.setParams({"elementToEdit" : JSON.stringify(rowModified)});
                editEvent.fire();
        }
        
        //var presc = component.find("presc").get("v.value");
        //var base = component.find("base").get("v.value");
        //var venduto = component.find("venduto").get("v.value");
       
        
        //var vendutoTot = component.find("vendutoTot").get("v.value");
		
        //component.set("v.potenzialeItem.PrescrittoRR__c",presc);
        //component.set("v.potenzialeItem.BaseNegoziata__c",base);
        //component.set("v.potenzialeItem.Venduto__c",venduto);
        
        //component.set("v.potenzialeItem.Totale_Venduto__c",vendutoTot);



    },
    verificaDecimali: function(component, event, helper){
        var currentText = component.find("potFTC").get("v.value");
        if(currentText != null && currentText != undefined && currentText != ''){
            currentText = currentText.replace(/,/g, "");
        }
        //currentText = currentText.replace(/,/g, "");
        component.find("potFTC").set("v.value", currentText);
    }
})