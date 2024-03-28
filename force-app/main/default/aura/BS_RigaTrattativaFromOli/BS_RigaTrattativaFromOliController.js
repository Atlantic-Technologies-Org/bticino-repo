({
	doInit : function(component, event, helper) {
		//console.log('this!');

		var rigaWrapper = component.get('v.rigaWrapper');
		var backFromFuture = component.get('v.backFromFuture');
		var selectedRigheList = component.get('v.selectedRigheList');
		//console.log('Righe selezionate ' +JSON.stringify(selectedRigheList));        

	//console.log('scatta');
		//console.log('rigaWrapper tipo ' + rigaWrapper.tipoTrattativa);
		//console.log('rigaWrapper doinit ' + JSON.stringify(rigaWrapper));

		var idProdotto4Method = rigaWrapper.prodottoId;
		// BICSWT-872 - prezzo netto tipi trattativa: recupera tutti 20/07/2020
        if(rigaWrapper.isNegArt || rigaWrapper.isPN){
            if(rigaWrapper.isNegArt){
                component.set('v.atLeast1NegArt',true);
            }

            idProdotto4Method = rigaWrapper.prodottoSottoGruppoId; 
        }

		var action = component.get('c.retrieveTrattativaFromProduct');
		action.setParams({
			'productId' : idProdotto4Method
		});

		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var trattativeAmmesse = response.getReturnValue();
                //console.log('calcola ' + trattativeAmmesse + ' ' + rigaWrapper.prodottoName);

                // BICSWT-872 - prezzo netto tipi trattativa: recupera tutti 20/07/2020
                // commentato, recupero i tipi trattative allo stesso modo anche per le PN
                console.log('this');
                //helper.setTipoTrattativaFromProduct(component, event, helper, rigaWrapper, trattativeAmmesse);

                if(rigaWrapper.isPN){
                    console.log('WhereIsTrap prezzo netto');
                    helper.setTipoTrattativa4PN(component, event, helper, rigaWrapper, trattativeAmmesse);

                 } else {
                     console.log('WhereIsTrap no prezzo netto');
                    helper.setTipoTrattativaFromProduct(component, event, helper, rigaWrapper, trattativeAmmesse);
                }
            } else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				//$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);

		var selectedRigheList = component.get('v.selectedRigheList');
		for(var ind in selectedRigheList ){
			if(selectedRigheList[ind].idWr == rigaWrapper.idWr){
				component.find("checkbox").set("v.value", true)
			}
		}

        //BICSWITCHON 16/07/2020
		var listRecuperi = component.get("v.recuperoList");
		var recupero = listRecuperi[component.get('v.infoIndex')];
       // var recupero = rigaWrapper.tipoTrattativa == '01'? rigaWrapper.recuperoEditable : listRecuperi[component.get('v.infoIndex')];
        console.log('rigaWrapper ' + JSON.stringify(rigaWrapper));

        component.set("v.saveRecupero",recupero);
        var listNettoIQ = component.get("v.nettoIQList");
        var nettoIQ = listNettoIQ[component.get('v.infoIndex')];
        component.set("v.saveNettoIQ",nettoIQ);
        var listScontoBase = component.get("v.scontoBaseList");

        var scontoBase = listScontoBase[component.get('v.infoIndex')];
        component.set("v.saveScontoBase",scontoBase);
        helper.setInfo(component, event, helper);
        helper.setScontoBase(component, event, helper);

        //component.set('v.saveScontoFinale',rigaWrapper.scontoFinaleOriginal);
        //component.set('v.saveScontoExtra',rigaWrapper.scontoExtraOriginal);

		//console.log('netto iq ' + rigaWrapper.nettoIQ);
	},

	ricalcolaNettoIQ: function(component, event, helper){
	    var qtaOli = component.find('qtaOli').get('v.value');
	    var riga = component.get('v.rigaWrapper');
	    var realUnitPrice = riga.realUnitPrice;
	    //console.log('qta ' + qtaOli + ' realUnitPrice ' + realUnitPrice);

	    //riga.qta = qtaOli*realUnitPrice;
	    component.set('v.rigaWrapper.nettoIQ', qtaOli*realUnitPrice);

    },



	setGG: function(component, event, helper) {
        var isMassive = component.get('v.isMassive');

        if(!isMassive){
            var backFromFuture = component.get('v.backFromFuture');
            var rigaWrapper = component.get('v.rigaWrapper');

            var gg = component.get('v.selectedRecord');
            console.log('selectedRecord '+component.get('v.selectedRecord'));



            var ggId = null;
            if(gg!=null){
                ggId = gg.Id;
            }else{
                component.set('v.rigaWrapper.promozioneId',null);//BICSWITCHON POC 4 rimozione promozione
                component.set('v.selectedCampaign',null);//BICSWITCHON POC 4 rimozione promozione
                component.set('v.selectedRecordCamp',null);//BICSWITCHON POC 4 rimozione promozione
            }


            //console.log('backFromFuture ' + backFromFuture + ' rigaWrapper ' + rigaWrapper.ggId + ' gg ' + JSON.stringify(gg));
            if(!backFromFuture || (ggId==null && rigaWrapper.ggId!=null) || (ggId!=null && ggId != rigaWrapper.ggId)){

                console.log('set here 1');
                component.set('v.rigaWrapper.ggId',ggId);
                console.log('rigaWrapper ' + JSON.stringify(rigaWrapper));
                if(gg!=null){


                    var prodottoCodice4Method = rigaWrapper.prodottoCodice;
                    if(rigaWrapper.isNegArt || rigaWrapper.isPN){
                        prodottoCodice4Method = rigaWrapper.prodottoCodiceSottoGruppo;
                    }

                    var sourceElement = rigaWrapper.optyName + ' / ' + rigaWrapper.prodottoCodice +' (GG: '+rigaWrapper.ggId+')';
                    component.set('v.loaded',false);
                    var action = component.get('c.calcolaScontoGG');
                    action.setParams({
                        'ggIdCliente' : gg.Z_IDCliente__c,
                        'productCode' : prodottoCodice4Method,
                        'sourceElement' : sourceElement
                    });

                    action.setCallback(this, function(response) {
                        var state = response.getState();
                        if (state === "SUCCESS") {
                            var storeResponse = response.getReturnValue();

                            //console.log('calcola ' + JSON.stringify(storeResponse));
                            component.set('v.rigaWrapper.scontoGG',storeResponse[0]);
                            component.set('v.rigaWrapper.sconto1',storeResponse[1]);
                            component.set('v.rigaWrapper.sconto2',storeResponse[2]);
                            component.set('v.rigaWrapper.sconto3',storeResponse[3]);
                            component.set('v.loaded',true);

                             helper.calcolaRecuperoFidelizzazione(component, event, helper); /*BICSWITCHON POC3 fidelizzazione*/

                        } else if (state === "INCOMPLETE") {
                            // do something
                             component.set('v.loaded',true);
                        } else if (state === "ERROR") {
                            let errors = response.getError();
                            let message = 'Unknown error'; // Default error message
                            // Retrieve the error message sent by the server
                            if(errors && Array.isArray(errors) && errors.length > 0)
                                message = errors[0].message;

                             component.set('v.loaded',true);
                            //$A.get("e.force:closeQuickAction").fire();
                            // 'error', 'warning', 'success', or 'info'.
                            //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
                            console.error(message);
                        }
                    });
                    $A.enqueueAction(action);

                } else {
                    component.set('v.rigaWrapper.scontoGG',0.00);
                    component.set('v.rigaWrapper.sconto1',0.00);
                    component.set('v.rigaWrapper.sconto2',0.00);
                    component.set('v.rigaWrapper.sconto3',0.00);
                }
            }
        }
	},
	verifyRowErrors: function(component, event, helper) {

		var rowTr = component.find('rowTr');
		$A.util.removeClass(rowTr, 'errorStyle');
		var selectedRighe = component.get('v.selectedRigheList');
		var rigaWrapper = component.get('v.rigaWrapper');

		for(var ind in selectedRighe){
			if(selectedRighe[ind].idWr==rigaWrapper.idWr){
				if(selectedRighe[ind].hasError){
					$A.util.addClass(rowTr, 'errorStyle');

				}
			}
		}


		//console.log('sel row ' + JSON.stringify(component.get('v.selectedRigheList')));
	},

	setGGfromConf: function(component, event, helper) {
		//console.log('riga edited');
		var backFromFuture = component.get('v.backFromFuture');
		//if(!backFromFuture){
			var rigaWrapper = component.get('v.rigaWrapper');
			var selectedRigheList = component.get('v.selectedRigheList');
			var selectedAccountFromConf = component.get('v.selectedAccountFromConf');
			var selectedCampaignFromConf = component.get('v.selectedCampaignFromConf');
			//console.log('selectedAccountFromConf ' + JSON.stringify(selectedAccountFromConf));
			//console.log('rigaWrapper ' + rigaWrapper.ggId);

            component.set('v.isMassive',true);
			for(var ind in selectedRigheList ){
				if(selectedRigheList[ind].idWr == rigaWrapper.idWr){
				    var ischanged= false;
                    if(selectedAccountFromConf!=null && rigaWrapper.ggId==selectedAccountFromConf.Id){
                        console.log('cambiato');
					//if((selectedAccountFromConf!=null && rigaWrapper.ggId==selectedAccountFromConf.Id) || (selectedAccountFromConf!=null && rigaWrapper.ggId==null)){
					    if(selectedAccountFromConf!=component.get('v.selectedAccount')){
                            ischanged = true;
                        }
						component.set('v.selectedAccount',selectedAccountFromConf);

						component.set('v.selectedRecord',selectedAccountFromConf);
                        if(ischanged){
                            helper.setGG(component, event, helper,rigaWrapper, selectedAccountFromConf);
                        }

					}


					//BICSWITCHON POC4 Promozione 
					if(selectedCampaignFromConf!=null && rigaWrapper.promozioneId==selectedCampaignFromConf.Id){
                        component.set('v.selectedCampaign',selectedCampaignFromConf);
                        component.set('v.selectedRecordCamp',selectedCampaignFromConf);
                    }


				}
			}

			component.set('v.isMassive',false);

			//helper.setGG(component, event, helper);


		//}
	},

	checkBoxEvent: function(component, event, helper) {
		var righeList = component.get('v.righeList');
		var selectedRigheList = component.get('v.selectedRigheList');
		var selectedRows = [], checkboxes = component.find("checkbox");

        if(!checkboxes) {   // Find returns zero values when there's no items
            checkboxes = [];
        } else if(!checkboxes.length) { // Find returns a normal object with one item
            checkboxes = [checkboxes];
        }
		checkboxes
        .filter(checkbox => checkbox.get("v.value"))    // Get only checked boxes
        .forEach(checkbox => selectedRows.push(checkbox.get("v.name")));   // And get the labels
        //component.set("v.selectedCities", selected);    // Set to display
        //console.log('mychecks  ' + JSON.stringify(checkboxes[0].get("v.value")) + ' ' + JSON.stringify(checkboxes[0].get("v.name")));


		if(checkboxes[0].get("v.value")){
			selectedRigheList.push(checkboxes[0].get("v.name"));
		} else {
			selectedRigheList.splice(selectedRigheList.indexOf(checkboxes[0].get("v.name")),1);
		}

		//console.log('selezionatee ' +JSON.stringify(selectedRigheList));
		component.set('v.selectedRigheList',selectedRigheList);

	},
	changeCheckAll: function(component, event, helper) {
         var checkCmp = component.find("checkbox");
         var checkAllPN = component.get('v.checkAllPN');
		 var checkAllNPN = component.get('v.checkAllNPN');

		 if(component.get('v.isPN')){
			  checkCmp.set("v.value",checkAllPN);
		 } else {
			 checkCmp.set("v.value",checkAllNPN);
		 }
	 }, 

	 changePicklistValues: function(component, event, helper) {
		//console.log('cambiato');
		var backFromFuture = component.get('v.backFromFuture');
		//if(!backFromFuture){
			 helper.selectTipoTT(component, event, helper);
			 helper.verificaTT(component, event, helper);
			 helper.ricaricaModalitaRecupero(component, event, helper);
			 helper.calcolaRecuperoFidelizzazione(component, event, helper); /*BICSWITCHON POC3 fidelizzazione*/
		// }
 	},
	ricaricaModalitaRecupero: function(component, event, helper) {
		//console.log('cambiato');
		helper.verificaTT(component, event, helper);
		helper.ricaricaModalitaRecupero(component, event, helper);
		var recalculateRecupero = component.getEvent("recalculateRecupero");//Segnalazine 159B MRicotta
        recalculateRecupero.setParams({"changeTipoTrattativa" : true});//Segnalazine 159B MRicotta
        recalculateRecupero.fire();//Segnalazine 159B MRicotta
		helper.calcolaRecuperoFidelizzazione(component, event, helper); /*BICSWITCHON POC3 fidelizzazione*/


   },

    //BICSWITCHON POC4
    setPromozione : function(component, event, helper) {
        var promozione = component.get('v.selectedCampaign');
        console.log('selectedCampaign '+JSON.stringify(component.get('v.selectedCampaign')));

        var promozioneId = null;
        if(promozione!=null){
            promozioneId = promozione.Id;
            component.set('v.rigaWrapper.promozioneId',promozioneId);
        }

    },


})