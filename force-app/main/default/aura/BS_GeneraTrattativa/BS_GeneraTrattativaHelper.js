({
	responsiveCSSBS : function(component, event, helper) {
		/*var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBSGeneraTrattativa1"]');

		$A.util.addClass(responsiveTableBS, 'slds-table');
		$A.util.addClass(responsiveTableBS, 'slds-table_bordered');
		$A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
		$A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
		$A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
		$A.util.addClass(responsiveTableBS, 'slds-wrap');

		var responsiveTableBS2 = document.querySelector('[aria-label="responsiveTableBSGeneraTrattativa2"]');
		$A.util.addClass(responsiveTableBS2, 'slds-table');
		$A.util.addClass(responsiveTableBS2, 'slds-table_bordered');
		$A.util.addClass(responsiveTableBS2, 'slds-table_fixed-layout');
		$A.util.addClass(responsiveTableBS2, 'slds-max-medium-table_stacked-horizontal');
		$A.util.addClass(responsiveTableBS2, 'slds-m-vertical_small');
		$A.util.addClass(responsiveTableBS2, 'slds-wrap');*/


		var isMobile = $A.get("$Browser.isPhone");
		var titleCard = component.get('v.opty.Name');
		component.set('v.isMobile',isMobile);
		//console.log('isMobile ' +isMobile);
		if(!isMobile){
			var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

			for (var i = 0; i < dynamicTruncates.length; i++) {
			  $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
			}
			titleCard = 'Genera trattative per ' + titleCard;
		}

		component.set('v.titleCard',titleCard);
	},

    //BICSWT-958
	goToVerifyUserAccess : function(component, event, helper){
	    var recordId = component.get('v.recordId');
        var action = component.get('c.verifyUserAccess');
        action.setParams({
            'recordId'   : recordId
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var userHasAccess = response.getReturnValue();
                component.set('v.hasAccess',userHasAccess);
                if(!userHasAccess){
                    component.set('v.titleErrorMessage','Non è possibile generare trattative per questa opportunità');
                    component.set('v.errorMessage','L\'utente non dispone dei permessi necessari');
                }
                console.log('VerifyUserAccess  ' + JSON.stringify(userHasAccess));
            } else if (state === "INCOMPLETE") {
                // do something
            } else if (state === "ERROR") {
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                // Retrieve the error message sent by the server
                if(errors && Array.isArray(errors) && errors.length > 0)
                    message = errors[0].message;

                $A.get("e.force:closeQuickAction").fire();
                // 'error', 'warning', 'success', or 'info'.
                //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
                console.error(message);
            }
        });
        $A.enqueueAction(action);
	},

	generaPicklistDipendenti : function(component, event, helper){
		//var recordId = component.get('v.recordId');
		var action = component.get('c.dependentPicklistTrattativa');
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				//console.log('DepPicklist storeresp ' + JSON.stringify(storeResponse));

				var ttmrList = [];
				var ttToInsertList = [];
				var mrToInsertList = [];
				for(var key in storeResponse){

					//console.log('sr key ' + JSON.stringify(storeResponse[key]))

					var mrToInsertList4tt = [];
					//console.log('tipo tt ' + key);
					//console.log('modalita recupero ' + JSON.stringify(storeResponse[key]));
					var keyValue = key.replace('{','').replace('}','');
					keyValue = keyValue.split(', ');
					var tt = {};
					keyValue.forEach(function(property) {
						var tsplit = property.split('=');
						tt[tsplit[0]] = tsplit[1];
					});
					//console.log('tt ' + JSON.stringify(tt));
					//var uKTrattativaPN = rigaWr.ggId+rigaWr.tipoTrattativa+rigaWr.modalitaRecupero+rigaWr.scontoFinale;
					//var stringSconto = storeResponse[key][0].Z_Sconto__c;
					//trat.fakeId = trat.GG_Punto_Vendita__c+trat.Tipo_Trattativa__c+trat.Modalita_Recupero__c+stringSconto;
					ttToInsertList.push(tt);
					mrToInsertList4tt.push(storeResponse[key]);
					mrToInsertList.push(storeResponse[key]);

					for(var key2 in storeResponse[key]){
						//storeResponse[key][key2].idTrattativaFake = trat.fakeId;
						//mrToInsertList4tt.push(storeResponse[key][key2]);

						//console.log('_' + (storeResponse[key][key2]));
					}

					var ttmrsingle = {};
					ttmrsingle.tipoTrattativa = tt;
					ttmrsingle.modalitaRecupero = mrToInsertList4tt;
					ttmrList.push(ttmrsingle);
				}
				component.set('v.ttAndMrList',ttmrList);
				component.set('v.ttList',ttToInsertList);
				component.set('v.mrList',mrToInsertList);
				//console.log('rimontato ' + JSON.stringify(ttmrList));




			} else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},

	verificaGeneraRighe : function(component, event, helper){
		var recordId = component.get('v.recordId');
		var action = component.get('c.verifyIsAccountEnabled');
		action.setParams({
			'recordId'   : recordId
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				component.set('v.opty',storeResponse);

                var closeDate = $A.localizationService.formatDate(storeResponse.CloseDate, "dd-MM-yyyy");
                var periodoAl = $A.localizationService.formatDate(storeResponse.Periodo_di_competenza_al__c, "dd-MM-yyyy");
                var periodoDal = $A.localizationService.formatDate(storeResponse.Periodo_di_competenza_dal__c, "dd-MM-yyyy");
                var blockButton = false;
                blockButton = (!(storeResponse.RecordTypeDevName__c == "Lavoro_Chiuso" && storeResponse.StageName == "Chiusa Vinta")) && storeResponse.StageName.includes("Chiusa");

				component.set('v.blockButton',blockButton);
				component.set('v.optyCloseDate',closeDate);
				component.set('v.optyPeriodoDal',periodoDal);
				component.set('v.optyPeriodoAl',periodoAl);
				/*component.set('v.isVD',storeResponse.Vendita_Diretta__c);*/// BICSWITCHON aggiungere HW
				component.set('v.isVD',storeResponse.Abilitazione_Canale__c == 'VD' || storeResponse.Abilitazione_Canale__c == 'VD/HW' ? true : false);// BICSWITCHON aggiungere HW
				var notActiveProds = storeResponse.ProdottiNonAttivi__c>0?true:false;
				component.set('v.notActiveProduct',notActiveProds);

				console.log('opty ' + JSON.stringify(component.get('v.opty')));
				var macroEnabled = ['GG','RIV','IQ'];
				//if(macroEnabled.includes(storeResponse.Account.Z_Macrocategoria__c)){

                if(storeResponse.BloccoCreazioneTrattativa__c){
                    component.set('v.isAccountEnabled',false);
                    component.set('v.titleErrorMessage','Non è possibile generare trattative per questa opportunità');
                    component.set('v.errorMessage','La generazione delle trattative è  bloccata');
                } else if(storeResponse.Stato__c=='Gara'){
                   component.set('v.isAccountEnabled',false);
                   component.set('v.titleErrorMessage','Non è possibile generare trattative per questa opportunità');
                   component.set('v.errorMessage','La generazione delle trattative è  bloccata per opportunità con finalità \'Gara\'');
               }else if(storeResponse.Account.Z_Partita_IVA__c==null || storeResponse.Account.Z_Partita_IVA__c==''){
					component.set('v.isAccountEnabled',false);
					component.set('v.titleErrorMessage','Non è possibile generare trattative per questo cliente');
					component.set('v.errorMessage','Partita IVA non presente');
				} else {
					component.set('v.isAccountEnabled',true);
					this.generaRigheWrapper(component, event, helper, recordId);
				}

                 if(notActiveProds){
                    component.set('v.componentMessage','Sono presenti dei prodotti non attivi. Rieffettuare una nuova negoziazione');
                    component.set('v.notValid',true);
                 }

			/*	} else {
					component.set('v.isAccountEnabled',false);
					component.set('v.titleErrorMessage','Non è possibile generare trattative per questo cliente');
					component.set('v.errorMessage','La Ragione Sociale associata all\'opprtunità deve essere Grossista / Installatore / Rivenditore');
					//TODO calcolawrappwer
				}*/
			} else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				$A.get("e.force:closeQuickAction").fire();
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},
	generaRigheWrapper: function(component, event, helper, recordId){
		var action = component.get('c.generaRighe');
		action.setParams({
			'recordId' : recordId
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				//var righeListPN = [];
				//var righeListNPN = [];
				//component.set('v.trattativeAndRigheList',storeResponse);
				//console.log('mystorerespo ' +storeResponse );
				for(var ind in storeResponse){
					var tipiTrattativeMap = [];
					//console.log('tipi change! 1');
					tipiTrattativeMap.push({value:'noVal',key:'--Seleziona--'});
					for(var key in storeResponse[ind].tipiTrattativaMap){
						if(storeResponse[ind].tipiTrattativaMap[key]!='12' || (storeResponse[ind].tipiTrattativaMap[key]=='12' && storeResponse[ind].isVd /* BICSWITCHON aggiungere HW component.get('v.isVD')*/)){
	                    	tipiTrattativeMap.push({value:storeResponse[ind].tipiTrattativaMap[key], key:key});
						}
	                }
					storeResponse[ind].tipiTrattativaMap = tipiTrattativeMap;
					console.log('trattative ' + JSON.stringify(tipiTrattativeMap));

					var modalitaRecuperoMap = [];
					modalitaRecuperoMap.push({value:'noVal',key:'--Seleziona--'});
					for(var key in storeResponse[ind].modalitaRecuperoMap){
	                    modalitaRecuperoMap.push({value:storeResponse[ind].modalitaRecuperoMap[key], key:key});
	                }
					storeResponse[ind].modalitaRecuperoMap = modalitaRecuperoMap;

					//console.log('oli pn ' + storeResponse[ind].PrezzoNetto__c);
					/*if(storeResponse[ind].isPN){
						righeListPN.push(storeResponse[ind]);
					} else {
						righeListNPN.push(storeResponse[ind]);
					}*/
				}
				//component.set('v.righeListPN',righeListPN);
				//component.set('v.righeListNPN',righeListNPN);
				component.set('v.righeList',storeResponse);
				if(storeResponse==null || storeResponse.length==0){
					component.set('v.titleErrorMessage','Nessuna riga disponibile');
					component.set('v.errorMessage','Non è possibile generare trattative per questa opportunità');
				}

				//console.log('righe wrapper ' + JSON.stringify(storeResponse));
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
	},
	goToSetPnView: function(component, event, helper) {
		//console.log('this');
		component.set('v.isPNView',true);
		this.generaPicklistDipendenti(component, event, helper);

	},
	goToSetPNandNPN: function(component, event, helper){
		var righeList = component.get('v.righeList');
		var righeListPN = [];
		var righeListNPN = [];
		for(var ind in righeList){
			if(righeList[ind].isPN || righeList[ind].isNegArt){
				righeListPN.push(righeList[ind]);
			} else {
				righeListNPN.push(righeList[ind]);
			}
		}

		component.set('v.righeListPN',righeListPN);
		component.set('v.righeListNPN',righeListNPN);
		var opty = component.get('v.opty');
		if(opty.RecordTypeDevName__c == 'Vendita_al_banco' || opty.RecordTypeDevName__c == 'Promo'){//BICSWITCHON POC4 vendita al banco e Promo
		    component.set('v.checkAllNPN',true);
		    component.set('v.checkAllPN',true);
        }
        this.saveInfoRigheNPN(component, event, helper);// BICSWITCHON 16/07/2020
        this.saveInfoRighePN(component, event, helper);// BICSWITCHON 16/07/2020
		//console.log('righeListPN ' + JSON.stringify(righeListPN));
		//console.log('righeListNPN ' + JSON.stringify(righeListNPN));
		if(righeListPN.length>0 && righeListNPN.length==0){

			component.find("tabsetId").set("v.selectedTabId","one");
			//this.goToSetPnView(component, event, helper);
		}
	},

	verifyFields: function(component, event, helper){
		component.set('v.componentMessage','');
		component.set('v.notValid',false);
		var okCheck = true;
		var errorPromo06 = '';
		var errorPromo11 = '';
		var opty = component.get('v.opty');
		var selectedRigheList = component.get('v.selectedRigheList');
		/*var isVD = component.get('v.isVD'); BICSWITCHON aggiungere HW */
		if(selectedRigheList.length==0){
			okCheck = false;
			component.set('v.componentMessage','Nessuna riga selezionata');
			component.set('v.notValid',true);
		} else {
			for(var ind in selectedRigheList){
                console.log('righe selezionate ' + JSON.stringify(selectedRigheList[ind]));
				var baseMessage = selectedRigheList[ind].isPN || selectedRigheList[ind].isNegArt?'Trattative su articoli ':'Trattative su famiglia ';
                   console.log('******************* selectedRigheList[ind].recordTypeName ' + selectedRigheList[ind].recordTypeName);
                    console.log('******************** electedRigheList[ind].nettoIQ ' + selectedRigheList[ind].nettoIQ + ' selectedRigheList[ind].valoreFatturatoMax ' + selectedRigheList[ind].valoreFatturatoMax);
				if(selectedRigheList[ind].recordTypeName.includes('Lavoro') && selectedRigheList[ind].nettoIQ > selectedRigheList[ind].valoreFatturatoMax){
                    okCheck = false;
                    var errorMessage = baseMessage+'- Netto IQ massimo fatturabile ' + selectedRigheList[ind].valoreFatturatoMax;
                    component.set('v.componentMessage',errorMessage)
                    component.set('v.notValid',true);
                    selectedRigheList[ind].hasError = true;
                    //break;
                } else if(selectedRigheList[ind].scontoBase > selectedRigheList[ind].scontoFinale){
					okCheck = false;
					var errorMessage = baseMessage+'- Lo Sconto Base non può essere maggiore dello Sconto Finale';
					component.set('v.componentMessage',errorMessage)
					component.set('v.notValid',true);
					selectedRigheList[ind].hasError = true;
					//break;
				} else if(selectedRigheList[ind].scontoBase == selectedRigheList[ind].scontoFinale /*&& selectedRigheList[ind].prodottoRTName == 'Articolo'*/ && selectedRigheList[ind].tipoTrattativa!='11' && selectedRigheList[ind].tipoTrattativa!='01' && ((opty.RecordTypeDevName__c == 'Promo' && !selectedRigheList[ind].creatoDaTO ) || opty.RecordTypeDevName__c != 'Promo' ) && opty.RecordTypeDevName__c != 'Vendita_al_banco' ){
					okCheck = false;
					var errorMessage = baseMessage+'-  Se Sconto Base e Sconto Finale sono uguali, il tipo trattativa deve essere "SO. Transfer Order"';
					component.set('v.componentMessage',errorMessage)
					component.set('v.notValid',true);
					selectedRigheList[ind].hasError = true;
				} else if(selectedRigheList[ind].scontoBase != selectedRigheList[ind].scontoFinale && selectedRigheList[ind].tipoTrattativa=='11' && (opty.RecordTypeDevName__c != 'Promo' && opty.RecordTypeDevName__c != 'Vendita_al_banco' && opty.RecordTypeDevName__c != 'Lavoro' && opty.RecordTypeDevName__c != 'Lavoro_Chiuso')){
                    okCheck = false;
                    var errorMessage = baseMessage+'- Per le trattative di tipo "SO. Transfer Order", lo Sconto Base non può essere diverso dallo Sconto Finale, ';
                    component.set('v.componentMessage',errorMessage)
                    component.set('v.notValid',true);
                    selectedRigheList[ind].hasError = true;
                }
				//if(okCheck){
					if( ((selectedRigheList[ind].nettoIQ =='' || selectedRigheList[ind].nettoIQ ==null) && !selectedRigheList[ind].isPN) || selectedRigheList[ind].tipoTrattativa=='noVal' || selectedRigheList[ind].tipoTrattativa=='' || selectedRigheList[ind].modalitaRecupero=='noVal' || selectedRigheList[ind].modalitaRecupero==''){
						okCheck = false;
						var nettoIqMessage = selectedRigheList[ind].isPN?'':' Netto IQ,';
						var errorMessage = baseMessage+'-'+nettoIqMessage+' Tipo trattativa e Modalità Recupero sono campi obbligatori';
						component.set('v.componentMessage',errorMessage)
						component.set('v.notValid',true);
						selectedRigheList[ind].hasError = true;
						//break;
					}
				//}

				if(!selectedRigheList[ind].isArticolo && selectedRigheList[ind].tipoTrattativa=='10' && selectedRigheList[ind].modalitaRecupero=='MR06'){
					okCheck = false;
					var errorMessage = baseMessage+'- Il prodotto selezionato non è abilitato alla Modalità Recupero \'Prezzo Netto\'';
					component.set('v.componentMessage',errorMessage)
					component.set('v.notValid',true);
					selectedRigheList[ind].hasError = true;
				}


				if(selectedRigheList[ind].tipoTrattativa=='12' && !selectedRigheList[ind].isValidVd && !selectedRigheList[ind].isValidHw){
					okCheck = false;
					var errorMessage = baseMessage+'- Il prodotto selezionato non è abilitato alla vendita diretta';
					component.set('v.componentMessage',errorMessage)
					component.set('v.notValid',true);
					selectedRigheList[ind].hasError = true;
				}


				if(selectedRigheList[ind].tipoTrattativa=='08' && opty.Account.Z_Stato_Fatt__c ){
					okCheck = false;
					var errorMessage = baseMessage+'- Tipo trattativa non selezionabile. La ragione sociale associata all\'opportunità non è fatturabile';
					component.set('v.componentMessage',errorMessage)
					component.set('v.notValid',true);
					selectedRigheList[ind].hasError = true;
				}

                // BICSWITCHON 26/08/2020
				if(selectedRigheList[ind].tipoTrattativa=='01' && (selectedRigheList[ind].recuperoEditable ==null || selectedRigheList[ind].recuperoEditable=='' || selectedRigheList[ind].recuperoEditable==0)  ){
                    okCheck = false;
                    var errorMessage = baseMessage+'- Le trattative One Shot devono avere un recupero maggiore di 0';
                    component.set('v.componentMessage',errorMessage)
                    component.set('v.notValid',true);
                    selectedRigheList[ind].hasError = true;
                }


                console.log('GG '+selectedRigheList[ind].ggId);
				if(/*!isVD BICSWITCHON aggiungere HW */ !selectedRigheList[ind].isVd && (selectedRigheList[ind].ggId==null || selectedRigheList[ind].ggId=='') && selectedRigheList[ind].tipoTrattativa!='08'){
					var GGobbligatorio= selectedRigheList[ind].tipoTrattativa=='01' && selectedRigheList[ind].clienteFinaleNonFatturabile == false && selectedRigheList[ind].modalitaRecupero == 'MR01' && selectedRigheList[ind].macrocategoriaAccettata==true ? false : true; // BICSWITCHON 16/07/2020
					if(GGobbligatorio==true ){// BICSWITCHON 16/07/2020
					    okCheck = false;
                        var errorMessage = baseMessage+'-  GG è un campo obbligatorio';
                        component.set('v.componentMessage',errorMessage)
                        component.set('v.notValid',true);
                        selectedRigheList[ind].hasError = true;
                    }

					//break;
				}

				if(opty.RecordTypeDevName__c == 'Promo'){//BICSWITCHON POC4 impedire la creazione di due trattative per le opty promo
                    if(selectedRigheList[ind].tipoTrattativa=='11'){
                        if(!errorPromo11.includes(selectedRigheList[ind].modalitaRecupero)){
                            errorPromo11 += ''+selectedRigheList[ind].modalitaRecupero;
                        }
                    }
                    if(selectedRigheList[ind].tipoTrattativa=='06'){
                         if(!errorPromo06.includes(selectedRigheList[ind].modalitaRecupero)){
                             errorPromo06 += ''+selectedRigheList[ind].modalitaRecupero;
                         }
                    }
                    if((errorPromo11!='' && errorPromo06!='') || (errorPromo06.length>4) || (errorPromo11.length>4)){
                        okCheck = false;
                        var errorMessage = baseMessage+'- Per le opportunità promo, le righe selezionate, devono avere lo stesso Tipo Trattativa e la stessa Modalità di recupero';
                        component.set('v.componentMessage',errorMessage)
                        component.set('v.notValid',true);

                    }
                }

				if(okCheck){
				    if(selectedRigheList[ind].tipoTrattativa=='01'){
				        component.set('v.sa')

                    }
					selectedRigheList[ind].hasError = false;
				}

			}
		}


		component.set('v.selectedRigheList',selectedRigheList);
		//console.log('selectedRigheList ' + JSON.stringify(selectedRigheList));

		return okCheck;
	},
	popolaPicklist : function(component, event, helper, riga){
	 var isVD = riga.isVd; /* BICSWITCHON aggiungere HW component.get('v.isVD')*/
	 var ttAndMrList  = component.get('v.ttAndMrList');
	 var ttList  = component.get('v.ttList');
	 var mrList  = component.get('v.mrList');
	 var tipiTrattativeMap = [];
	 var modalitaRecuperoMap = [];
	 console.log('ttList' + JSON.stringify(ttList) +  ' mrList ' + JSON.stringify(mrList));
		 if(isVD){
			 for(var key in ttList){
				 //if(Object.values(ttList[key])=='12'){
					 tipiTrattativeMap.push({key:Object.keys(ttList[key]), value:Object.values(ttList[key])});
					// riga.tipoTrattativa= '12';
				 //}
			 }

			 //component.set('v.tipiTrattativaMap', tipiTrattativeMap);
			 //this.ricaricaModalitaRecupero(component, event, helper);
		 } else {
			 //	alert('thisismy alert 2');
			 //console.log('tipi change! 2 modify');
			 tipiTrattativeMap.push({key:'--Seleziona--',value:'noVal'});
			 for(var key in ttList){
				 //var isSelected = Object.values(ttList[key])==riga.tipoTrattativa?true:false;
                 //console.log('mio val: Object.values ' + Object.values(ttList[key]) + ' Object keys '  + Object.keys(ttList[key]) + ' tipo trattativa ' + riga.tipoTrattativa + ' selected? ' + isSelected);
				 tipiTrattativeMap.push({key:Object.keys(ttList[key]), value:Object.values(ttList[key])});
			 }
			// component.set('v.tipiTrattativaMap', tipiTrattativeMap);
			 modalitaRecuperoMap.push({value:'noVal',key:'--Seleziona--'});

			// component.set('v.modalitaRecuperoMap',modalitaRecuperoMap);

		 }

        //console.log('mymap ' + JSON.stringify(tipiTrattativeMap));
		 riga.tipiTrattativaMap = tipiTrattativeMap;
		 riga.modalitaRecuperoMap = modalitaRecuperoMap;


	 //console.log('picklist dipendenti ' + JSON.stringify(ttAndMrList));
	 //console.log('picklist tt ' + JSON.stringify(ttList));
	 //console.log('picklist mr ' + JSON.stringify(mrList));

	},
	ricaricaModalitaRecupero: function(component, event, helper, selectedTipoTrattativa) {
	   var ttAndMrList = component.get('v.ttAndMrList');

	  	var modalitaRecuperoMapSelect = [];
	   var modalitaRecuperoMap = [];
	   for(var ind in ttAndMrList){
		   if(selectedTipoTrattativa.tipoTrattativa==Object.values(ttAndMrList[ind].tipoTrattativa)){
			   modalitaRecuperoMap = ttAndMrList[ind].modalitaRecupero;
			   for(var key in modalitaRecuperoMap){
				   for (var i = 0; i < Object.keys(modalitaRecuperoMap[key]).length; i++) {
					   var modalitaRecuperoMapSingle = {};
					   var myKey =  Object.keys(modalitaRecuperoMap[key])[i];
					   var myValue =  Object.values(modalitaRecuperoMap[key])[i];
					   //var isSelected =Object.values(modalitaRecuperoMap[key])[i]==selectedTipoTrattativa.modalitaRecupero?true:false;


					   modalitaRecuperoMapSingle.key = Object.keys(modalitaRecuperoMap[key])[i];
					   modalitaRecuperoMapSingle.value = Object.values(modalitaRecuperoMap[key])[i];
					   //modalitaRecuperoMapSingle.selected = isSelected;
					   modalitaRecuperoMapSelect.push(modalitaRecuperoMapSingle);

				   }
			   }
		   }
	   }
	   //component.set('v.rigaWrapper.modalitaRecupero',selectedTipoTrattativa.modalitaRecupero);
	   component.set('v.rigaWrapper.modalitaRecuperoMap',modalitaRecuperoMapSelect);
	   //console.log('picklist dipendenti ' + JSON.stringify(component.get('v.ttAndMrList')));
   },
   changeCheckAll: function(component, event, helper, isPN, righeListe, checkAll) {
	   //console.log('isPN ' + isPN);
	   //console.log('checkAll ' + checkAll);
	   // console.log('righeListe ' + JSON.stringify(righeListe));;
	   	var selectedRigheList = component.get('v.selectedRigheList');
		//console.log('totale lista ' + selectedRigheList.length);
		//console.log('totale selezionati ' + righeListe.length);
		   if(checkAll){
			   if(selectedRigheList.length>0){
				   var allRow = [];
				   for(var ind in righeListe){
					   //console.log('xx '+JSON.stringify(righeListe[ind]));
					    var isNotIn = true;
					   for(var key in selectedRigheList){

						    //console.log('xx '+righeListe[ind].idWr + ' ' +selectedRigheList[key].idWr );
						   if(righeListe[ind].idWr==selectedRigheList[key].idWr){
							   isNotIn = false;
							   break;
						   }

					   }
					   if(isNotIn){
						   //console.log('aggiungo ');
						   allRow.push(righeListe[ind]);
					   }
				   }

					var newlist = allRow;
				   newlist=allRow.concat(selectedRigheList);

					//console.log('totalissimo ' + newlist.length);
				   component.set('v.selectedRigheList',newlist);
			   } else {
				   component.set('v.selectedRigheList',righeListe);
			   }

		   } else {
			   selectedRigheList.sort();
			   righeListe.sort();
			   if(JSON.stringify(selectedRigheList)===JSON.stringify(righeListe)){
				   //console.log('uguale');
				   component.set('v.selectedRigheList',[]);
			   } else {

				   //console.log('non uguale');
				   var selectedList = [];

					for(var ind in selectedRigheList){
						var notFind = true;
						for(var key in righeListe){
						   if(righeListe[key].idWr===selectedRigheList[ind].idWr){
							   notFind = false;
						   }
						}
						if(notFind){
							selectedList.push(selectedRigheList[ind]);
						}

					}


					component.set('v.selectedRigheList',selectedList);


			   }

		   }
		   //console.log('cc'+component.get('v.selectedRigheList'));

   },
   verificaTrattativa: function(component, event, helper){
	   component.set('v.componentMessage','');
	   component.set('v.notValid',false);
	   var trattativeList = component.get('v.trattativeList');
	   var okCheck = true;
	   for(var ind in trattativeList){
		   console.log('trattaiva name ' + JSON.stringify(trattativeList[ind]));
		   if(trattativeList[ind].Periodo_Dal__c==null || trattativeList[ind].Periodo_Al__c ==null){
                     var errorMessage = trattativeList[ind].Descrizione__c+' - Inserire le date del Periodo di competenza';
                   component.set('v.componentMessage',errorMessage)
                   component.set('v.notValid',true);
                   okCheck = false;
           }
           if(trattativeList[ind].Periodo_Dal__c!=null && trattativeList[ind].Periodo_Al__c !=null){
                    var opty = component.get('v.opty'); //BICSWITCHON POC3


                    var formattedDal = $A.localizationService.formatDate(trattativeList[ind].Periodo_Dal__c, "yyyy-MM-dd");//datefix
                    var formattedAl = $A.localizationService.formatDate(trattativeList[ind].Periodo_Al__c, "yyyy-MM-dd");//datefix
                    var optyFormattedDal = $A.localizationService.formatDate(opty.Periodo_di_competenza_dal__c, "yyyy-MM-dd");//BICSWITCHON POC3
                    var optyFormattedAl = $A.localizationService.formatDate(opty.Periodo_di_competenza_al__c, "yyyy-MM-dd");//BICSWITCHON POC3
                    var optyFormattedCloseDate = $A.localizationService.formatDate(opty.CloseDate, "yyyy-MM-dd");//BICSWITCHON POC3
                    var optyFormattedCloseDateITA = $A.localizationService.formatDate(opty.CloseDate, "dd-MM-yyyy");//BICSWITCHON POC3

                     //console.log('DAL ' + trattativeList[ind].Periodo_Dal__c + ' // ' +mydateDal1 + ' // ' + formattedDal);
                     //console.log('AL ' + trattativeList[ind].Periodo_Al__c + ' // ' +mydateAl1 + ' // '+ ' ' + formattedAl);
                    if(formattedDal > formattedAl){

                        var errorMessage = trattativeList[ind].Descrizione__c+' - Periodo di competenza Dal non può essere maggiore di Periodo di competenza Al';
                        component.set('v.componentMessage',errorMessage)
                        component.set('v.notValid',true);
                        okCheck = false;
                    }else if(opty.RecordTypeDevName__c == 'Cliente' &&  formattedAl > optyFormattedCloseDate){ //BICSWITCHON POC3
                        var errorMessage = trattativeList[ind].Descrizione__c+' - Periodi di competenza della trattativa non possono essere al di fuori della data di chiusa dell\'opportunità  ( ' + optyFormattedCloseDateITA + ' )';//BICSWITCHON POC3
                        component.set('v.componentMessage',errorMessage)//BICSWITCHON POC3
                        component.set('v.notValid',true);//BICSWITCHON POC3
                        okCheck = false;//BICSWITCHON POC3
                    }
           }


		   if(okCheck){
			   //console.log('motivo spesa ' + trattativeList[ind].Motivo_Spesa__c);
			   if(trattativeList[ind].Motivo_Spesa__c  == 'noVal' || trattativeList[ind].Motivo_Spesa__c  == 'undefined' || trattativeList[ind].Motivo_Spesa__c  == undefined){
				  var errorMessage = trattativeList[ind].Descrizione__c+' - Motivo spesa è un campo obbligatorio';
					 component.set('v.componentMessage',errorMessage)
					 component.set('v.notValid',true);
					 okCheck = false;
			  }
		   }

		   //console.log('modalità recupero ' + trattativeList[ind].Modalita_Recupero__c + ' sede invio ' + trattativeList[ind].Sede_Invio_MO_NC__c);
		   if(okCheck){
			   //console.log('motivo spesa ' + trattativeList[ind].Motivo_Spesa__c);
			   //BICSWT-994 aggiunto controllo su MR04
			   if((trattativeList[ind].Modalita_Recupero__c=='MR02' || trattativeList[ind].Modalita_Recupero__c=='MR01' || trattativeList[ind].Modalita_Recupero__c=='MR04') && (trattativeList[ind].Sede_Invio_MO_NC__c  == '' || trattativeList[ind].Sede_Invio_MO_NC__c  == 'undefined' || trattativeList[ind].Sede_Invio_MO_NC__c  == undefined || trattativeList[ind].Sede_Invio_MO_NC__c  == null)){
				  var errorMessage = trattativeList[ind].Descrizione__c+' - Sede invio MO NC EX è un campo obbligatorio';
					 component.set('v.componentMessage',errorMessage)
					 component.set('v.notValid',true);
					 okCheck = false;
			  }
		   }
            //BICSWITCHON 16/07/2020
		   if(okCheck){
			   if(trattativeList[ind].Tipo_Trattativa__c=='01' && (trattativeList[ind].Motivo_del_contributo__c =='' || trattativeList[ind].Motivo_del_contributo__c==null)){
			        var errorMessage = trattativeList[ind].Descrizione__c+' - Motivo del contributo è un campo obbligatorio';
                    component.set('v.componentMessage',errorMessage)
                    component.set('v.notValid',true);
                    okCheck = false;
               }
		   }
	   }

	   return okCheck;
   },
   goToPopolaProdottoName: function(component, event, helper,prodottiList){

	  // console.log('goToPopolaProdottoName per i prodotti ' + JSON.stringify(prodottiList))
	   var action = component.get('c.popolaProdottoName');
	   action.setParams({
		   'prodottiIdList'   : prodottiList
	   });
	   action.setCallback(this, function(response) {
		   var state = response.getState();
		   if (state === "SUCCESS") {
			   var storeResponse = response.getReturnValue();
			   //console.log('mappa nomi prodotto ' + JSON.stringify(storeResponse));
			   component.set('v.prodottoNameMap',storeResponse);

		   } else if (state === "INCOMPLETE") {
			   // do something
		   } else if (state === "ERROR") {
			   let errors = response.getError();
			   let message = 'Unknown error'; // Default error message
			   // Retrieve the error message sent by the server
			   if(errors && Array.isArray(errors) && errors.length > 0)
				   message = errors[0].message;

			   $A.get("e.force:closeQuickAction").fire();
			   // 'error', 'warning', 'success', or 'info'.
			   //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
			   console.error(message);
		   }
	   });
	   $A.enqueueAction(action);
   },
    // BICSWITCHON 16/07/2020
    saveInfoRigheNPN : function(component, event, helper) {
        var righeListNPN = component.get('v.righeListNPN');
        var recuperoListNPN = component.get('v.recuperoListNPN');
        var scontoBaseListNPN = component.get('v.scontoBaseListNPN');
        var nettoIQListNPN = component.get('v.nettoIQListNPN');
        for(var ind in righeListNPN){
            recuperoListNPN.push(righeListNPN[ind].recupero);
            scontoBaseListNPN.push(righeListNPN[ind].scontoBase);
            nettoIQListNPN.push(righeListNPN[ind].nettoIQ);
        }

        component.set('v.recuperoListNPN',recuperoListNPN);
        component.set('v.scontoBaseListNPN',scontoBaseListNPN);
        component.set('v.nettoIQListNPN',nettoIQListNPN);
    },
    // BICSWITCHON 16/07/2020
    saveInfoRighePN : function(component, event, helper) {
        var righeListPN = component.get('v.righeListPN');
        var recuperoListPN = component.get('v.recuperoListPN');
        var scontoBaseListPN = component.get('v.scontoBaseListPN');
        var nettoIQListPN = component.get('v.nettoIQListPN');
        for(var ind in righeListPN){
            recuperoListPN.push(righeListPN[ind].recupero);
            scontoBaseListPN.push(righeListPN[ind].scontoBase);
            nettoIQListPN.push(righeListPN[ind].nettoIQ);
        }

        component.set('v.recuperoListPN',recuperoListPN);
        component.set('v.scontoBaseListPN',scontoBaseListPN);
        component.set('v.nettoIQListPN',nettoIQListPN);
    },

    // BICSWITCHON 25/08/2020 spostata funzione
    goToSalvaTrattativeHelper : function(component, event, helper) {
            component.set('v.loaded',false);
        var opty = component.get('v.opty');
        var trattativeAndRigheList = component.get('v.trattativeAndRigheList');
        var trattativeList = [];
        var righeTrattativeList = [];
        var autonumber = 0;

        for(var i in trattativeAndRigheList){
            var ttRighe = trattativeAndRigheList[i];

            var trattativaObject = {};
            trattativaObject = ttRighe.testata;
            trattativaObject.sobjectType = 'Trattativa__c';
            console.log('save trattativaObject.Periodo_Dal__c ' + trattativaObject.Periodo_Dal__c + ' trattativaObject.Periodo_Al__c ' + trattativaObject.Periodo_Al__c);
             var mydateDal = new Date(trattativaObject.Periodo_Dal__c);
            var mydateAl = new Date(trattativaObject.Periodo_Al__c);
            console.log('tempo ' + mydateDal.getTime());
            console.log('tempo ' + mydateDal.getTimezoneOffset());
            mydateDal.setTime( mydateDal.getTime() + Math.abs(mydateDal.getTimezoneOffset() * 60 * 1000) );//datefix
            mydateAl.setTime( mydateAl.getTime() + Math.abs(mydateAl.getTimezoneOffset() * 60 * 1000) );//datefix

            trattativaObject.Periodo_Dal__c = mydateDal;
            trattativaObject.Periodo_Al__c = mydateAl;
             //trattativaObject.Periodo_Dal__c ='2020-11-25';
             //           trattativaObject.Periodo_Al__c = '2020-11-26';
           // console.log('save after trattativaObject.Periodo_Dal__c ' + trattativaObject.Periodo_Dal__c + ' trattativaObject.Periodo_Al__c ' + trattativaObject.Periodo_Al__c);
            trattativaObject.GG_Punto_Vendita__c = (trattativaObject.GG_Punto_Vendita__c!='null')?trattativaObject.GG_Punto_Vendita__c:null;
            //mi costruisco un id fake da mettere in lookup alle righe per legarle alle trattative
            var prefix = 'a3q';
            trattativaObject.Id = autonumber;
            trattativeList.push(trattativaObject);

            console.log('trattativa ' + JSON.stringify(trattativaObject));
            //console.log('ttRighe.righe ' + JSON.stringify(ttRighe.righe));
            console.log('SLantini ttRighe.righe ' + JSON.stringify(ttRighe.righe));
            for(var k in ttRighe.righe){
                var riga = ttRighe.righe[k];

                if(trattativaObject.fakeId==riga.idTrattativaFake){
                    var rigaObject = {};
                    rigaObject = riga;
                    rigaObject.sobjectType = 'Z_Righe_MDN__c';
                    rigaObject.Trattativa__c = trattativaObject.Id;
                    rigaObject.recupero = null;
                    var prezzoGGst = riga.Z_Prezzo_GG_st__c;
                    console.log('#MIRKO prezzoGGst '+prezzoGGst);
                    var prezzoGGstSTRING = prezzoGGst.toString();
                    var partString = prezzoGGstSTRING.split('.');
                    var intergerPart = partString[0];
                    var decimalPart = null;
                    if(partString.length ==2){
                        console.log('#MIRKO decimal part exists ');
                        decimalPart = partString[1];
                        decimalPart = decimalPart.substring(0,4);
                    }

                    if(decimalPart != null){
                        prezzoGGstSTRING = intergerPart + '.' + decimalPart;
                    }
                    else{
                        prezzoGGstSTRING = intergerPart;
                    }
                    prezzoGGst = parseFloat(prezzoGGstSTRING);
                    console.log('#MIRKO prezzoGGst arrotondato '+prezzoGGst);

                    /*
                    if(prezzoGGst.length > 14){
                        prezzoGGst = prezzoGGst.slice(0, (prezzoGGst.length - 14));
                    }
                    */

                    rigaObject.Z_Prezzo_GG_st__c = prezzoGGst;
                    //BICSWITCHON
                    if(trattativaObject.Tipo_Trattativa__c=='01'){
                        rigaObject.Z_Sconto_Base__c = null;
                        rigaObject.Z_Fatt_Target_Famiglia__c=0;
                        rigaObject.Z_Sconto__c=null;

                    }

                    righeTrattativeList.push(rigaObject);
                }

            }

            //

            autonumber++;
        }



        var action = component.get('c.salvaTrattative');
        action.setParams({
            'trattativeList' : trattativeList,
            'righeTrattativeList' : righeTrattativeList,
            'opty'			         : opty
        });

        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
                location.reload();//BICSWITCHON POC4

                component.set('v.trattativeCreate',true);
                component.set('v.componentMessage','Le trattative sono state create correttamente');
                component.set('v.loaded',true);

            } else if (state === "INCOMPLETE") {
                // do something
                component.set('v.loaded',true);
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
                component.set('v.componentMessage',message);
              component.set('v.notValid',true);
              component.set('v.loaded',true);
            }
        });
        $A.enqueueAction(action);
    },
    showToast : function(component, header, message, type) {
            //console.log("Notifying the User with a Toast!\nVariant: " + variant + "\nTitle:" + header + "\nMessage: " + message + "\nMode: " + mode);

             var toastEvent = $A.get("e.force:showToast");
            toastEvent.setParams({
                "title": header,
                "message": message,
                "type": type
            });
            toastEvent.fire();


        }
})