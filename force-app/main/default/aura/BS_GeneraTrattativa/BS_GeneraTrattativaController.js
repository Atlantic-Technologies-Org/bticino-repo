({
	overRender : function(component,event,helper){
 	   helper.responsiveCSSBS(component, event, helper);
    },
	doInit : function(component, event, helper) {
		//console.log('i');
		helper.goToVerifyUserAccess(component, event, helper); //BICSWT-958
		helper.generaPicklistDipendenti(component, event, helper);
		helper.verificaGeneraRighe(component, event, helper);
	},
	verifyRigheTipoTrat : function(component, event, helper) {
	 //console.log('----------- righeTipoTrat ' + JSON.stringify(component.get('v.righeTipoTrat')));
	},
	goToCalcola : function(component, event, helper) {
		var righeOkCheck= helper.verifyFields(component, event, helper);
        console.log('righeOkCheck ' + JSON.stringify(component.get('v.selectedRigheList')));
		if(righeOkCheck){

			//console.log('chiama generaTrattative')
			var righeListPNInit = component.get('v.righeListPN');
			var righeListNPNInit = component.get('v.righeListNPN');
			var opty = component.get('v.opty');
			//console.log('opty ' + JSON.stringify(opty));


			for(var ind in righeListPNInit){
				//righeListPN[ind].sobjectType = 'SObject';
				//console.log('PNLIST '+JSON.stringify(righeListPNInit[ind].tipiTrattativaMap));
				righeListPNInit[ind].tipiTrattativaMap = null;
				righeListPNInit[ind].modalitaRecuperoMap = null;
                if(righeListPNInit[ind].tipoTrattativa==undefined){
				    righeListPNInit[ind].tipoTrattativa = 'noVal';
				    righeListPNInit[ind].modalitaRecupero = '';
				}
			}
			for(var ind in righeListNPNInit){
				//righeListNPN[ind].sobjectType = 'SObject';
				//console.log('NPNLIST '+JSON.stringify(righeListNPNInit[ind].tipiTrattativaMap));
				righeListNPNInit[ind].tipiTrattativaMap = null;
				righeListNPNInit[ind].modalitaRecuperoMap = null;
                if(righeListNPNInit[ind].tipoTrattativa==undefined){
				     righeListNPNInit[ind].tipoTrattativa = 'noVal';
                      righeListNPNInit[ind].modalitaRecupero = '';
                 }
			}


			var action = component.get('c.calcolaRighe');
			action.setParams({
				'righeListPN'   : JSON.stringify(righeListPNInit),
				'righeListNPN'  : JSON.stringify(righeListNPNInit),
				'opty'			: opty
			});

			action.setCallback(this, function(response) {
				var state = response.getState();
				if (state === "SUCCESS") {
					var selectedRigheList = component.get('v.selectedRigheList');
					helper.generaPicklistDipendenti(component, event, helper);
					var storeResponse = response.getReturnValue();
					console.log('return calcola ' + JSON.stringify(storeResponse));
					var myArrayPN = [];
					var myArrayNPN = [];
					var righeListPN = component.get('v.righeListPN');
					var righeListNPN = component.get('v.righeListNPN');
					var righeTipoTrat = component.get('v.righeTipoTrat');
					var totRecuperoNPN = 0;
					var totRecuperoPN = 0;
					for(var ind in storeResponse){
						for(var key in righeListPN){
							for(var i = 0; i < selectedRigheList.length; i++) {

								if(storeResponse[ind].idWr===righeListPN[key].idWr){
									if( storeResponse[ind].idWr===selectedRigheList[i].idWr){
										righeListPN[key].scontoExtra=storeResponse[ind].scontoExtra;
										righeListPN[key].recupero=storeResponse[ind].recupero;
										righeListPN[key].recuperoEditable=storeResponse[ind].recuperoEditable;
										/*BICSWITCHON POC4 Segnalazioni*/
                                        if(righeListPN[key].tipoTrattativa =='01'){
                                            totRecuperoPN = parseFloat(totRecuperoPN) + parseFloat(righeListPN[key].recuperoEditable) ;
                                        }else{
                                            totRecuperoPN = parseFloat(totRecuperoPN) + parseFloat(righeListPN[key].recupero) ;
                                        }
									}



                                    /*if((i+1)==selectedRigheList.length){
										helper.popolaPicklist(component, event, helper,righeListPN[key]);
									}*/

								}
							}

							var keyRigaTratList = righeListPN[key].idWr+'-'+righeListPN[key].isNegArt+'-'+righeListPN[key].isPN;
                            for(var myMap in righeTipoTrat){
                                if(keyRigaTratList==righeTipoTrat[myMap].rigaKey){
                                    righeListPN[key].tipiTrattativaMap = righeTipoTrat[myMap].tipiTrattativaMap;
                                 }
                            }

						}

						for(var key in righeListNPN){
							for(var i = 0; i < selectedRigheList.length; i++) {
								if(storeResponse[ind].idWr===righeListNPN[key].idWr){
									if(storeResponse[ind].idWr===selectedRigheList[i].idWr){
										righeListNPN[key].scontoExtra=storeResponse[ind].scontoExtra;
										righeListNPN[key].recupero=storeResponse[ind].recupero;
										righeListNPN[key].recuperoEditable=storeResponse[ind].recuperoEditable;
                                        /*BICSWITCHON POC4 Segnalazioni*/
                                        if(righeListNPN[key].tipoTrattativa =='01'){
                                            totRecuperoNPN = parseFloat(totRecuperoNPN) + parseFloat(righeListNPN[key].recuperoEditable) ;

                                        }else{
                                            totRecuperoNPN = parseFloat(totRecuperoNPN) + parseFloat(righeListNPN[key].recupero) ;
                                        }

									}
									/*if((i+1)==selectedRigheList.length){
										helper.popolaPicklist(component, event, helper,righeListNPN[key]);
									}*/

								}
							}
                            var keyRigaTratList = righeListNPN[key].idWr+'-'+righeListNPN[key].isNegArt+'-'+righeListNPN[key].isPN;
                            for(var myMap in righeTipoTrat){
                                if(keyRigaTratList==righeTipoTrat[myMap].rigaKey){
                                    righeListNPN[key].tipiTrattativaMap = righeTipoTrat[myMap].tipiTrattativaMap;
                                 }
                            }
						}
					}
					component.set('v.righeListPN',righeListPN);
					component.set('v.righeListNPN',righeListNPN);
					component.set('v.totRecuperoNPN',totRecuperoNPN);
					component.set('v.totRecuperoPN',totRecuperoPN);
					var opty = component.get('v.opty');
                    if(opty.RecordTypeDevName__c == 'Vendita_al_banco' || opty.RecordTypeDevName__c == 'Promo' ){//BICSWITCHON POC4 vendita al banco e promo
                        component.set('v.checkAllNPN',true);
                        component.set('v.checkAllPN',true);
                    }

				} else if (state === "INCOMPLETE") {
					helper.generaPicklistDipendenti(component, event, helper);
					// do something
				} else if (state === "ERROR") {
					helper.generaPicklistDipendenti(component, event, helper);
					let errors = response.getError();
					let message = 'Unknown error'; // Default error message
					// Retrieve the error message sent by the server
					if(errors && Array.isArray(errors) && errors.length > 0)
						message = errors[0].message;

					//$A.get("e.force:closeQuickAction").fire();
					// 'error', 'warning', 'success', or 'info'.
					//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
					console.error(JSON.stringify(errors));
				}
			});
			$A.enqueueAction(action);

		}
	},
	gotToSalvaTrattative : function(component, event, helper) {
		var opty = component.get('v.opty');
		var trattativeAndRigheList = component.get('v.trattativeAndRigheList');
		var trattativeList = [];
		var righeTrattativeList = [];
		var autonumber = 0;
		var okCheck = helper.verificaTrattativa(component, event, helper);
		var selectedRighe= component.get('v.selectedRigheList');


		if(okCheck){

			var almostOneFalseCumulo = false;

			for(var i in trattativeAndRigheList){
                var ttRighe = trattativeAndRigheList[i];

                var trattativaObject = {};
                trattativaObject = ttRighe.testata;

                

                /*
                var righe = [];
                righe = ttRighe.righe;


                 var GGobbligatorio= true;
                 for(var ind in selectedRighe){
                    var riga = selectedRighe[ind];

                    for(var x in righe){
                        var rigaOK = righe[x];

                        console.log(riga.tipoTrattativa == trattativaObject.Tipo_Trattativa__c);
                        console.log(riga.modalitaRecupero == trattativaObject.Modalita_Recupero__c);
                        console.log(rigaOK.Z_Prodotto__c== riga.Z_Prodotto__c);
                        console.log(trattativaObject.GG_Punto_Vendita__c == '');
                         console.log(trattativaObject.Tipo_Trattativa__c == '01');
                          console.log(trattativaObject.Modalita_Recupero__c == '01');
                           console.log(riga.clienteFinaleNonFatturabile =='false');
                            console.log(riga.macrocategoriaAccettata=='true');
                             console.log(rigaOk.isVd__c == 'true');


                        if(riga.tipoTrattativa == trattativaObject.Tipo_Trattativa__c && riga.modalitaRecupero == trattativaObject.Modalita_Recupero__c && rigaOK.Z_Prodotto__c== riga.Z_Prodotto__c && trattativaObject.GG_Punto_Vendita__c == '' && trattativaObject.Tipo_Trattativa__c == '01' && trattativaObject.Modalita_Recupero__c == '01' && riga.clienteFinaleNonFatturabile =='false' && riga.macrocategoriaAccettata=='true' && rigaOk.isVd__c == 'true'){
                            GGobbligatorio= false;
                        }
                    }
                 }
                  console.log('GGobbligatorio  ' +GGobbligatorio);
                  */
                if((trattativaObject.Tipo_Trattativa__c=='06' || trattativaObject.Tipo_Trattativa__c=='01') && trattativaObject.Famiglia_Articolo__c=='Famiglia' && !trattativaObject.Da_cumulare__c){

                    almostOneFalseCumulo = true;
                    break;
                }
            }


            if(almostOneFalseCumulo){

                component.set('v.showConfirmDialog',true);
            } else {
                helper.goToSalvaTrattativeHelper(component, event, helper);
            }


			//console.log('trattativeList ' + JSON.stringify(trattativeList));



             /*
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
			*/
		}

	},

	 handleConfirmDialogYes : function(component, event, helper) {
            console.log('Yes');

            component.set('v.showConfirmDialog', false);
             helper.goToSalvaTrattativeHelper(component, event, helper);
        },

        handleConfirmDialogNo : function(component, event, helper) {
            //console.log('No');
            component.set('v.showConfirmDialog', false);
        },

	gotToGeneraTrattative : function(component, event, helper) {

		var righeOkCheck= helper.verifyFields(component, event, helper);
		var selectedRigheList = component.get('v.selectedRigheList');
		//console.log('chiama generaTrattative righeListPN ' + JSON.stringify(righeListPN) + ' righeListNPN ' + JSON.stringify(righeListNPN));
		//console.log('selected ' + JSON.stringify(component.get('v.selectedRigheList')));
		if(righeOkCheck){
			//console.log('chiama generaTrattative')

			var opty = component.get('v.opty');
            //console.log('opty ' + JSON.stringify(opty));

			for(var ind in selectedRigheList){
				selectedRigheList[ind].tipiTrattativaMap = null;
				selectedRigheList[ind].modalitaRecuperoMap = null;
			}

            //console.log('trattative ' + JSON.stringify(selectedRigheList));
			var action = component.get('c.generaTrattative');
			action.setParams({
				'totalRigheList': JSON.stringify(selectedRigheList),
				'opty'			: opty
			});

			action.setCallback(this, function(response) {
				var state = response.getState();
				if (state === "SUCCESS") {
					var storeResponse = response.getReturnValue();

					//console.log('storeResponse ' + JSON.stringify(storeResponse));
					var trattativeToInsertList = [];
					var righeTrattativeToInsertList = [];
					var trattativeAndRigheList = [];
                    var count = 0;
                    var prodottiList = [];
						for(var key in storeResponse){

							//console.log('trattativa ' + key);
							//console.log('righeTrattativa ' + JSON.stringify(storeResponse[key]));
							var keyValue = key.replace('{','').replace('}','');
							keyValue = keyValue.split(', ');
							var trat = {};
							keyValue.forEach(function(property) {
							    var tsplit = property.split('=');
							    trat[tsplit[0]] = tsplit[1];
							});
							//console.log(JSON.stringify(trat));
							//var uKTrattativaPN = rigaWr.ggId+rigaWr.tipoTrattativa+rigaWr.modalitaRecupero+rigaWr.scontoFinale;
							var stringSconto = storeResponse[key][0].Z_Sconto__c;
							trat.fakeId = trat.GG_Punto_Vendita__c+trat.Tipo_Trattativa__c+trat.Modalita_Recupero__c+count;
							trattativeToInsertList.push(trat);


							for(var key2 in storeResponse[key]){
								storeResponse[key][key2].idTrattativaFake = trat.fakeId;
								righeTrattativeToInsertList.push(storeResponse[key][key2]);
								//console.log('prodotto ' + JSON.stringify(storeResponse[key][key2].Z_Prodotto__c));
								prodottiList.push(storeResponse[key][key2].Z_Prodotto__c);
							}

							var tratRighe = {};
							tratRighe.testata = trat;
							tratRighe.righe = righeTrattativeToInsertList;
							trattativeAndRigheList.push(tratRighe);
							count++;

							for(var ind in selectedRigheList){

								helper.popolaPicklist(component, event, helper,selectedRigheList[ind]);
								helper.ricaricaModalitaRecupero(component, event, helper, selectedRigheList[ind])
								//console.log('riga ' + JSON.stringify(selectedRigheList[ind]));
							}

 
						}
						//console.log('trattative e righe ' + JSON.stringify(trattativeAndRigheList));

						component.set('v.trattativeAndRigheList',trattativeAndRigheList);
						component.set('v.step',2);
						component.set('v.trattativeList',trattativeToInsertList);

					//console.log('trattative ' +JSON.stringify(trattativeToInsertList));
					//console.log('righe trattative ' +JSON.stringify(trattativeAndRigheList));
					//console.log('popolo la mappa');
					helper.goToPopolaProdottoName(component, event, helper,prodottiList);
					component.set('v.backFromFuture',false);
					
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
		}
	}, changeCheckAllPN: function(component, event, helper) {
		var righeListePN = component.get('v.righeListPN');
		var checkAllPN = component.get('v.checkAllPN');
		helper.changeCheckAll(component, event, helper, true, righeListePN, checkAllPN);
	}, changeCheckAllNPN: function(component, event, helper) {
		var righeListeNPN = component.get('v.righeListNPN');
		var checkAllNPN = component.get('v.checkAllNPN');
		helper.changeCheckAll(component, event, helper, false, righeListeNPN, checkAllNPN);
	},
	setPNandNPN: function(component, event, helper) {
		//console.log('setpn');
		helper.goToSetPNandNPN(component, event, helper)

	},

	hideSpinner : function (component, event, helper) {
		component.set('v.loaded', true);
	},
 // automatically call when the component is waiting for a response to a server request.
	showSpinner : function (component, event, helper) {
		component.set('v.loaded', false);
	},

	goToStep1: function(component, event, helper) {
		component.set('v.backFromFuture',true);
		if(component.get('v.trattativeCreate')){
			component.set('v.selectedRigheList',[]);
			//component.set('v.selectedAccountFromConf',{});
			component.set('v.checkAllNPN',false);
			component.set('v.checkAllPN',false);
			component.set('v.trattativeList',[]);
			component.set('v.righeTrattativeList',[]);
			component.set('v.componentMessage','');
			component.set('v.notValid',false);
		}
		component.set('v.trattativeCreate',false);
		component.set('v.step',1);

		var righeListPN = component.get('v.righeListPN');
		var righeListNPN = component.get('v.righeListNPN');

		if(righeListPN.length>0 && righeListNPN.length==0){

			component.find("tabsetId").set("v.selectedTabId","one");
			//this.goToSetPnView(component, event, helper);
		}

	},
	setNPNView: function(component, event, helper) {
		component.set('v.isPNView',false);

	},
	setPNView: function(component, event, helper) {
		helper.goToSetPnView(component, event, helper);
	},
})