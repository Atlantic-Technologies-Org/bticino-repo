({
	doInit : function(component, event, helper) {
		var mapLookupFilters = {'Z_Stato_Fatt__c':false,'Z_Stato_Cliente__c':'Attivo','Z_MacroCat__c':'GG'};
		component.set('v.mapSedeInvioFilters',mapLookupFilters);

        console.log(JSON.stringify(component.get('v.trattativa')));




	},

	handleComponentEvent: function(component, event, helper){

		var selectedAccountGetFromEvent = event.getParam("accountByEvent");
		var typeOfObject = event.getParam("typeOfObject");
		var accountMacrocatFilters = event.getParam("accountMacrocatFilters");
		if(accountMacrocatFilters=='RIV'){
			if(selectedAccountGetFromEvent!=null){
				component.set('v.trattativa.Rivendita__c',selectedAccountGetFromEvent.Id);
			} else {
				component.set('v.trattativa.Rivendita__c',null);
			}

		}
		console.log('evento ' + typeOfObject + ' ' + accountMacrocatFilters + ' ' + JSON.stringify(selectedAccountGetFromEvent));
	},

	toggleMoreInfo: function(component, event, helper){
        var toggleSection = component.find("moreInfo");
        $A.util.toggleClass(toggleSection, "toggle");

        var toggleButtonDown = component.find("showMoreInfo");
        $A.util.toggleClass(toggleButtonDown, "toggle");

        var toggleButtonUp = component.find("hideMoreInfo");
        $A.util.toggleClass(toggleButtonUp, "inverseToggle");
    },

	setRivenditore: function(component, event, helper){
		var selRiv = component.get('v.selectedRiv');
		var trattativa = component.get('v.trattativa');
		console.log('trattativa ' +JSON.stringify(trattativa));
		if(trattativa!=null){
			if(selRiv!=null){
				component.set('v.trattativa.Rivendita__c', selRiv.Id);
			} else {
				component.set('v.trattativa.Rivendita__c', '');
			}
		}
		//alert(JSON.stringify(selRec));
	},
	setSedeInvio: function(component, event, helper){
		var selRec = component.get('v.selectedRecord');
		var trattativa = component.get('v.trattativa');
		console.log('trattativa ' +JSON.stringify(trattativa));
		if(trattativa!=null){
			if(selRec!=null){
				component.set('v.trattativa.Sede_Invio_MO_NC__c', selRec.Id);
			} else {
				component.set('v.trattativa.Sede_Invio_MO_NC__c', '');
			}

			//BICSWITCHON
			/*component.set('v.trattativa.Sconto_Merce__c', false); BICSWITCHON POC2*/

		}

        //BICSWITCHON
        helper.goToDisable(component, event, helper);

		//alert(JSON.stringify(selRec));
	},
	setProdottiName: function(component, event, helper) {
		helper.calculateName(component, event, helper);
		var prodottoNameMap = component.get('v.prodottoNameMap');
		var trattativaAndRigheList = component.get('v.trattativaAndRigheList');
		console.log('mappa ' + JSON.stringify(prodottoNameMap));
		var trattativaAndRigheList = component.get('v.trattativaAndRigheList');
		var trattativa =  component.get('v.trattativa');
		var opty =  component.get('v.opty');
		var prodottiNameList = [];
		console.log('trattativa ' + JSON.stringify(trattativa));

		/*if(trattativa.Modalita_Recupero__c!='MR01' || trattativa.Tipo_Trattativa__c=='08'){
			component.set('v.scontoDisabled',true);
			component.set('v.trattativa.Sconto_Merce__c',false);
		} BICSWITCHON POC2*/
		for(var ind in trattativaAndRigheList.righe){

			console.log('righe ' +JSON.stringify(trattativaAndRigheList.righe));
			if(trattativaAndRigheList.righe[ind].idTrattativaFake==trattativa.fakeId){
				var prodottoKey = trattativaAndRigheList.righe[ind].Z_Prodotto__c;
				prodottiNameList.push(prodottoNameMap[prodottoKey]);
                console.log('ok ' +prodottoNameMap[prodottoKey]);
			}

		}

		if(prodottiNameList.length>1){
			for (var i=prodottiNameList.length-1; i>=0; i--) {
			    if (prodottiNameList[i] === 'SICUREZZA') {
			        prodottiNameList.splice(i, 1);
			        break;       //<-- Uncomment  if only the first term has to be removed
			    }
			}
		}
        console.log('accountid '+ component.get('v.opty.AccountId'));
		component.set('v.prodottiNameList',prodottiNameList);
		helper.goToRecuperaMotivoSpesa(component, event, helper);

		//BICSWITCHON
		if(trattativa.Tipo_Trattativa__c != '12' && trattativa.Tipo_Trattativa__c != '11' && trattativa.Tipo_Trattativa__c != '08'){
		    if(trattativa.Tipo_Trattativa__c=='01' && (trattativa.GG_Punto_Vendita__c==null || trattativa.GG_Punto_Vendita__c==undefined || trattativa.GG_Punto_Vendita__c=='' || trattativa.GG_Punto_Vendita__c=='null' || trattativa.GG_Punto_Vendita__c=='undefined') && trattativa.Modalita_Recupero__c=='MR01'){
		        helper.goToRecuperaAccount(component, event, helper, component.get('v.opty.AccountId'),'');
            }else{
                helper.goToRecuperaAccount(component, event, helper,trattativa.GG_Punto_Vendita__c,trattativa.Modalita_Recupero__c);
            }

        }else if(trattativa.Tipo_Trattativa__c == '12' || trattativa.Tipo_Trattativa__c == '08'){
            helper.goToRecuperaAccount(component, event, helper, component.get('v.opty.AccountId'),'');
        }


        //BICSWITCHON
		/*if(trattativa.Tipo_Trattativa__c=='06' || (trattativa.Tipo_Trattativa__c=='01' && trattativa.Modalita_Recupero__c=='MR02')){
		    helper.goToRecuperaAccount(component, event, helper,trattativa.GG_Punto_Vendita__c,trattativa.Modalita_Recupero__c);
        }else	if(trattativa.Tipo_Trattativa__c=='08' || trattativa.Tipo_Trattativa__c=='12' || (trattativa.Tipo_Trattativa__c=='01' && !opty.Account.Z_Stato_Fatt__c)){ //BICSWITCHON prepopolo sede mo nc
			helper.goToRecuperaAccount(component, event, helper, component.get('v.opty.AccountId'),'');
		} else {
			if(trattativa.Modalita_Recupero__c=='MR01'){ //materiale omaggio
				helper.goToRecuperaAccount(component, event, helper,trattativa.GG_Punto_Vendita__c,'MO');
			} else if(trattativa.Modalita_Recupero__c=='MR02'){ //nota credito
				helper.goToRecuperaAccount(component, event, helper,trattativa.GG_Punto_Vendita__c,'NC');
			}


 
		}*/
        
	},


	setTrattativaAndRighe: function(component, event, helper) {
		var trattativaAndRigheList = component.get('v.trattativaAndRigheList');
		component.set('v.selectedRecordVend',component.get('v.selectedRecord'));
		component.set('v.selectedAccountVend',component.get('v.selectedAccount'));


		//console.log('tipoTrattativaMap ' + JSON.stringify(component.get('v.selectedRecord')));
		//console.log('modalitaRecuperoMap ' + JSON.stringify(component.get('v.selectedAccount')));

		//console.log('--- ' + JSON.stringify(trattativaAndRigheList));
	},

	/*

	checkboxEventSMFalse: function(component, event, helper) {
		var scontoMerce1 = component.find("scontoMerce1").get("v.value");
		component.set('v.trattativa.Sconto_Merce__c',scontoMerce1);
	},

	checkboxEventSMTrue: function(component, event, helper) {
		var scontoMerce = component.find("scontoMerce").get("v.value");
		component.set('v.trattativa.Sconto_Merce__c',scontoMerce);
	},

	*/

	checkboxEvent: function(component, event, helper) {
		var validaSede = component.find("validaSede").get("v.value");
		//var scontoMerce = component.find("scontoMerce").get("v.value");

		var prezzoNetto = component.find("prezzoNetto").get("v.value");
		var inApprovazione = component.find("inApprovazione").get("v.checked");
		component.set('v.trattativa.Valida_Sedi__c',validaSede);
		//component.set('v.trattativa.Sconto_Merce__c',scontoMerce);
		component.set('v.trattativa.Applica_a_PrezzoNetto__c',prezzoNetto);
		if(inApprovazione){
			//alert('inapp');
			component.set('v.trattativa.Fase__c','03');
		} else {
			//alert('noapp');
			component.set('v.trattativa.Fase__c','noApp');
		}

	},

	overRender: function(component, event, helper) {

	},
})