({
	generaPicklistDipendenti : function(component, event, helper){
		var originAttribute = component.get('v.originAttribute');
		var whichDepAttr = originAttribute=='newButton'?'isNewOverride':'isGlobalButton';
		//var whichDepAttr ='isNewOverride'; //ftrapani, stessa query per tipo trattativa indipendentemente dalla provenienza
		this.goToRecuperaRT(component, event, helper);
		//var recordId = component.get('v.recordId');
		var action = component.get('c.dependentPicklistTrattativa');
		console.log('whichDepAttr ' + whichDepAttr);
		action.setParams({
			'whichDependent':whichDepAttr
		});

		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				console.log('DepPicklist storeresp ' + JSON.stringify(storeResponse));
				var isBackTrat = false;

				if(component.get('v.trattativa4Opty.Descrizione__c')!=null){
					isBackTrat = true;
					this.stepChanged(component, event, helper);

				}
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

					var ttmrsingle = {};
					ttmrsingle.tipoTrattativa = tt;
					ttmrsingle.modalitaRecupero = mrToInsertList4tt;


					ttmrList.push(ttmrsingle);
				}
				component.set('v.ttAndMrList',ttmrList);
				component.set('v.ttList',ttToInsertList);
				component.set('v.mrList',mrToInsertList);
				//console.log('rimontato ' + JSON.stringify(ttmrList));

				var ttAndMrList  = component.get('v.ttAndMrList');
				var ttList  = component.get('v.ttList');
				var mrList  = component.get('v.mrList');
				var tipiTrattativeMap = [];
				var modalitaRecuperoMap = [];

				tipiTrattativeMap.push({value:'noVal',key:'--Seleziona--'});

				var trattativa = component.get('v.trattativa4Opty');
				for(var key in ttList){


						//console.log('2 '+Object.keys(ttList[key]) + ' ' + Object.values(ttList[key]));

						var isSel = trattativa!=null && trattativa.Tipo_Trattativa__c==Object.values(ttList[key])?true:false;
						//console.log('is sel ' + isSel);

						tipiTrattativeMap.push({key:Object.keys(ttList[key]), value:Object.values(ttList[key]), selected:String(isSel)});

				}
				component.set('v.tipiTrattativaMap', tipiTrattativeMap);
				if(!isBackTrat){
					modalitaRecuperoMap.push({value:'noVal',key:'--Seleziona--'});
					component.set('v.modalitaRecuperoMap',modalitaRecuperoMap);
				}

				if(isBackTrat){
					this.goToRicaricaDependentBack(component, event, helper);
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

		var canaleMap = [];

		if(component.get('v.originAttribute')=='newButton'){
			canaleMap.push({value:'Sell in',key:'Sell in'});
			component.set('v.canale','Sell in');
		}
		component.set('v.canaleMap',canaleMap);

		var famigliaMap = [];

		famigliaMap.push({value:'noVal',key:'--Seleziona--'});

		if(component.get('v.originAttribute')=='globalButton'){
			famigliaMap.push({value:'Famiglia',key:'Famiglia'});
			component.set('v.famiglia','Famiglia');
		}


		component.set('v.famigliaMap',famigliaMap);

	},
	goToRecuperaAccount : function(component, event, helper, idGG){
		//alert('init tabtrat');
		console.log('trattativa goToRecuperaAccount ' + idGG);
		if(idGG!=null && idGG!='' && idGG!='null' && idGG!=undefined && idGG!='undefined'){

			var action = component.get('c.recuperaAccount');
			action.setParams({
				'idGG'   : idGG

			});

			action.setCallback(this, function(response) {
				var state = response.getState();
				if (state === "SUCCESS") {

					var storeResponse = response.getReturnValue();
					console.log(JSON.stringify(storeResponse));

					component.set('v.trattativa.Sede_Invio_MO_NC__c',storeResponse.Id);
					component.set('v.sedeInvioName',storeResponse.Name);

				//	component.find("sedeInvioMONC").get("v.body")[0].set("v.values", value);
				//	component.find('sedeInvioMONC').set('v.value',storeResponse.Id);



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
	goToRecuperaMotivoSpesa : function(component, event, helper,selectedTipoTrattativa){
		//alert('init tabtrat');
		var OBJ_NAME = 'Trattativa__c';
		var CTRL_FIELD_NAME = "Tipo_Trattativa__c";
		var DEP_FIELD_NAME = "Motivo_Spesa__c";
		var CTRL_SELECTED_VALUE = selectedTipoTrattativa;

		//console.log('CTRL_SELECTED_VALUE ' + CTRL_SELECTED_VALUE);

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
			var trattativa = component.get('v.trattativa4Opty');

			var motivoSpesaMap = [];
			motivoSpesaMap.push({value:'noVal', key:'--Seleziona--'});
			for(var key in motivoSpesaPicklist){
				//console.log(motivoSpesaPicklist[key].value + ' ' + motivoSpesaPicklist[key].text);

				var isSel = trattativa!=null && trattativa.Motivo_Spesa__c==motivoSpesaPicklist[key].value?true:false;
				//console.log('is sel ' + isSel);
				motivoSpesaMap.push({value:motivoSpesaPicklist[key].value, key:motivoSpesaPicklist[key].text, selected:String(isSel)});
			}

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
	goToRecuperaRT : function(component, event, helper){


		var action = component.get('c.recuperaRecordtypeBozza');

		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {

			var storeResponse = response.getReturnValue();
			//console.log('motivo spesa! ' + storeResponse);

			component.set('v.recordTypeBozza', storeResponse);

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

	goToSalvaTrattativa: function(component, event, helper,trattativa){
	    var originAttribute = component.get('v.originAttribute');

		var action = component.get('c.salvaTrattativa');

		action.setParams({
			'trattativa':trattativa,
		});

		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {

                var storeResponse = response.getReturnValue();
                if(originAttribute=='newButton'){

				    var navService = component.find("navService");

				    var pageReference = {
				        type: 'standard__recordPage',
				        attributes: {
				            "recordId": storeResponse.Id,
				            "objectApiName": "Trattativa__c",
				            "actionName": "view"
				        }
				    }

				    navService.navigate(pageReference);
				} else {

					//console.log('motivo spesa! ' + storeResponse);


					component.set('v.trattativa', storeResponse);

					console.log(JSON.stringify(storeResponse));
				}
			} else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;


				component.set('v.stringErrorMessage',message);
				// 'error', 'warning', 'success', or 'info'.
				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},

	verifyForm: function (component, event, helper,eventFields) {
		var isContinuativa = component.get('v.isContinuativa');
		var sedeInvioName = component.get('v.sedeInvioName');
		var stringErrorMessage = '';
		var returnValue = null;
		var proceed = true;
		console.log('verifica campi ' + JSON.stringify(eventFields));

        // BICSWITCHON 20/07/2020
        if(this.isNotEmpty(eventFields["Cliente__c"])){
            if(this.isNotEmpty(eventFields["Tipo_Trattativa__c"]) && component.get("v.ggObbligatorio")==true && !this.isNotEmpty(eventFields["GG_Punto_Vendita__c"]) && component.get("v.originAttribute") !='newButton' ){
                if(component.get("v.ggObbligatorio")==true){
                    stringErrorMessage = 'GG Punto Vendita è un campo obbligatorio';
                    component.set('v.stringErrorMessage',stringErrorMessage);
                    proceed = false;
                    returnValue =  false;
                }
            }
        }

        if(proceed==true){
            if(this.isNotEmpty(eventFields["Tipo_Trattativa__c"]) && this.isNotEmpty(eventFields["Modalita_Recupero__c"]) && this.isNotEmpty(eventFields["Motivo_Spesa__c"]) && this.isNotEmpty(eventFields["Canale__c"]) && this.isNotEmpty(eventFields["Famiglia_Articolo__c"]) && this.isNotEmpty(eventFields["Descrizione__c"]) && this.isNotEmpty(eventFields["Cliente__c"])){


                //console.log('sedeInvioName ' + sedeInvioName + ' ' + !this.isNotEmpty(sedeInvioName) + ' ' + !this.isNotEmpty(eventFields["Sede_Invio_MO_NC__c"]));
                if((eventFields["Modalita_Recupero__c"]=='MR01' || eventFields["Modalita_Recupero__c"]=='MR02') && !this.isNotEmpty(eventFields["Sede_Invio_MO_NC__c"])){
                    stringErrorMessage+= ' Sede Invio MO/NC/EX,';
                    returnValue = false;
                }
                //console.log('returnValue 1 ' + returnValue);

                /*if(eventFields["Modalita_Recupero__c"]!='MR02' && eventFields["Modalita_Recupero__c"]!='MR01' && eventFields["Sconto_Merce__c"]){
                    stringErrorMessage+= ' Sconto merce non applicabile per Modalità recupero diverse da materiale omaggio,';
                    returnValue = false;
                }BICSWITCHON POC2*/
                //console.log('returnValue 2 ' + returnValue);

                if(!this.isNotEmpty(eventFields["GG_Punto_Vendita__c"]) && eventFields["Canale__c"]=="Sell out"){
                    stringErrorMessage+= ' GG Punto Vendita,';
                    returnValue = false;
                }
                //console.log('returnValue 3 ' + returnValue);




                if(this.isNotEmpty(eventFields["Periodo_Dal__c"]) && this.isNotEmpty(eventFields["Periodo_Al__c"])  ){
                    //console.log('returnValue 3b ' + returnValue);
                    if(returnValue==null){
                        returnValue =  true;
                    }
                    //console.log('returnValue 3c ' + returnValue);
                } else {
                    if(!this.isNotEmpty(eventFields["Periodo_Dal__c"]))
                        stringErrorMessage+= ' Periodo Dal,';
                    if(!this.isNotEmpty(eventFields["Periodo_Al__c"]))
                        stringErrorMessage+= ' Periodo Al,';

                    returnValue =  false;
                    //console.log('returnValue 3d ' + returnValue);
                }



                //console.log('returnValue 4 ' + returnValue);

            } else {
                if(!this.isNotEmpty(eventFields["Tipo_Trattativa__c"]))
                    stringErrorMessage+= ' Tipo Trattativa,';
                    if(!this.isNotEmpty(eventFields["Modalita_Recupero__c"]))
                        stringErrorMessage+= ' Modalità Recupero,';
                        if(!this.isNotEmpty(eventFields["Motivo_Spesa__c"]))
                            stringErrorMessage+= ' Motivo Spesa,';
                            if(!this.isNotEmpty(eventFields["Canale__c"]))
                                stringErrorMessage+= ' Sell in / Sell out,';
                                if(!this.isNotEmpty(eventFields["Famiglia_Articolo__c"]))
                                    stringErrorMessage+= ' Famiglia Articolo,';
                                    if(!this.isNotEmpty(eventFields["Descrizione__c"]))
                                        stringErrorMessage+= ' Nome Trattativa,';
                                        if(!this.isNotEmpty(eventFields["Cliente__c"]))
                                            stringErrorMessage+= ' Ragione Sociale,';

                returnValue =  false;
            }
            //console.log('returnValue 5 ' + returnValue);
            if(stringErrorMessage!=''){
                stringErrorMessage = stringErrorMessage.substring(0, stringErrorMessage.length - 1)
            }
            component.set('v.stringErrorMessage',stringErrorMessage);
        }





		return returnValue;


	},

	isNotEmpty: function(field){
		//console.log('field ' + field);
		if(field!=null && field!='' && field!='undefined' && field!=undefined && field!='noVal' ){
		//	console.log('pieno');
			return true;
		} else {
		//	console.log('vuoto');
			return false;
		}
	},

	stepChanged: function(component, event, helper) {
		console.log('stepChanged ');
		var trattativa = component.get('v.trattativa4Opty');
		console.log('trattativa back ' + JSON.stringify(trattativa));
		if(trattativa!=null){

			component.set('v.tipoTrattativa',trattativa.Tipo_Trattativa__c);
			//component.find('selectTipoTrattativa').set('v.value',trattativa.Tipo_Trattativa__c);
			component.set('v.motivoSpesa',trattativa.Motivo_Spesa__c);
			//component.find('selectMotivoSpesa').set('v.value',trattativa.Motivo_Spesa__c);
			component.find('selectModalitaRecupero').set('v.value',trattativa.Modalita_Recupero__c);
			//component.find('selectCanale').set('v.value',trattativa.Canale__c);
			component.find('selectFamiglia').set('v.value',trattativa.Famiglia_Articolo__c);
			component.find('descrizione').set('v.value',trattativa.Descrizione__c);
			component.find('clienteForm').set('v.value',trattativa.Cliente__c);
			component.set('v.trattativa.Cliente__c',trattativa.Cliente__c)
			component.find('periodoDal').set('v.value',(trattativa.Periodo_Dal__c).toISOString());
			component.find('periodoAl').set('v.value',(trattativa.Periodo_Al__c).toISOString());
			component.find('gg').set('v.value',trattativa.GG_Punto_Vendita__c);
			//component.find('sedeInvioMONC').set('v.value',trattativa.Sede_Invio_MO_NC__c);
				component.find('campagnaform').set('v.value',trattativa.CampaignId__c);
				component.find('cumulare').set('v.value',trattativa.Da_cumulare__c);//BICSWITCHON 23/07/2020
			component.set('v.trattativa.CampaignId__c','');


			//component.find('SM').set('v.value',trattativa.Sconto_Merce__c);BICSWITCHON POC2
			component.find('VS').set('v.value',trattativa.Valida_Sedi__c);
			component.find('APN').set('v.value',trattativa.Applica_a_PrezzoNetto__c);

		}
	},


	goToRicaricaDependentBack:function(component, event, helper) {
		//console.log('entro qui  goToRicaricaDependentBack');
		var ttAndMrList = component.get('v.ttAndMrList');

		var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');
		//console.log('backselectedTipoTrattativa ' + selectedTipoTrattativa);
		var trattativa = component.get('v.trattativa4Opty');
		var modalitaRecuperoMapSelect = [];
		var modalitaRecuperoMap = [];
		var canaleMap = [];
		var famigliaMap = [];
		for(var ind in ttAndMrList){
			//console.log(selectedTipoTrattativa + ' ' + Object.values(ttAndMrList[ind].tipoTrattativa));
			if(selectedTipoTrattativa==Object.values(ttAndMrList[ind].tipoTrattativa)){

				//console.log('1 '+Object.keys(ttAndMrList[ind].tipoTrattativa));
				//console.log('2 '+Object.values(ttAndMrList[ind].tipoTrattativa));

				if (['09','10'].indexOf(selectedTipoTrattativa) > -1){

					famigliaMap.push({value:'noVal',key:'--Seleziona--'});
					famigliaMap.push({value:'Articolo',key:'Articolo'});

				}

				if (!(['09','10'].indexOf(selectedTipoTrattativa) > -1)){
					famigliaMap.push({value:'noVal',key:'--Seleziona--'});

					famigliaMap.push({value:'Articolo',key:'Articolo'});
					famigliaMap.push({value:'Famiglia',key:'Famiglia'});

				}


				//se ho entrambi i valori non preseleziono nulla
				if (['10','13'].indexOf(selectedTipoTrattativa) > -1){
					canaleMap.push({value:'noVal',key:'--Seleziona--'});

				}
				if (['05','06','07','08','09','10','11','12','13'].indexOf(selectedTipoTrattativa) > -1){
					canaleMap.push({value:'Sell out',key:'Sell out'});
					//if(component.get('v.canale')=='noVal')

				}
				if (['01','02','03','04','10','13'].indexOf(selectedTipoTrattativa) > -1){
					canaleMap.push({value:'Sell in',key:'Sell in'});

				}

				component.set('v.canale',trattativa.Canale__c);

				modalitaRecuperoMap = ttAndMrList[ind].modalitaRecupero;

				//console.log(JSON.stringify(modalitaRecuperoMap));
				for(var key in modalitaRecuperoMap){

					//console.log('modalitaRecuperoMap ' + modalitaRecuperoMap[key]);
					//console.log('modalitaRecuperoMap key ' + key);


					for (var i = 0; i < Object.keys(modalitaRecuperoMap[key]).length; i++) {
						var modalitaRecuperoMapSingle = {};

						var myKey =  Object.keys(modalitaRecuperoMap[key])[i];
						var myValue =  Object.values(modalitaRecuperoMap[key])[i];

						modalitaRecuperoMapSingle.key = Object.keys(modalitaRecuperoMap[key])[i];
						modalitaRecuperoMapSingle.value = Object.values(modalitaRecuperoMap[key])[i];

						modalitaRecuperoMapSelect.push(modalitaRecuperoMapSingle);
						if(i==0){
							component.set('v.modalitaRecupero',myValue);
						}
						//console.log(myKey + ' ' + myValue);
					  //text += "The number is " + i + "<br>";
					}
				}
			}

		}
		this.goToRecuperaMotivoSpesa(component, event, helper,selectedTipoTrattativa);
		component.set('v.modalitaRecuperoMap',modalitaRecuperoMapSelect);
		component.set('v.canaleMap',canaleMap);
		component.set('v.famigliaMap',famigliaMap);

		//console.log('picklist dipendenti ' + JSON.stringify(component.get('v.ttAndMrList')));

	},

	goToRicaricaDependent:function(component, event, helper) {
		var ttAndMrList = component.get('v.ttAndMrList');
		var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');

		//component.set('v.canaleMap',canaleMap);
		//console.log(JSON.stringify(selectedTipoTrattativa));

		//console.log(JSON.strinigfy(ttAndMrList.get(selectedTipoTrattativa)));
		//component.set('v.modalitaRecuperoMap',ttAndMrList.get(selectedTipoTrattativa));
		var modalitaRecuperoMapSelect = [];
		var modalitaRecuperoMap = [];
		var canaleMap = [];
		var famigliaMap = [];
		for(var ind in ttAndMrList){
			if(selectedTipoTrattativa==Object.values(ttAndMrList[ind].tipoTrattativa)){

				//console.log('1 '+Object.keys(ttAndMrList[ind].tipoTrattativa));
				//console.log('2 '+Object.values(ttAndMrList[ind].tipoTrattativa));

				if(component.get('v.originAttribute')!='globalButton'){
					if (['09','10'].indexOf(selectedTipoTrattativa) > -1){
						famigliaMap.push({value:'noVal',key:'--Seleziona--'});
						famigliaMap.push({value:'Articolo',key:'Articolo'});
						component.set('v.famiglia','noVal');
					}

					if (['01','02'].indexOf(selectedTipoTrattativa) > -1){
						famigliaMap.push({value:'noVal',key:'--Seleziona--'});
						famigliaMap.push({value:'Famiglia',key:'Famiglia'});
						component.set('v.famiglia','noVal');
					}


					if (!(['09','10','01','02'].indexOf(selectedTipoTrattativa) > -1)){
						famigliaMap.push({value:'noVal',key:'--Seleziona--'});
						famigliaMap.push({value:'Articolo',key:'Articolo'});
						famigliaMap.push({value:'Famiglia',key:'Famiglia'});
						component.set('v.famiglia','noVal');
					}

				}

				if(component.get('v.originAttribute')!='newButton'){
					//se ho entrambi i valori non preseleziono nulla
					if (['10','13'].indexOf(selectedTipoTrattativa) > -1){
						canaleMap.push({value:'noVal',key:'--Seleziona--'});
						component.set('v.canale','noVal');
					}
					if (['05','06','07','08','09','10','11','12','13'].indexOf(selectedTipoTrattativa) > -1){
						canaleMap.push({value:'Sell out',key:'Sell out'});
						//if(component.get('v.canale')=='noVal')
						if (!(['10','13'].indexOf(selectedTipoTrattativa) > -1))
							component.set('v.canale','Sell out');
					}
					if (['01','02','03','04','10','13'].indexOf(selectedTipoTrattativa) > -1){
						canaleMap.push({value:'Sell in',key:'Sell in'});
						if (!(['10','13'].indexOf(selectedTipoTrattativa) > -1))
							component.set('v.canale','Sell in');
					}
				}

				modalitaRecuperoMap = ttAndMrList[ind].modalitaRecupero;

				//console.log(JSON.stringify(modalitaRecuperoMap));
				for(var key in modalitaRecuperoMap){

					//console.log('modalitaRecuperoMap ' + modalitaRecuperoMap[key]);
					//console.log('modalitaRecuperoMap key ' + key);


					for (var i = 0; i < Object.keys(modalitaRecuperoMap[key]).length; i++) {
						var modalitaRecuperoMapSingle = {};

						var myKey =  Object.keys(modalitaRecuperoMap[key])[i];
						var myValue =  Object.values(modalitaRecuperoMap[key])[i];

						modalitaRecuperoMapSingle.key = Object.keys(modalitaRecuperoMap[key])[i];
						modalitaRecuperoMapSingle.value = Object.values(modalitaRecuperoMap[key])[i];

						modalitaRecuperoMapSelect.push(modalitaRecuperoMapSingle);
						if(i==0){
							component.set('v.modalitaRecupero',myValue);
						}
						//console.log(myKey + ' ' + myValue);
					  //text += "The number is " + i + "<br>";
					}
				}
			}

		}
		this.goToRecuperaMotivoSpesa(component, event, helper,selectedTipoTrattativa);
		component.set('v.modalitaRecuperoMap',modalitaRecuperoMapSelect);
		if(component.get('v.originAttribute')!='newButton'){
			component.set('v.canaleMap',canaleMap);
		}
		if(component.get('v.originAttribute')!='globalButton'){
			component.set('v.famigliaMap',famigliaMap);
		}
		//console.log('picklist dipendenti ' + JSON.stringify(component.get('v.ttAndMrList')));

	},
	clearFakeInput: function(component, event, helper, trueInput, fakeInput, fieldToReplace, fakeValue){
		var cFindFake = component.find(fakeInput);
		var cFindTrue = component.find(trueInput);
		//console.log('verify fakeValue ' + component.get(fakeValue));
		if(component.get(fakeValue)!='' && component.get(fakeValue)!=null && component.get(fakeValue)!=undefined){
			console.log('mostro fake ');
			$A.util.removeClass(cFindFake, 'hiddenLookup');
			$A.util.addClass(cFindFake, 'showLookup');
			$A.util.removeClass(cFindTrue, 'showLookup');
			$A.util.addClass(cFindTrue, 'hiddenLookup');
		} else {
			console.log('mostro originale ');
			$A.util.removeClass(cFindFake, 'showLookup');
			$A.util.addClass(cFindFake, 'hiddenLookup');
			$A.util.removeClass(cFindTrue, 'hiddenLookup');
			$A.util.addClass(cFindTrue, 'showLookup');
			component.set(fieldToReplace,'');
		}
	},
	goToSetTrattativa:  function (component, event, helper,eventFields, periodDalDate, periodAlDate) {
		var originAttribute = component.get('v.originAttribute');
		var trattativa = component.get('v.trattativa');
		trattativa.Tipo_Trattativa__c =component.get('v.tipoTrattativa');
		trattativa.Modalita_Recupero__c = component.get('v.modalitaRecupero');
		trattativa.Motivo_Spesa__c =  component.get('v.motivoSpesa');
		trattativa.Canale__c = component.get('v.canale');
		trattativa.RecordTypeId =component.get('v.recordTypeBozza.Id');
		trattativa.Famiglia_Articolo__c =component.get('v.famiglia');
		trattativa.Descrizione__c =eventFields["Descrizione__c"];
		trattativa.Da_cumulare__c =eventFields["Da_cumulare__c"];//BICSWITCHON 23/07/2020
		//trattativa.Cliente__c =eventFields["Cliente__c"];
		trattativa.Fase__c = '03';

		/*trattativa.Anno_Dal__c =periodoDalStringValue;
		trattativa.Mese_Dal__c =meseDalStringValue;
		trattativa.Anno_Al__c =periodoAlStringValue;
		trattativa.Mese_Al__c =meseAlStringValue;*/

		trattativa.Periodo_Dal__c =periodDalDate;
		trattativa.Periodo_Al__c =periodAlDate;
		//trattativa.GG_Punto_Vendita__c =eventFields["GG_Punto_Vendita__c"];
		//trattativa.Sede_Invio_MO_NC__c =eventFields["Sede_Invio_MO_NC__c"];
		//trattativa.CampaignId__c =eventFields["CampaignId__c"];
		//trattativa.Sconto_Merce__c =eventFields["Sconto_Merce__c"]; BICSWITCHON POC2
		trattativa.Valida_Sedi__c =eventFields["Valida_Sedi__c"];
		trattativa.Applica_a_PrezzoNetto__c =eventFields["Applica_a_PrezzoNetto__c"];
		component.set('v.trattativa4Opty',trattativa);
		//alert(JSON.stringify(trattativa));
		if(originAttribute=='newButton'){
			helper.goToSalvaTrattativa(component, event, helper,trattativa);
		} else {
			component.set('v.step',2);
		}
	},
 
	// BICSWITCHON 21/07/2020
    goToRetriveObbligatorietaGG: function (component, event, helper) {

        if(component.get('v.trattativa.Cliente__c') != null && component.get('v.trattativa.Cliente__c')!=''){
            var action = component.get('c.ggObbligatorio');
            action.setParams({
    		    'clienteId':component.get('v.trattativa.Cliente__c'),
    		    'modRecupero':component.get('v.modalitaRecupero'),
    		});
    		action.setCallback(this, function(response){
                var state = response.getState();
                if (state === "SUCCESS") {
                    var storeResponse = response.getReturnValue();
                    if(component.get('v.tipoTrattativa')!= null && component.get('v.tipoTrattativa')=='01'){
                        if(storeResponse){
                            component.set("v.ggObbligatorio",true);
                        }else{
                            component.set("v.ggObbligatorio",false);
                        }

                    }else{
                        component.set("v.ggObbligatorio",true);
                    }
                } else if (state === "INCOMPLETE") {
                    console.log('INCOMPLETE!');
                } else if (state === "ERROR") {
                    let errors = response.getError();
                    let message = 'Unknown error'; // Default error message
                    if(errors && Array.isArray(errors) && errors.length > 0)
                        var stringErrorMessage = errors[0].message;
                    component.set('v.stringErrorMessage',stringErrorMessage);
                    console.log('ERROR!');
                }
            });
            $A.enqueueAction(action);
        }
    },
    // BICSWITCHON 26/08/2020
    setFlagFalse01: function (component, event, helper) {
        var tipoTrattativa = component.get('v.tipoTrattativa');
        if(tipoTrattativa=='01'){
            //component.find("SM").set("v.value", false); BICSWITCHON
            component.find("VS").set("v.value", false);
            component.find("APN").set("v.value", false);
        }


    },
    //BICSWITCHON
    setSedeInvio : function (component, event, helper) {

        var modRecupero = component.get('v.modalitaRecupero');
        var clienteId = component.get('v.trattativa.Cliente__c');
        var tipoTrattativa = component.get('v.tipoTrattativa');

        if(tipoTrattativa!=null && tipoTrattativa!=undefined && tipoTrattativa!=''
            && clienteId!=null && clienteId!=undefined && clienteId!=''
            && modRecupero!=null && modRecupero!=undefined && modRecupero!=''){


            var action1 = component.get('c.sedeInvio');
            action1.setParams({
                'clienteId':component.get('v.trattativa.Cliente__c'),
                'modRecupero':component.get('v.modalitaRecupero'),
            });
            action1.setCallback(this, function(response){
                var state = response.getState();
                if (state === "SUCCESS") {
                    var storeResponse = response.getReturnValue();
                    console.log('test ' + JSON.stringify(storeResponse));
                    if(storeResponse != null){

                        //component.find('sedeInvioMONC').set("v.value",value);
                        component.set('v.trattativa.Sede_Invio_MO_NC__c',storeResponse.Id);
                        component.set('v.sedeInvioName',storeResponse.Name);
                    }

                } else if (state === "INCOMPLETE") {
                    console.log('INCOMPLETE!');
                } else if (state === "ERROR") {
                    let errors = response.getError();
                    let message = 'Unknown error'; // Default error message
                    if(errors && Array.isArray(errors) && errors.length > 0)
                        var stringErrorMessage = errors[0].message;
                    component.set('v.stringErrorMessage',stringErrorMessage);
                    console.log('ERROR!');
                }
            });
            $A.enqueueAction(action1);
        }
    },

    //BICSWITCHON
    checkProfileEnabled : function (component, event, helper) {

        var action1 = component.get('c.returnUser');
        action1.setCallback(this, function(response){
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = '';
                storeResponse = response.getReturnValue();
                console.log('test ' + JSON.stringify(storeResponse));
                var originAttribute = '';
                originAttribute = component.get('v.originAttribute');
                if(storeResponse == 'Z_FTC_MKT' && originAttribute=='newButton'){
                    component.set('v.isEnable',false);
                }
                console.log('testiamo if');

            } else if (state === "INCOMPLETE") {
                console.log('INCOMPLETE!');
            } else if (state === "ERROR") {
                let errors = response.getError();
                let message = 'Unknown error'; // Default error message
                if(errors && Array.isArray(errors) && errors.length > 0)
                    var stringErrorMessage = errors[0].message;
                component.set('v.stringErrorMessage',stringErrorMessage);
                console.log('ERROR!');
            }
        });
        $A.enqueueAction(action1);
    }

})