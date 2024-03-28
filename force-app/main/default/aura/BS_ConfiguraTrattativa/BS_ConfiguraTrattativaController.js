({
	overRender : function(component,event,helper){
 	   helper.responsiveCSSBS(component, event, helper);

    },
	doInit : function(component, event, helper) {
		//console.log('sd');
		var opty = component.get('v.opty');
		if(opty.RecordTypeDevName__c == 'Vendita_al_banco' && opty.Z_GGRiferimento__c != null ){
		    component.set('v.ggId',opty.Z_GGRiferimento__c);
        }else{
		    component.set('v.selectedAccountFromConf',null);
        }
		helper.popolaPicklist(component, event, helper);

		//console.log('selectedAccountFromConf ' + component.get('v.selectedAccountFromConf'));

	},
	changePicklit: function(component, event, helper) {

	      var righeAll = component.get('v.righeList');
	     //console.log('righe ' + JSON.stringify(righeAll));
		helper.popolaPicklist(component, event, helper);
	},
	configuraRow : function(component, event, helper) {
		var selectedRigheList = component.get('v.selectedRigheList');
		var righeList = component.get('v.righeList');
		var isPNView = component.get('v.isPNView');
		var selectedAccount = component.get('v.selectedAccountFromConf');
		var selectedCampaign = component.get('v.selectedCampaignFromConf');//BICSWITCHON POC4 Promozione
		var ggId = component.get('v.ggId');//BICSWITCHON POC4 Promozione
		var scontoBase = component.get('v.scontoBase');
		var margineGG = component.get('v.margineGG');
		var tipoTrattativa = component.get('v.tipoTrattativa');
		var modalitaRecupero = component.get('v.modalitaRecupero');
		var modalitaRecuperoMap = component.get('v.modalitaRecuperoMap');

		console.log('selectedAccount ' +JSON.stringify(selectedAccount) + ' scontoBase ' + scontoBase +' tipoTrattativa ' + tipoTrattativa + ' modalitaRecupero ' + modalitaRecupero);
        console.log('righeList ' +JSON.stringify(righeList));
        console.log('selectedRigheList ' +JSON.stringify(selectedRigheList));
        console.log('tipoTrattativa ' +tipoTrattativa);
        console.log('isPNView ' +isPNView);


		var newArrayRighe =  [];
		var isValid = false;
		var totalListName = '';
		for(var k in righeList){
			for(var x in selectedRigheList){
			    //console.log('selectedRigheList[x] ' +JSON.stringify(selectedRigheList[x]) + ' righeList[k] ' + righeList[k] +' selectedRigheList[x].isPN ' + selectedRigheList[x].isPN + ' isPNView ' + isPNView + ' selectedRigheList[x].isNegArt ' + selectedRigheList[x].isNegArt);
				var listOfValidTrattative = [];
				if(selectedRigheList[x]===righeList[k] && ((selectedRigheList[x].isPN == isPNView && !selectedRigheList[x].isNegArt) || (isPNView && !selectedRigheList[x].isPN && selectedRigheList[x].isNegArt))){
					//if(tipoTrattativa!='noVal'){
						var isNotValidItem = true;
						if(tipoTrattativa=='noVal'){
						   isValid = true;
                           isNotValidItem = false;
                        } else {
                            for(var ind in righeList[k].tipiTrattativaMap){
                               // console.log('_'+selectedRigheList[x].tipiTrattativaMap[ind].value+'_ / _'+tipoTrattativa);
                                if(tipoTrattativa!='noVal' && righeList[k].tipiTrattativaMap[ind].value==tipoTrattativa){
                                    isValid = true;
                                    isNotValidItem = false;
                                    break;
                                }
                            }
                        }


                        if(isNotValidItem){
                            totalListName+=righeList[k].prodottoName+', ';
                        }

                        if(totalListName==''){
                            if(scontoBase!=null)
                                righeList[k].scontoBase = scontoBase;

                            if(margineGG!=null && righeList[k].tipoTrattativa!='12')
                                righeList[k].margineGG = margineGG;

                               if(tipoTrattativa!='noVal'){
                                   righeList[k].tipoTrattativa = tipoTrattativa;
                                   righeList[k].modalitaRecupero = modalitaRecupero;
                               }

                            if(selectedAccount!=null ){
                                righeList[k].ggId = selectedAccount.Id;
                                console.log('test ' + JSON.stringify(selectedCampaign));
                                if(selectedCampaign!=null){//BICSWITCHON POC4 Promozione
                                    console.log('test 4');
                                    righeList[k].promozioneId = selectedCampaign.Id;
                                }

                            }
                            if(selectedCampaign!=null && ggId != null && ggId != undefined && ggId!= ''){//BICSWITCHON POC4 Promozione
                                console.log('test 4');
                                righeList[k].promozioneId = selectedCampaign.Id;
                            }
                        }


					//}
					//console.log('riga modificata ' + JSON.stringify(righeList[k]));
				}
			}
			if(totalListName==''){
				newArrayRighe.push(righeList[k]);
			}
		}

        console.log('MIRKO::newArrayRighe:: ' +JSON.stringify(newArrayRighe));
		if(totalListName==''){
			console.log('mie righe ' + JSON.stringify(newArrayRighe));
			//component.get('v.selectedRigheList');
			component.set('v.righeList',newArrayRighe);
		} else {
			var toastEvent = $A.get("e.force:showToast");
		    toastEvent.setParams({
		        "title": "Configurazione non applicata!",
				'type':'warning',
		        "message": 'Tipo trattativa non valido per ' + totalListName.substring(0, totalListName.length - 2)+'. Deselezionare e riprovare.'
		    });
		    toastEvent.fire();
		}
	},
	ricaricaModalitaRecupero: function(component, event, helper) {
		helper.verificaTT(component, event, helper);
		helper.ricaricaModalitaRecupero(component, event, helper);
	},

    //BICSWITCHON POC 4 rimozione promozione
	resetCampaign : function(component, event, helper) {
        var gg = component.get('v.selectedAccountFromConf');

        if(gg==null){
            component.set('v.selectedCampaignFromConf',null);
        }
    }

})