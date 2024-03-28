({
	doInit : function(component, event, helper) {
//		alert("component started");
        var trattativa = component.get('v.trattativa');
        console.log('xxx trattativa ' + JSON.stringify(trattativa));
        //SLantini::8/7/2021::BICSWT-1195 Non si riesce a creare l'opportunità dal tasto crea Promo nel cliente::Aggiunto per fisare la quantita a 1
        //component.set('v.quantitaKIT',trattativa.QuantitaKIT__c);
        component.set('v.quantitaKIT',1);
        if(trattativa.Famiglia_Articolo__c && trattativa.Famiglia_Articolo__c.toUpperCase()=='FAMIGLIA'){
		    component.set("v.isFamiglia",true);
        } else if(trattativa.Famiglia_Articolo__c && trattativa.Famiglia_Articolo__c.toUpperCase()=='ARTICOLO'){
            component.set("v.isArticolo",true);
        } else {
            component.set("v.errorMessage","Famiglia/articolo non presente su Trattativa");
        }

         //LATRAP BICSWT-478 modificato passaggio dati da Bt_ToVeloce a BT_Trattativa, non serve fare la query
        //helper.loadTrattativa(component);
        //helper.getLoadGG(component); //LATRAP  BICSWT-478 oggetto in disuso
        //helper.loadRigheMDN(component);
        component.set('v.isMobile',$A.get("$Browser.isPhone"));
	},

    doSave: function(component, event, helper) {
        helper.save(component,event, helper);
    },

    doDelete: function(component,event,helper){
        helper.deleteTrattativa(component);
    },
    doCancel:function(){
       $A.get("e.force:closeQuickAction").fire();
    },
    showSpinner:function(component){
        var spinner = component.find("spinner");
        $A.util.removeClass(spinner, "slds-hide");
    },
    hideSpinner:function(component){
        var spinner = component.find("spinner");
        $A.util.addClass(spinner, "slds-hide");
    },
    showLookup:function(component){
    	component.set("v.lookup",true);
        var container=component.find("container");
        $A.util.addClass(container,"slds-hide")
	},
    handleLookupSelect:function(component,event){
        var record = event.getParam("object");
        if(record){
            var trattativa=component.get("v.trattativa");
//	        alert("RECORD SELECTED "+record.Id);
    	    component.set("v.account",record);
            trattativa.GG_Punto_Vendita__c=record.Id;
            component.set("v.trattativa",trattativa);
        }
        component.set("v.lookup",false) ;
        var container=component.find("container");
        $A.util.removeClass(container,"slds-hide");
       // alert("setting lookup");

    }
})