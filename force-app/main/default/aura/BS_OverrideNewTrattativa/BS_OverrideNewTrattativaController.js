({
	doInit : function(component, event, helper) {
		console.log('doInit');

		var todayTimeStamp = +new Date; // Unix timestamp in milliseconds
		var oneDayTimeStamp = 1000 * 60 * 60 * 24; // Milliseconds in a day
		var yesterdayDate = new Date(todayTimeStamp - oneDayTimeStamp);
		var todayDate = new Date();
		var yesterdayString = yesterdayDate.getFullYear() + '-' + (yesterdayDate.getMonth() + 1) + '-' + yesterdayDate.getDate();
		var todayString = todayDate.getFullYear() + '-' + (todayDate.getMonth() + 1) + '-' + todayDate.getDate();

		component.set('v.trattativa.Periodo_Dal__c', yesterdayString);
		component.set('v.trattativa.Periodo_Al__c', todayString);

		helper.generaPicklistDipendenti(component, event, helper);
		/*if(component.get('v.trattativa4Opty.Descrizione__c')!=null){
			helper.stepChanged(component, event, helper);
		} else {

		}*/
        //BICSWITCHON
        helper.checkProfileEnabled(component, event, helper);
	},
	showRequiredFields: function(component, event, helper){
		$A.util.addClass(component.find("fase"), "customRequired");
		$A.util.addClass(component.find("famigliaArticolo"), "customRequired");
		$A.util.addClass(component.find("descrizione"), "customRequired");
		$A.util.addClass(component.find("cliente"), "customRequired");
		$A.util.removeClass(component.find("periodoDal"), "customRequired");
		$A.util.removeClass(component.find("periodoAl"), "customRequired");


	},

	setRequiredFields: function(component, event, helper){
		var tipoTrattativa = component.get('v.tipoTrattativa');
		var isContinuativa = false;
		var modRecupero = component.get('v.modalitaRecupero');//BICSWITCHON
        console.log('Modrecup ' + modRecupero);//BICSWITCHON
		if (['01','02','05'].indexOf(tipoTrattativa) > -1){
			isContinuativa=true;
			//$A.util.removeClass(component.find("gg"), "customRequired");
		} else if(tipoTrattativa!='noVal') {
			isContinuativa=false;
		}
		component.set('v.isContinuativa',isContinuativa);

        helper.goToRetriveObbligatorietaGG(component, event, helper);
        helper.setSedeInvio(component, event, helper);//BICSWITCHON
        if((tipoTrattativa=='01' || tipoTrattativa =='02' || tipoTrattativa == '05' || tipoTrattativa == '06') && modRecupero== 'MR01' ){
            //component.set('v.trattativa.Da_cumulare__c',true);
            component.find('cumulare').set('v.value',true);//BICSWITCHON
        }else{
            //component.set('v.trattativa.Da_cumulare__c',false);
            component.find('cumulare').set('v.value',false);//BICSWITCHON
        }
	},

	setInvioMO: function(component, event, helper){
		var idGG = component.get('v.trattativa.GG_Punto_Vendita__c');
		var sedeInvio = component.get('v.trattativa.Sede_Invio_MO_NC__c');
		console.log('gg modificato ' + idGG);
		if(idGG!=null && idGG!='' && !helper.isNotEmpty(sedeInvio) && idGG !== 'MALFORMED_ID'){
			helper.goToRecuperaAccount(component, event, helper,idGG);
		}


	},
	clearRagSoc: function(component, event, helper){
		helper.clearFakeInput(component, event, helper, 'sedeInvioMONC', 'sedeInvioMONCfake','v.trattativa.Sede_Invio_MO_NC__c','v.sedeInvioName');
	},
	clearCampagna: function(component, event, helper){
		helper.clearFakeInput(component, event, helper, 'sedeInvioMONC', 'sedeInvioMONCfake','v.trattativa.Sede_Invio_MO_NC__c','v.sedeInvioName');
	},
	clearGg: function(component, event, helper){
		helper.clearFakeInput(component, event, helper, 'sedeInvioMONC', 'sedeInvioMONCfake','v.trattativa.Sede_Invio_MO_NC__c','v.sedeInvioName');
	},


	clearSedeInvio: function(component, event, helper){

		helper.clearFakeInput(component, event, helper, 'sedeInvioMONC', 'sedeInvioMONCfake','v.trattativa.Sede_Invio_MO_NC__c','v.sedeInvioName');
	},

	ricaricaDependent: function(component, event, helper) {
		helper.goToRicaricaDependent(component, event, helper);
		console.log('test');
		helper.setFlagFalse01(component, event, helper);
        		console.log('test');
	},



	handleSubmit: function(component, event, helper) {
		var originAttribute = component.get('v.originAttribute');
		var periodoDal = component.get('v.trattativa.Periodo_Dal__c');
		var periodoAl = component.get('v.trattativa.Periodo_Al__c');

		console.log(component.get('v.tipoTrattativa') + ' ' + component.get('v.modalitaRecupero') + ' ' + component.get('v.motivoSpesa') + ' ' + component.get('v.canale'))
		event.preventDefault(); // stop form submission
		var eventFields = event.getParam("fields");
		eventFields["RecordTypeId"] = component.get('v.recordTypeBozza.Id');
		eventFields["Tipo_Trattativa__c"] = component.get('v.tipoTrattativa');
		eventFields["Modalita_Recupero__c"] = component.get('v.modalitaRecupero');
		eventFields["Motivo_Spesa__c"] = component.get('v.motivoSpesa');
		eventFields["Canale__c"] = component.get('v.canale');
		eventFields["Famiglia_Articolo__c"] = component.get('v.famiglia');
		eventFields["Fase__c"] = '03';
		eventFields["Periodo_Dal__c"] = new Date(component.get('v.trattativa.Periodo_Dal__c'));
		eventFields["Periodo_Al__c"] = new Date(component.get('v.trattativa.Periodo_Al__c'));
		var periodDalDate = new Date(component.get('v.trattativa.Periodo_Dal__c'));
		var periodAlDate = new Date(component.get('v.trattativa.Periodo_Al__c'));
		eventFields["Cliente__c"] = component.get('v.trattativa.Cliente__c');
		eventFields["GG_Punto_Vendita__c"] = component.get('v.trattativa.GG_Punto_Vendita__c');
		eventFields["Sede_Invio_MO_NC__c"] = component.get('v.trattativa.Sede_Invio_MO_NC__c');
		eventFields["CampaignId__c"] = component.get('v.trattativa.CampaignId__c');
		eventFields["Da_cumulare__c"] = component.find('cumulare').get("v.value"); //BICSWITCHON 23/07/2020
		console.log('cumulare ' + eventFields["Da_cumulare__c"] +' '+ component.find('cumulare').get("v.value"));

		console.log('periodoDal ' + periodoDal + ' periodoAl ' + periodoAl);

        /*var periodoDalStringValue = '';
        var meseDalStringValue = '';
		var dayDalStringValue = '';
		var periodoDalString = String(periodoDal);
		console.log('periodoDalString ' + periodoDalString);
		if(periodoDalString.includes('-')){
			var periodoDalArray = periodoDalString.split("-");
			if(periodoDalArray.length==3){
                periodoDalStringValue = periodoDalArray[0];
				meseDalStringValue = periodoDalArray[1];
				dayDalStringValue = periodoDalArray[2];
			}
		} else {
			console.log('getYear periodoDal ' + new Date(periodoDal).getFullYear());
			periodoDalStringValue = String(periodoDal.getFullYear());
			meseDalStringValue = String(periodoDal.getMonth());
			dayDalStringValue =  String(periodoDal.getDate());

		}

        var periodoAlStringValue = '';
        var meseAlStringValue = '';
		var dayAlStringValue = '';
		var periodoAlString = String(periodoAl);
        if(periodoAlString.includes('-')){
			var periodoAlArray = periodoAlString.split("-");
			if(periodoAlArray.length==3){
				periodoAlStringValue = periodoAlArray[0];
				meseAlStringValue = periodoAlArray[1];
				dayAlStringValue =  periodoAlArray[2];
				console.log('1');
			}
		} else {
			periodoAlStringValue = String(periodoAl.getFullYear());
			meseAlStringValue = String(periodoAl.getMonth());
			dayAlStringValue =  String(periodoAl.getDate());
			console.log('2');
		}


		if(meseDalStringValue<10 && meseDalStringValue.length==1 ){
			meseDalStringValue = '0'+meseDalStringValue;
		}
		if(meseAlStringValue<10 && meseAlStringValue.length==1){
			meseAlStringValue = '0'+meseAlStringValue;
		}

		if(dayDalStringValue<10 && dayDalStringValue.length==1){
			dayDalStringValue = '0'+dayDalStringValue;
		}
		if(dayAlStringValue<10 && dayAlStringValue.length==1){
			dayAlStringValue = '0'+dayAlStringValue;
		}

		console.log('meseDalStringValue ' + meseDalStringValue + ' meseAlStringValue ' + meseAlStringValue);*/

		//eventFields["Anno_Dal__c"] = periodoDalStringValue;
        //eventFields["Mese_Dal__c"] = meseDalStringValue;

        //eventFields["Anno_Al__c"] = periodoAlStringValue;
        //eventFields["Mese_Al__c"] = meseAlStringValue;

		//var periodDalDate = new Date(periodoDalStringValue, meseDalStringValue, dayDalStringValue);
		//var periodAlDate = new Date(periodoAlStringValue, meseAlStringValue, dayAlStringValue);

		var isValidForm = helper.verifyForm(component, event, helper,eventFields);

        console.log('isValidForm ' + isValidForm);

		if(isValidForm){


			//if(component.get('v.canale')=='Sell in'){
				var action = component.get('c.verifyIsGG');
				action.setParams({
					'clienteId':component.get('v.trattativa.Cliente__c'),
					'tipoTrattativa':component.get('v.tipoTrattativa')
				});
				action.setCallback(this, function(response) {
					var state = response.getState();
					if (state === "SUCCESS") {
						var storeResponse = response.getReturnValue();

						if(storeResponse){
							var errorMessage = '';
							if(component.get('v.tipoTrattativa')=='08'){
								errorMessage = 'La Ragione Sociale associata alla trattativa deve essere Grossista / Installatore / Rivenditore fatturabile';
							} else {
								errorMessage = 'La Ragione Sociale associata alla trattativa deve essere Grossista / Installatore / Rivenditore';
							}
							component.set('v.stringErrorMessage',errorMessage);
						} else {
						      console.log('ragione sociale ok');

						    if(component.get('v.tipoTrattativa')=='08' || component.get('v.modalitaRecupero') == 'MR04'){
						        console.log('è una diretta cf o extrasconto');
						        helper.goToSetTrattativa(component, event, helper,eventFields, periodDalDate, periodAlDate);
						    } else {
						          console.log('non è una diretta cf o extrasconto');
						        if(component.get('v.trattativa.Sede_Invio_MO_NC__c')!='' && component.get('v.trattativa.Sede_Invio_MO_NC__c')!=null && component.get('v.trattativa.Sede_Invio_MO_NC__c')!=undefined){

						             console.log('ho la sede invio mo');
						            var action2 = component.get('c.isGGAccount');
						            console.log('gg id ' + JSON.stringify(component.get('v.trattativa.Sede_Invio_MO_NC__c')));
                                    action2.setParams({
                                        'clienteId':component.get('v.trattativa.Sede_Invio_MO_NC__c')
                                    });
                                    action2.setCallback(this, function(response) {
                                        var state = response.getState();
                                        if (state === "SUCCESS") {
                                            var storeResponse = response.getReturnValue();
                                            console.log('thisss');
                                            if(storeResponse){
                                                console.log('thisss 1');
                                                helper.goToSetTrattativa(component, event, helper,eventFields, periodDalDate, periodAlDate);
                                            } else {
                                                console.log('thisss 2');
                                               errorMessage = 'La Sede Invio MO/NC/EX deve essere Grossista ';
                                               component.set('v.stringErrorMessage',errorMessage);
                                            }


                                        } else if (state === "INCOMPLETE") {
                                             console.log('INCOMPLETE!');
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
                                            component.set('v.stringErrorMessage',errorMessage);
                                             console.log('ERROR!');
                                        }
                                    });
                                    $A.enqueueAction(action2);

                                } else {
                                     console.log('non ho la sede invio mo');
                                     helper.goToSetTrattativa(component, event, helper,eventFields, periodDalDate, periodAlDate);
                                }

                             }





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
			/*} else {
				helper.goToSetTrattativa(component, event, helper,eventFields, periodoDalStringValue, meseDalStringValue, periodoAlStringValue, meseAlStringValue, periodDalDate, periodAlDate);
			}*/



		}

		//eventFields["RecordtypeId"] = component.get('v.recordTypeBozza');

		/*
		var trattativa = component.get('v.trattativa');
		trattativa.Tipo_Trattativa__c =component.get('v.tipoTrattativa');
		trattativa.Modalita_Recupero__c = component.get('v.modalitaRecupero');
		trattativa.Motivo_Spesa__c =  component.get('v.motivoSpesa');
		trattativa.Canale__c = component.get('v.canale');
		trattativa.RecordTypeId =component.get('v.recordTypeBozza');
		trattativa.Famiglia_Articolo__c =eventFields["Famiglia_Articolo__c"];
		trattativa.Descrizione__c =eventFields["Descrizione__c"];
		trattativa.Cliente__c =eventFields["Cliente__c"];
		trattativa.Anno_Dal__c =eventFields["Anno_Dal__c"];
		trattativa.Mese_Dal__c =eventFields["Mese_Dal__c"];
		trattativa.Anno_Al__c =eventFields["Anno_Al__c"];
		trattativa.Mese_Al__c =eventFields["Mese_Al__c"];
		trattativa.Periodo_Dal__c =eventFields["Periodo_Dal__c"];
		trattativa.Periodo_Al__c =eventFields["Periodo_Al__c"];
		trattativa.GG_Punto_Vendita__c =eventFields["GG_Punto_Vendita__c"];
		trattativa.Sede_Invio_MO_NC__c =eventFields["Sede_Invio_MO_NC__c"];
		trattativa.CampaignId__c =eventFields["CampaignId__c"];
		trattativa.Sconto_Merce__c =eventFields["Sconto_Merce__c"];
		trattativa.Valida_Sedi__c =eventFields["Valida_Sedi__c"];
		trattativa.Applica_a_PrezzoNetto__c =eventFields["Applica_a_PrezzoNetto__c"];
		helper.goToSalvaTrattativa(component, event, helper,trattativa);*/

   },
   handleSuccess: function(component, event, helper) {
	var newTrattativa = event.getParams().response;
    var navService = component.find("navService");

    var pageReference = {
        type: 'standard__recordPage',
        attributes: {
            "recordId": newTrattativa.id,
            "objectApiName": "Trattativa__c",
            "actionName": "view"
        }
    }
    event.preventDefault();
    navService.navigate(pageReference);



	// 	var fields = event.getParams().response;

	  	//console.log('molto bene ' + fields.Id);
  },
  handleError: function(component, event) {


	//alert('Error Here' +event);
	console.log(event);
	var errors = event.getParams();
	console.log("Error Response", JSON.stringify(errors));

//	alert(errors[0].detail)
	component.set('v.stringErrorMessage',JSON.stringify(errors));
	//stringErrorMessage = stringErrorMessage.substring(0, stringErrorMessage.length - 1)
}, closeAction: function(component, event) {
	var originAttribute = component.get('v.originAttribute');
    if(originAttribute=='newButton'){
        var url = window.location.href;
		   var value = url.substr(0,url.lastIndexOf('/') + 1);
		   window.history.back();
		   return false;
    } else {
        $A.get("e.force:closeQuickAction").fire();
    }

},

hideSpinner : function (component, event, helper) {
	component.set('v.loaded', true);
},
// automatically call when the component is waiting for a response to a server request.
showSpinner : function (component, event, helper) {
	component.set('v.loaded', false);
},

    retriveObbligatorietaGG: function (component, event, helper) {
        helper.goToRetriveObbligatorietaGG(component, event, helper);
        helper.setSedeInvio(component, event, helper);//BICSWITCHON
    },
    goToSedeInvio : function (component, event, helper) {
        helper.goToRetriveObbligatorietaGG(component, event, helper);
        helper.setSedeInvio(component, event, helper);//BICSWITCHON
        var tipoTrattativa = component.get('v.tipoTrattativa');//BICSWITCHON
        var modRecupero = component.get('v.modalitaRecupero');//BICSWITCHON
        console.log('Modrecup ' + modRecupero);//BICSWITCHON
        if((tipoTrattativa=='01' || tipoTrattativa =='02' || tipoTrattativa == '05' || tipoTrattativa == '06') && (modRecupero == 'MR01') ){//BICSWITCHON
            component.find('cumulare').set('v.value',true);//BICSWITCHON
        }else{
            component.find('cumulare').set('v.value',false);//BICSWITCHON
        }
    },

})