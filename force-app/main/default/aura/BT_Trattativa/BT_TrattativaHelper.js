({
/*
    getFamiglia:function(component,trattativa){
//        console.log("getFamiglia "+JSON.stringify(trattativa));
        var action=component.get('c.getConstant');
        action.setCallback(this,function(response){
            var state=response.getState();
            if(component.isValid() && state === "SUCCESS") {
                var famiglia=response.getReturnValue().famiglia.toUpperCase();
                var articolo=response.getReturnValue().articolo.toUpperCase();
//                alert("famiglia: "+famiglia+" articolo: "+articolo+" record: "+trattativa.Z_Famiglia_Articolo__c.toUpperCase());
                if(!trattativa){component.set("v.errorMessage","trattativa non trovata");return;}
                if(trattativa.Famiglia_Articolo__c && trattativa.Famiglia_Articolo__c.toUpperCase()==famiglia)  component.set("v.isFamiglia",true);
				else if(trattativa.Famiglia_Articolo__c && trattativa.Famiglia_Articolo__c.toUpperCase()==articolo) component.set("v.isArticolo",true);
                else component.set("v.errorMessage","famiglia/articolo non presente su trattativa");
            }
            else if(state=="ERROR"){
                var errors=response.getError();
                this.errorHandler(component,errors);
            }
            else{
                 component.set("v.errorMessage","Unknown error "+state);
            }


        });
        $A.enqueueAction(action);
    },


    //LATRAP BICSWT-478 modificato passaggio dati da Bt_ToVeloce a BT_Trattativa, non serve fare la query
    //LATRAP BICSWT-478 eliminato oggetto ggtrattativa, oggetto in disuso
    getLoadGG:function(component){
        var action=component.get('c.getloadGG');
        action.setParams({"trattativaId": component.get("v.recordId")});
        action.setCallback(this,function(response){
//			alert("REPSONSE "+response.getReturnValue());
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
//                component.set("v.ggList", response.getReturnValue());
//                console.log("OUTPUT "+JSON.stringify(response.getReturnValue()));
			    var opts=response.getReturnValue();
//                alert(opts.length);
				component.set("v.hasGrossista",(opts.length>0)); //has grossista
//                console.log("controller hasGrossista: "+component.get("v.hasGrossista"));
//                if(opts.length==0) return;
                //drawGGPV(opts);
                var cmp2 = component.find('GGPV'); //aura:id
                if(!cmp2) return;
//                console.log("cmp2 "+cmp2);
       			cmp2.set('v.body', []); // clear all options
        		var body = cmp2.get('v.body');
                var defaultValue = 'Seleziona Valore';

       		 opts.forEach(function (opt) {
//                 console.log("Creo component "+JSON.stringify(opt));
            	$A.createComponent(
                	'aura:html',
	                {
    	                tag: 'option',
        	            HTMLAttributes: {
            	            value: opt.id,
                        	text: opt.name
                    	}
                    },
                    function (newOption) {
//                        console.log("putting option "+JSON.stringify(newOption));
                        //Add options to the body
                        if (component.isValid()) {
                            body.push(newOption);
                            cmp2.set('v.body', body);
                        }
                    }); //createcomponent
             }); //foreach
               cmp2.set('v.value', defaultValue);
            }
            else if (state === "ERROR") {
                var errors = response.getError();
               this.errorHandler(component,errors);
            }
            else {
                console.log('Problem getting loadGG, response state: ' + state);
               component.set("v.errorMessage","Unknown error State "+state);
            }
        });
        $A.enqueueAction(action);
    },


	loadRigheMDN : function(component) {
		var action=component.get('c.loadRigheMDN');
        action.setParams({"trattativaId": component.get("v.recordId")});


        action.setCallback(this,function(response){
//			alert("REPSONSE "+response.getReturnValue());
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
                var righeMDN=response.getReturnValue();
                component.set("v.RigheMDN", righeMDN);
//                  component.set("v.RigheMDN", JSON.parse(response.getReturnValue()));
//                console.log("OUTPUT "+JSON.stringify(response.getReturnValue()));
//                console.log("OUTPUT "+JSON.stringify(response.getReturnValue()));
//                console.log("OUTPUT righe"+JSON.stringify(righeMDN));
            }
            else if (state === "ERROR") {
                var errors = response.getError();
				this.errorHandler(component,errors);

            }
            else{
	//                alert("Unknown status");
					component.set("v.errorMessage","Unknown status"+state);
			 }
        });
        $A.enqueueAction(action);
	},

    loadTrattativa:function(component){
          var action=component.get('c.loadTrattativa');
        action.setParams({"idTrattativa": component.get("v.recordId")});
        action.setCallback(this,function(response){
//			alert("REPSONSE "+response.getReturnValue());
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
                var trattativa=response.getReturnValue();
                component.set("v.trattativa",trattativa);
//                console.log("---TRATTATIVA "+JSON.stringify(trattativa));
                this.getFamiglia(component,trattativa);
            } else if (state === "ERROR") {
                var errors = response.getError();
                this.errorHandler(component,errors);
            } else {
                //alert("Unknown status");
                component.set("v.errorMessage","Unknown status "+state);
            }
        });
            $A.enqueueAction(action);
    },*/
    save:function(component,event,helper){

        component.set("v.errorMessage","");

        /**********NOTE IS NOT REQUIRED *********
        //check required field
        var note=component.get("v.trattativa.Z_Note_Promo__c");
        var noteCmp=component.find("notePromo");
        //controllo note
        if(!note){
//            alert("inserire il campo note");
            noteCmp.set("v.errors",[{message:"valorizzare il campo Note Promo"}]);
            return;
        }
        else{
            //clear error
            noteCmp.set("v.errors",null);
        }
*************************/
        var quantitaKIT=component.get("v.quantitaKIT");
        var righeMDN=component.get("v.RigheMDN");
        var memberId=component.get("v.memberId");
        var listaGG=component.find('GGPV');
        var idCampaign = component.get('v.idCampaign');
        var idContatto = component.get('v.idContatto');
        var idAccount = component.get('v.idAccount');

        var listaGGValue,validity;
        if(listaGG){
            listaGGValue=listaGG.get("v.value");
        	validity=listaGG.get("v.validity");
        }
        //controllo lookup

        //LATRAP BICSWT-478 oggetto in disuso, eliminata logica su hasgrossista
        //if(!component.get("v.hasGrossista") ){
        var accountNameCmp=component.find("accountName");
        if(!component.get("v.account.Name")){
//            alert("selezionare il riferimento GG");

            accountNameCmp.set("v.errors",[{message:"selezionare il riferimento GG"}]);
            return;
        } else {
             accountNameCmp.set("v.errors",null);
        }//
//        console.log('lista GG '+listaGGValue);
//        console.log('lista GG VAlidity '+JSON.stringify(validity));
       // alert("save pressed "+listaGGValue);
       var qta=false;
       console.log('PromozioneKIT__c ' + component.get("v.trattativa.PromozioneKIT__c"));
       console.log('isFamiglia ' + component.get("v.isFamiglia"));
       console.log('isArticolo ' + component.get("v.isArticolo"));
       console.log('PromozioneKIT__c ' + component.get("v.trattativa.PromozioneKIT__c"));

		if(component.get("v.trattativa.PromozioneKIT__c")  ){
            var ZKITCmpArray=component.find("ZKIT");
            if(ZKITCmpArray!=null){
                
                 if(!ZKITCmpArray.length){
                    const ZKITCmpArrayFind = component.find("ZKIT");
                    ZKITCmpArray = [];
                    ZKITCmpArray.push(ZKITCmpArrayFind);
                }
               
                
                
                ZKITCmpArray.forEach(function(element,k){
    //                 console.log("element "+k+" ZKITCmp "+element);
                   // element.set("v.messageWhenValueMissing","Immettere un valore");
                   var val=element.get("v.validity");
                    if(!val && !element.get("v.value")){
                        qta=true;
                        component.set("v.errorMessage","Immettere un valore "+righeMDN[k].Z_Prodotto__r.Name);
                    }
                    else if(val && (val.valueMissing || val.rangeUnderflow || val.stepMismatch )){
    //                    console.log("validity not success");
                        qta=true;
                    }

                });
            } else {
                component.set("v.errorMessage","Nessuna riga presente");
                qta=true;
            }



           /*****
            if(!quantitaKIT){
//            alert("valorizzare quantità KIT");
            console.log("valorizzo attributo");
//                ZKITCmp.set("v.messageWhenValueMissing","Immettere un valore");
              ZKITCmp.set("v.value",100);
            	return;
            }
            else ZKITCmp.set("v.messageWhenValueMissing",null);
            ********/
        }
        else if(component.get("v.isFamiglia")){
           //cerco per famiglia
           var famigliaCmpArray=component.find("famiglia");
           if(famigliaCmpArray!=null){
               
               if(!famigliaCmpArray.length){
                    const famigliaCmpArrayFind = component.find("famiglia");
                    famigliaCmpArray = [];
                    famigliaCmpArray.push(famigliaCmpArrayFind);
                }
               
               
               famigliaCmpArray.forEach(function(element,k){
    //               console.log("foreach...famigliaCmpArray");
    				var val=element.get("v.validity");
                    if(!val && !element.get("v.value")){
                        qta=true;
                        component.set("v.errorMessage","Immettere un valore "+righeMDN[k].Z_Prodotto__r.Name);
                    }
                    else if(val && (val.valueMissing || val.rangeUnderflow || val.stepMismatch )){
    //                    console.log("validity not success");
                        qta=true;
                    }
                });
            }else {
                component.set("v.errorMessage","Nessuna riga presente");
                qta=true;
            }
        }else if(component.get("v.isArticolo")){
            
            var articoloCmpArray=component.find("articolo");
            
          	if(articoloCmpArray!=null){
                
                if(!articoloCmpArray.length){
                    const articoloCmpArrayFind = component.find("articolo");
                    articoloCmpArray = [];
                    articoloCmpArray.push(articoloCmpArrayFind);
                }
                 
                
                articoloCmpArray.forEach(function(element){
    //				 console.log("foreach...articoloCmpArray");
                    var val=element.get("v.validity");
                    if(!val && !element.get("v.value")){
                        qta=true;
                        component.set("v.errorMessage","Immettere un valore "+righeMDN[k].Z_Prodotto__r.Name);
                    }
                    else if(val && (val.valueMissing || val.rangeUnderflow || val.stepMismatch )){
    //                    console.log("validity not success");
                        qta=true;
                    }
                });
            } else {
                component.set("v.errorMessage","Nessuna riga presente");
                qta=true;
            }

        }
    	console.log("result error"+qta);
        if(qta) return;

        this.showSpinner(component);


        var action=component.get('c.save');
        var trattativa=component.get("v.trattativa")
        //delete trattativa.Z_GGRiferimento__r;
        //console.log("GG_Punto_Vendita__c "+trattativa.GG_Punto_Vendita__c);
        //console.log("RIGHE_MDN "+righeMDN[0].Z_GG_Rif__c);
        action.setParams({"trattativa": trattativa,
                          "righeMDN":righeMDN,
                          "rispostaListaGG":listaGGValue,
                          "quantitaKIT":quantitaKIT,
                          "idCampaign":idCampaign,
                          "idContatto":idContatto,
                          "idAccount":idAccount
                         });

        action.setCallback(this,function(response){
			//alert("REPSONSE DONE");
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
             //   alert("save returned");
                var messaggio=response.getReturnValue();
                //alert("update messaggio "+messaggio);
//                console.log("messaggio "+JSON.stringify(messaggio));
                this.hideSpinner(component);
                if(messaggio && messaggio.error ) {

                    component.set("v.errorMessage",messaggio.error);
                }else{
                    if(messaggio && messaggio.optyId ) {
                        this.showToastLink(component, event, helper,messaggio.optyId);

                        var urlEvent = $A.get("e.force:navigateToURL");
                            urlEvent.setParams({
                              "url": "/"+messaggio.optyId
                            });
                            urlEvent.fire();
                    } else {
                        this.showToast();
                    }

                    $A.get("e.force:closeQuickAction").fire();
                }
            }
			else if (state === "ERROR") {
			    this.hideSpinner(component);
                var errors = response.getError();
                console.log("ERRROR "+JSON.stringify(errors));
                this.errorHandler(component,errors);
            }
             else {
                 this.hideSpinner(component);
                 //alert("Unknown status");
                  console.log("Unknown status "+state);
                 component.set("v.errorMessage","Unknown status "+state);
             }
        });
        $A.enqueueAction(action);

    },
    showToastLink: function(component, event, helper, optyId) {
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            title: "Opportunità creata correttamente!",
            type: "success",
            message: "Opportunità creata correttamente!"
            /*messageTemplate: "{0}",
            messageTemplateData: [{
                label:"Clicca per visualizzare",
                url: "/"+optyId
            }]*/
        });
        toastEvent.fire();
    },


    showToast : function(message) {
        if(!message) message="Opportunità creata correttamente";
        var toastEvent = $A.get("e.force:showToast");
        toastEvent.setParams({
            "title": "Success!",
            "type": "success",
            "message": message
        });
        toastEvent.fire();
	},
	deleteTrattativa: function(component){
	     $A.get("e.force:closeQuickAction").fire();
    },

	/*//LATRAP BICSWT-478: non serve più la delete, la trattativa viene creata alla fine
    deleteTrattativa : function(component){
       var action=component.get('c.deleteTrattativa');
       var trattativa=component.get("v.trattativa")
        action.setParams( {trattativa:trattativa})
        action.setCallback(this,function(response){
//            alert("REPSONSE DONE DELETED");
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
                var messaggio=response.getReturnValue();
//                alert("update messaggio "+messaggio);
                this.showToast("record deleted");
                $A.get("e.force:closeQuickAction").fire();
            }
            else if (state === "ERROR") {
                var errors = response.getError();
                this.errorHandler(component,errors);

				var toastEvent = $A.get("e.force:showToast");
               toastEvent.setParams({
                    "title": "ERROR!",
                    "message": "deleting record, cancella la trattativa appena creata",
                   "key":"utility:error",
                   "duration":10000,
                   "type":"error",
                   "mode":"sticky"
                });
		        toastEvent.fire();

                //this.showToast("record has not deleted, cacnella la trattativa manualmente");
                $A.get("e.force:closeQuickAction").fire();
            }
            else {
//                    alert("Unknown status");
               component.set("v.errorMessage","Unknown status "+state);

				var toastEvent = $A.get("e.force:showToast");
               toastEvent.setParams({
                    "title": "ERROR!",
                    "message": "deleting record, cancella la trattativa appena creata",
                   "key":"utility:error",
                   "duration":"10000",
                   "type":"error",
                   "mode":"sticky"
                });
		        toastEvent.fire();

                $A.get("e.force:closeQuickAction").fire();
            }
        });
        $A.enqueueAction(action);
    },*/
    
    errorHandler:function(component,errors){
        if(errors){
            if(errors[0] && errors[0].message)// To show other type of exceptions
                component.set("v.errorMessage", errors[0].message);
            if(errors[0] && errors[0].pageErrors) // To show DML exceptions
                component.set("v.errorMessage", errors[0].pageErrors[0].message);
        }
        else
            component.set("v.errorMessage","Unknown error");
    },
     showSpinner:function(component){
        var spinner = component.find("spinner");
        $A.util.removeClass(spinner, "slds-hide");
    },
    hideSpinner:function(component){
        var spinner = component.find("spinner");
        $A.util.addClass(spinner, "slds-hide");
    },
})