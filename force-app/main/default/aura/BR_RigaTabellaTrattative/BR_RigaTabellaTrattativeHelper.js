({
	goToRecuperaAccount : function(component, event, helper, accountId, modRecupero){
		//alert('init tabtrat');
		//console.log('trattativa goToRecuperaAccount ' + component.get('v.trattativa.ggId'));
		if(accountId!=null && accountId!='' && accountId!='null' && accountId!=undefined && accountId!='undefined'){
            console.log('mr0 ' + modRecupero);
            console.log('startwith mr0 ' + modRecupero.startsWith('MR0'));
			var action = component.get('c.recuperaAccount');
			action.setParams({
				'idAccount'   : accountId,
				'modRecupero' : modRecupero,
			});

			action.setCallback(this, function(response) {
				var state = response.getState();
				if (state === "SUCCESS") {

					var storeResponse = response.getReturnValue();
					component.set('v.selectedRecord',storeResponse);
					component.set('v.selectedAccount',storeResponse);

					/*console.log('sconto merce ' + JSON.stringify(storeResponse.Z_Sconto_Merce__c));
					if(storeResponse.Z_Sconto_Merce__c == true){
					    component.set('v.trattativa.Sconto_Merce__c', true);//BICSWITCHON
                    }else{
                        component.set('v.trattativa.Sconto_Merce__c', false);//BICSWITCHON

                    }
                    console.log('sort '+ component.get('v.trattativa.Sconto_Merce__c')); BICSWITCHON POC2*/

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
		}
	},

	goToRecuperaMotivoSpesa : function(component, event, helper){
		//alert('init tabtrat');
		var motiviSpesaByRT = component.get('v.motiviSpesaByRT');
        var tipoTrattativa = component.get('v.trattativa.Tipo_Trattativa__c');
		var OBJ_NAME = 'Trattativa__c';
		var CTRL_FIELD_NAME = "Tipo_Trattativa__c";
		var DEP_FIELD_NAME = "Motivo_Spesa__c";
		var CTRL_SELECTED_VALUE = component.get('v.trattativa.Tipo_Trattativa__c');

		console.log('CTRL_SELECTED_VALUE ' + CTRL_SELECTED_VALUE);

		var action = component.get('c.calcolaMotivoSpesa');
		action.setParams({
			'objectType':OBJ_NAME,
			'controllerName':CTRL_FIELD_NAME,
			'dependentFieldName':DEP_FIELD_NAME,
			'parentValue':CTRL_SELECTED_VALUE

		});

		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {

			var storeResponse = response.getReturnValue();
			//console.log('motivo spesa! ' + storeResponse);

			var mapObjectList = JSON.parse(storeResponse);
			var motivoSpesaPicklist = mapObjectList[CTRL_SELECTED_VALUE];
			//console.log('motivo spesa 2! ' + JSON.stringify(mapList));

			var motivoSpesaMap = [];
            var opty = component.get('v.opty');//BICSWITCHON POC3

			motivoSpesaMap.push({value:'noVal', key:'--Seleziona--'});
			for(var key in motivoSpesaPicklist){
                //motiviSpesaByRT [{"OpportunityRT__c":"Lavoro","TipoTrattativa__c":"06","MotiviSpesa__c":"20;23","Id":"m0e0E000000CcgxQAC"}]
                for(var ind in motiviSpesaByRT){
                    var mapCMD = motiviSpesaByRT[ind];

                     console.log('RecordTypeDevName__c  ' + opty.RecordTypeDevName__c + ' ' + mapCMD.OpportunityRT__c);
                     console.log('tipoTrattativa  ' + tipoTrattativa + ' ' + mapCMD.TipoTrattativa__c);
                     console.log('mapCMD.MotiviSpesa__c  ' + mapCMD.MotiviSpesa__c + ' ' +  motivoSpesaPicklist[key].value  );

                    if(opty.RecordTypeDevName__c.includes(mapCMD.OpportunityRT__c) && (tipoTrattativa == mapCMD.TipoTrattativa__c || mapCMD.TipoTrattativa__c==undefined || mapCMD.TipoTrattativa__c=='' || mapCMD.TipoTrattativa__c==null) && mapCMD.MotiviSpesa__c.includes(motivoSpesaPicklist[key].value)){
                        console.log('qui');
                        var selectMotivoSpesaRTPromo = false;
                        selectMotivoSpesaRTPromo =  opty.RecordTypeDevName__c=='Promo' && opty.Campagna_promozionale__r.Z_Tipo_Promozione__c == motivoSpesaPicklist[key].value;
                        motivoSpesaMap.push({value:motivoSpesaPicklist[key].value, key:motivoSpesaPicklist[key].text, selected:selectMotivoSpesaRTPromo });//BICSWITCHON POC3
                       if( selectMotivoSpesaRTPromo){
                             component.set('v.trattativa.Motivo_Spesa__c', motivoSpesaPicklist[key].value);//BICSWITCHON POC4 Promo
                        }


                    }
                }
            }

			/*
			for(var key in motivoSpesaPicklist){
				//console.log(motivoSpesaPicklist[key]);
				console.log('tipi di recupero ' + motivoSpesaPicklist[key].value + ' ' + motivoSpesaPicklist[key].text);
				if(opty.RecordTypeDevName__c == 'Cliente' ){//BICSWITCHON POC3
				    if(motivoSpesaPicklist[key].value == '22' || motivoSpesaPicklist[key].value == '34' ){//BICSWITCHON POC3
                        motivoSpesaMap.push({value:motivoSpesaPicklist[key].value, key:motivoSpesaPicklist[key].text});//BICSWITCHON POC3
                    }

				}else if(opty.RecordTypeDevName__c == 'Vendita_al_banco'){//BICSWITCHON POC4 Vendita al banco
				    if(motivoSpesaPicklist[key].value == '32' || motivoSpesaPicklist[key].value == '33' ){//BICSWITCHON POC3
                        motivoSpesaMap.push({value:motivoSpesaPicklist[key].value, key:motivoSpesaPicklist[key].text});//BICSWITCHON POC3
                    }

                }else if(opty.RecordTypeDevName__c == 'Promo' && opty.Campagna_promozionale__c!= null && motivoSpesaPicklist[key].value == opty.Campagna_promozionale__r.Z_Tipo_Promozione__c ){//BICSWITCHON POC4 Promo
                    
                    motivoSpesaMap.push({value:motivoSpesaPicklist[key].value, key:motivoSpesaPicklist[key].text,  selected:true});//BICSWITCHON POC4 Promo
                    component.set('v.trattativa.Motivo_Spesa__c', motivoSpesaPicklist[key].value);//BICSWITCHON POC4 Promo

                }else if(opty.RecordTypeDevName__c == 'Lavoro'){//BICSWITCHON POC3 Lavoro
                    if(motivoSpesaPicklist[key].value == '20' || motivoSpesaPicklist[key].value == '23' || motivoSpesaPicklist[key].value == '30' || motivoSpesaPicklist[key].value == '21' || motivoSpesaPicklist[key].value == '36' || motivoSpesaPicklist[key].value == '35' || motivoSpesaPicklist[key].value == '28'){//BICSWITCHON POC3 Lavoro
                        motivoSpesaMap.push({value:motivoSpesaPicklist[key].value, key:motivoSpesaPicklist[key].text});//BICSWITCHON POC3 Lavoro 
                    }

                }else{
				    motivoSpesaMap.push({value:motivoSpesaPicklist[key].value, key:motivoSpesaPicklist[key].text});
				}
			}
			*/

			component.set('v.motivoSpesaMap', motivoSpesaMap);


			} else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;


				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},

	calculateName: function(component, event, helper) {
		var optyName = component.get('v.opty.Name');
		var opty = component.get('v.opty');

		var tipoTrattativaMap = component.get('v.tipoTrattativaMap');
	 	var modalitaRecuperoMap = component.get('v.modalitaRecuperoMap');

		var trattativaAndRigheList = component.get('v.trattativaAndRigheList');

		var trattativeToInsertList = [];
		var righeTrattativeToInsertList = [];

		//console.log(' trat + righe' + JSON.stringify(trattativaAndRigheList));
		component.set('v.trattativa',trattativaAndRigheList.testata);

        if(opty.RecordTypeDevName__c != 'Cliente'){//BICSWITCHON POC3
            var today = $A.localizationService.formatDate(new Date(), "yyyy-MM-dd");//datefix
            component.set('v.trattativa.Periodo_Dal__c', today);//datefix
 
            var dataAttuale = new Date();//datefix
            var futureDate = new Date(dataAttuale.getFullYear(), dataAttuale.getMonth(), dataAttuale.getDate()+7);//datefix
            var newFutureDate = $A.localizationService.formatDate(futureDate, "yyyy-MM-dd");//datefix
            component.set('v.trattativa.Periodo_Al__c', newFutureDate);//datefix
        }else{//BICSWITCHON POC3
            component.set('v.trattativa.Periodo_Dal__c', null);//BICSWITCHON POC3
            component.set('v.trattativa.Periodo_Al__c', null);//BICSWITCHON POC3

        }

//
		//BICSWITCHON
        var trattativa = component.get('v.trattativa');
        console.log('tratta ' +JSON.stringify(trattativa));
        if((trattativa.Tipo_Trattativa__c == '06' && trattativa.Modalita_Recupero__c == 'MR02') || (trattativa.Tipo_Trattativa__c == '05' && trattativa.Modalita_Recupero__c == 'MR01')){
            component.set('v.trattativa.Da_cumulare__c', 'true');
        }
		component.set('v.righeTrattativaList',trattativaAndRigheList.righe);

		var trattativa = component.get('v.trattativa');
		var stringName = '';
		for(var ind in tipoTrattativaMap){
			//console.log('trattativa ' +trattativa.Tipo_Trattativa__c + ' =  ' + tipoTrattativaMap[ind].value + ' - ' + tipoTrattativaMap[ind].key)
			if(trattativa.Tipo_Trattativa__c==tipoTrattativaMap[ind].value){
				stringName+= tipoTrattativaMap[ind].key+' - ';
			}
		}
		for(var ind in modalitaRecuperoMap){
			//console.log('trattativa ' +trattativa.Modalita_Recupero__c + ' =  ' + modalitaRecuperoMap[ind].value + ' - ' + modalitaRecuperoMap[ind].key)
			if(trattativa.Modalita_Recupero__c==modalitaRecuperoMap[ind].value){
				stringName+= modalitaRecuperoMap[ind].key;
			}
		}
		component.set('v.trattativaName',stringName);
        if(trattativa.Tipo_Trattativa__c=='08'){
        	var mapLookupFilters = {'Z_Stato_Fatt__c':false,'Z_Stato_Cliente__c':'Attivo'};
            component.set('v.mapSedeInvioFilters',mapLookupFilters);
        }
        
        
		var trattativaVar = component.get('v.trattativa');
		var mr = trattativaVar.Modalita_Recupero__c;
		var pn = trattativaVar.Famiglia_Articolo__c;
		//console.log('mr ' + mr + ' pn ' + pn);
		if(mr!='MR02' && mr!='MR01' && trattativa.Tipo_Trattativa__c != '12' && trattativa.Tipo_Trattativa__c != '06' ){
			trattativaVar.Sede_Invio_MO_NC__c = '';
			var divtoggleok = component.find('toggleLookupOk');
			 $A.util.removeClass(divtoggleok, 'slds-show');
			 $A.util.addClass(divtoggleok, 'slds-hide');
			var divtoggleko = component.find('toggleLookupKo');
			$A.util.removeClass(divtoggleko, 'slds-hide');
			$A.util.addClass(divtoggleko, 'slds-show');
		}

		if(pn=='Articolo'){

			var prezzoNetto = component.find('prezzoNetto');
			$A.util.removeClass(prezzoNetto, 'slds-show');
			$A.util.addClass(prezzoNetto, 'slds-hide');
			var prezzoNettoKO = component.find('prezzoNettoKO');
			$A.util.removeClass(prezzoNettoKO, 'slds-hide');
			$A.util.addClass(prezzoNettoKO, 'slds-show');
		}


	},

	//BICSWITCHON
	goToDisable : function(component, event, helper){

        var sedeInvio = component.get('v.selectedRecord');
        if(sedeInvio!=undefined && sedeInvio!=null){
            var action = component.get('c.disattivaCumulare');
        	action.setParams({
        	    'idSedeInvio'   : sedeInvio.Id,
        	});

        	action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var storeResponse = response.getReturnValue();
                    console.log('storeResponse ' + storeResponse);
                    if(storeResponse==true){
                        var trattativa = component.get('v.trattativa');
                        if(trattativa.Tipo_Trattativa__c == '01'){
                            component.set('v.disableCumulare',true);
                            component.set('v.trattativa.Da_cumulare__c',false);
                        }else{
                            component.set('v.disableCumulare',false);
                        }
                    }else{
                        component.set('v.disableCumulare',false);
                    }

                } else if (state === "INCOMPLETE") { 
                    // do something
                } else if (state === "ERROR") {
                    let errors = response.getError();
                    let message = 'Unknown error'; // Default error message
                    // Retrieve the error message sent by the server
                    if(errors && Array.isArray(errors) && errors.length > 0)
                    message = errors[0].message;
                    console.error(message);
                }
        	});
        	$A.enqueueAction(action);
        }else{
            component.set('v.disableCumulare',false);
        }

    },


})