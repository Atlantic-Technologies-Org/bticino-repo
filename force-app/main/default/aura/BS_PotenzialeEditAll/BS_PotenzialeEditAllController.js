({
	setup : function(component, event, helper) {
        console.log('setup start');
        helper.retrieveWritePermission(component);
        helper.retrieveColumnsName(component);
        helper.retrieveHelpText(component);
        helper.retrieveProgetto(component);
        helper.retrievePotenziali(component);
        helper.retrievePermissionField(component);
        helper.retrieveListVendor(component);
        helper.retrieveListCapitolato(component);
        helper.retrieveListConcorrenti(component);
        helper.retrieveListStato(component);
        //helper.retrieveListMercato(component);
        helper.retrieveListFamiglia(component);
        helper.retrieveInitialTotFTC(component);
        helper.retrieveInitialTotPrev(component);
        helper.retrieveInitialTotBase(component);
        helper.retrieveInitialTotVenduto(component);
        helper.retrieveInitialTotVendutoManuale(component);
        helper.retrieveInitialTotVendutoTotale(component);
        helper.retrieveInitialTotPres(component);
        console.log('setup end');
	},
    initialBack: function (component, event, helper) {
        var idValue = component.get("v.recordId");
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": idValue,
            "slideDevName": "related"
        });
        navEvt.fire();
    },
	nextButton: function (component, event, helper) {
        var currentWindow = component.get("v.currentWindow");
        currentWindow++;
        component.set("v.currentWindow", currentWindow);
        helper.buildProdTable(component, event);
    },
    prevButton: function (component, event, helper) {
        var currentWindow = component.get("v.currentWindow");
        currentWindow--;
        component.set("v.currentWindow", currentWindow);
        helper.buildProdTable(component, event);
    },
    saveLine: function (component, event, helper){
        helper.salva(component);
    },
    newLine: function (component, event, helper){
        helper.nuovo(component);
    },
    saveNewLine: function (component, event, helper){
        helper.salvaNuovoPotenziale(component);
    },
    reloadComp: function (component, event, helper){
        helper.reload(component);
    },
    changeNewLine: function (component, event, helper){
        var valore = component.find("famigliaId");
        if(valore == null || valore == 'undefined' || valore == ''){
            component.set("v.boolSalvaNuovo",true);
        }
        else{
            component.set("v.boolSalvaNuovo",false);
        }
    },
    cancelNewLine: function (component, event, helper){
    	helper.annullaNuovo(component);
	},
    goToRecord: function(component, event, helper){
        var navEvt = $A.get("e.force:navigateToSObject");
        navEvt.setParams({
            "recordId": component.get("v.prog.OwnerId")
        });
        navEvt.fire();
    },
    overRender : function(component,event,helper){
        helper.responsiveCSSBS(component, event, helper);
    },
    toggleMoreInfo: function(component, event, helper){
        var toggleSection = component.find("moreInfo");
        $A.util.toggleClass(toggleSection, "toggle");
        
        var toggleButtonDown = component.find("showMoreInfo");
        $A.util.toggleClass(toggleButtonDown, "toggle");
        
        var toggleButtonUp = component.find("hideMoreInfo");
        $A.util.toggleClass(toggleButtonUp, "inverseToggle");
    },
    toggleMoreInfo1: function(component, event, helper){
        var toggleSection = component.find("moreInfo1");
        $A.util.toggleClass(toggleSection, "toggle");
        
        var toggleButtonDown = component.find("showMoreInfo1");
        $A.util.toggleClass(toggleButtonDown, "toggle");
        
        var toggleButtonUp = component.find("hideMoreInfo1");
        $A.util.toggleClass(toggleButtonUp, "inverseToggle");
    },
    editEvent: function(component, event, helper){

        var listPotenziali = component.get("v.potenzialiList");
        var strList = JSON.stringify(listPotenziali);

		var totalePotenzialeFTC = 0;
        var totalePreventivato = 0;
        var totaleBase = 0;
        var totaleVenduto = 0;
        var totaleManuale = 0;
        var totaleVendutoTotale = 0;
        var totalePrescritto = 0;
        for (var i = 0; i < listPotenziali.length; i++) {
            var potFTC = listPotenziali[i].PotenzialeFTC__c;
            var prev = listPotenziali[i].PrescrittoRR__c;
            var base = listPotenziali[i].BaseNegoziata__c;
            var venduto = listPotenziali[i].Venduto__c;
            var vendutoMan = listPotenziali[i].Venduto_Manuale__c;
            var presc = 0;
            //var vendutoTot = listPotenziali[i].Totale_Venduto__c;

            var semaforo = listPotenziali[i].Semaforo__c;
            if(listPotenziali[i].PotenzialeFTC__c == null || listPotenziali[i].PotenzialeFTC__c == '' || listPotenziali[i].PotenzialeFTC__c == 'undefined'){
                potFTC = 0;
            }
            if(listPotenziali[i].PrescrittoRR__c == null || listPotenziali[i].PrescrittoRR__c == '' || listPotenziali[i].PrescrittoRR__c == 'undefined'){
                prev = 0;
            }
            if(listPotenziali[i].BaseNegoziata__c == null || listPotenziali[i].BaseNegoziata__c == '' || listPotenziali[i].BaseNegoziata__c == 'undefined'){
                base = 0;
            }
            if(listPotenziali[i].Venduto__c == null || listPotenziali[i].Venduto__c == '' || listPotenziali[i].Venduto__c == 'undefined'){
                venduto = 0;
            }
            if(listPotenziali[i].Venduto_Manuale__c == null || listPotenziali[i].Venduto_Manuale__c == '' || listPotenziali[i].Venduto_Manuale__c == 'undefined'){
                vendutoMan = 0;
            }
            /*if(listPotenziali[i].Totale_Venduto__c == null || listPotenziali[i].Totale_Venduto__c == '' || listPotenziali[i].Totale_Venduto__c == 'undefined'){
                vendutoTot = 0;
            }*/
            if(semaforo.includes('color_green') && listPotenziali[i].PrescrittoRR__c != null && listPotenziali[i].PrescrittoRR__c != '' && listPotenziali[i].PrescrittoRR__c != 'undefined'){
                presc = listPotenziali[i].PrescrittoRR__c;
            }
			totalePotenzialeFTC = totalePotenzialeFTC + potFTC;
            totalePreventivato = totalePreventivato + prev;
            totaleBase = totaleBase + base;
            totaleVenduto = totaleVenduto + venduto;
            totaleManuale = totaleManuale + vendutoMan;
            totalePrescritto = totalePrescritto + presc;
        }
        totaleVendutoTotale = totaleVendutoTotale + totaleManuale + totaleVenduto;// + + vendutoTot;
        component.set("v.totalPotenzialeFTC", totalePotenzialeFTC);
        component.set("v.totalPreventivato", totalePreventivato);
        component.set("v.totalBaseNegoziata", totaleBase);
        component.set("v.totalVenduto", totaleVenduto);
        component.set("v.totalVendutoManuale", totaleManuale);
        component.set("v.totalVendutoTotale", totaleVendutoTotale);
        component.set("v.totalPrescritto", totalePrescritto);
    },
    azzera: function(component,event,helper){
        console.log('###MIRKO:::azzera');
        var listPotenziali = component.get("v.potenzialiList");
        for (var i = 0; i < listPotenziali.length; i++) {
            listPotenziali[i].PotenzialeFTC__c = 0;
           
        }
        component.set("v.potenzialiList",listPotenziali);
        component.set("v.totalPotenzialeFTC", 0);

	}
})