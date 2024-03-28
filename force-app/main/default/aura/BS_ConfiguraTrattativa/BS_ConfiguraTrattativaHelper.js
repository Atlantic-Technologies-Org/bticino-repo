({
	responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableConfTrat"]');

		$A.util.addClass(responsiveTableBS, 'slds-table');
		$A.util.addClass(responsiveTableBS, 'slds-table_bordered');
		$A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
		$A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
		$A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
		$A.util.addClass(responsiveTableBS, 'slds-wrap');


		var isMobile = $A.get("$Browser.isPhone");
		//console.log('isMobile ' +isMobile);
		if(!isMobile){
			var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

			for (var i = 0; i < dynamicTruncates.length; i++) {
			  $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
			}
		}
	}, popolaPicklist : function(component, event, helper){

		var isVD = component.get('v.isVD');
		var ttAndMrList  = component.get('v.ttAndMrList');
		var ttList  = component.get('v.ttList');
		var mrList  = component.get('v.mrList');
		var isPNView  = component.get('v.isPNView');
		var atLeast1NegArt  = component.get('v.atLeast1NegArt');
        var opty = component.get('v.opty');
		var tipiTrattativeMap = [];
		var modalitaRecuperoMap = [];
		console.log('MIRKO::ttList:: ' +JSON.stringify(ttList));
		console.log('MIRKO::opty.RecordTypeDevName__c:: ' +opty.RecordTypeDevName__c);

	//	console.log('isVD ' + isVD + ' ' + JSON.stringify(tipiTrattativeMap));


			/*if(isVD){
				for(var key in ttList){
					if(Object.values(ttList[key])=='12'){
						tipiTrattativeMap.push({key:Object.keys(ttList[key]), value:Object.values(ttList[key])});
						component.set('v.tipoTrattativa', '12');
					}
				}
				component.set('v.tipiTrattativaMap', tipiTrattativeMap);
				this.ricaricaModalitaRecupero(component, event, helper);
			} else {*/

				if(isPNView){
console.log('MIRKO:: if isPNView true:: ');
                    tipiTrattativeMap.push({value:'noVal',key:'--Seleziona--'});


                    for(var key in ttList){
                        console.log('test tt '+Object.values(ttList[key]));
                        //console.log('debug pn' + JSON.stringify(Object.values(ttList[key])));
                        if(Object.values(ttList[key])=='10' || Object.values(ttList[key])=='11' || Object.values(ttList[key])=='06' || Object.values(ttList[key])=='12' ){

                          //  console.log('popola pick PN');
                            //var isSelected = Object.values(ttList[key])=='10'?true:false;
                        //console.log('isSelected ' + isSelected);

                            if( (opty.RecordTypeDevName__c != 'Promo' && opty.RecordTypeDevName__c != 'Vendita_al_banco') ||
                               ((opty.RecordTypeDevName__c == 'Promo' || opty.RecordTypeDevName__c =='Vendita_al_banco') &&  (Object.values(ttList[key])=='06' || Object.values(ttList[key]) == '08' || Object.values(ttList[key]) == '11') ) ){//BICSWITCHON POC4
                                var mapTrat = {key:Object.keys(ttList[key]), value:Object.values(ttList[key])};
                                if(!tipiTrattativeMap.includes(mapTrat)){
                                     tipiTrattativeMap.push(mapTrat);
                                }
                            }

                        }
                    }


                    console.log('test 01 ' + JSON.stringify(tipiTrattativeMap));
                    component.set('v.tipiTrattativaMap', tipiTrattativeMap);
                    modalitaRecuperoMap.push({value:'noVal',key:'--Seleziona--'});
                    component.set('v.modalitaRecuperoMap',modalitaRecuperoMap);
                } else {
console.log('MIRKO:: if isPNView false:: ');
                    tipiTrattativeMap.push({value:'noVal',key:'--Seleziona--'});
                    for(var key in ttList){
                        console.log('MIRKO:: for ttlist :: '+ key);
                        //console.log(JSON.stringify(Object.keys(ttList[key])));
                        if(Object.values(ttList[key])!='12' || (Object.values(ttList[key])=='12' && isVD )  ){
                            console.log('MIRKO:: Object.values(ttList[key]) :: '+ Object.values(ttList[key]));
                            if( (opty.RecordTypeDevName__c != 'Promo' && opty.RecordTypeDevName__c != 'Vendita_al_banco') ||
                                ((opty.RecordTypeDevName__c == 'Promo' || opty.RecordTypeDevName__c =='Vendita_al_banco') &&  (Object.values(ttList[key])=='06' || Object.values(ttList[key]) == '11' || Object.values(ttList[key]) == '08') ) ){//BICSWITCHON POC4
                                    console.log('MIRKO:: entro nell IF per valorizzare la mappa key:: '+ Object.keys(ttList[key]));
                                    console.log('MIRKO:: entro nell IF per valorizzare la mappa value:: '+ Object.values(ttList[key]));
                                    tipiTrattativeMap.push({key:Object.keys(ttList[key]), value:Object.values(ttList[key])});
                            }
                        }
                    }
                    console.log('test 02 ' + JSON.stringify(tipiTrattativeMap));
                    component.set('v.tipiTrattativaMap', tipiTrattativeMap);
                    modalitaRecuperoMap.push({value:'noVal',key:'--Seleziona--'});
                    component.set('v.modalitaRecuperoMap',modalitaRecuperoMap);
                }
                var opty = component.get('v.opty');

                helper.ricaricaModalitaRecupero(component, event, helper);

			//}

		//console.log('picklist dipendenti ' + JSON.stringify(ttAndMrList));
		//console.log('picklist tt ' + JSON.stringify(ttList));
		//console.log('picklist mr ' + JSON.stringify(mrList));

	},


	ricaricaModalitaRecupero: function(component, event, helper) {
		var ttAndMrList = component.get('v.ttAndMrList');


		//var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');
		var selectedTipoTrattativa = '';
		//console.log(JSON.stringify(selectedTipoTrattativa));
		var opty = component.get('v.opty');

        selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');

		//console.log(JSON.strinigfy(ttAndMrList.get(selectedTipoTrattativa)));
		//component.set('v.modalitaRecuperoMap',ttAndMrList.get(selectedTipoTrattativa));
		var modalitaRecuperoMapSelect = [];
		var modalitaRecuperoMap = [];
		for(var ind in ttAndMrList){
			if(selectedTipoTrattativa==Object.values(ttAndMrList[ind].tipoTrattativa)){

				//console.log('1 '+Object.keys(ttAndMrList[ind].tipoTrattativa));
				//console.log('2 '+Object.values(ttAndMrList[ind].tipoTrattativa));


				modalitaRecuperoMap = ttAndMrList[ind].modalitaRecupero;

				//console.log(JSON.stringify(modalitaRecuperoMap));
				for(var key in modalitaRecuperoMap){

					//console.log('modalitaRecuperoMap ' + modalitaRecuperoMap[key]);
					//console.log('modalitaRecuperoMap key ' + key);


					for (var i = 0; i < Object.keys(modalitaRecuperoMap[key]).length; i++) {
						var modalitaRecuperoMapSingle = {};

						var myKey =  Object.keys(modalitaRecuperoMap[key])[i];
						var myValue =  Object.values(modalitaRecuperoMap[key])[i];
                        console.log('testiamo mod rec ' +myKey );
                        console.log('testiamo mod rec ' +myValue );
                        console.log('testiamo mod rec ' +opty.RecordTypeDevName__c );

                        if(opty.RecordTypeDevName__c != 'Vendita_al_banco' || (opty.RecordTypeDevName__c == 'Vendita_al_banco' && myValue != 'MR03')){


                            modalitaRecuperoMapSingle.key = Object.keys(modalitaRecuperoMap[key])[i];
                            modalitaRecuperoMapSingle.value = Object.values(modalitaRecuperoMap[key])[i];

                            modalitaRecuperoMapSelect.push(modalitaRecuperoMapSingle);
                            if(i==0){
                                component.set('v.modalitaRecupero',myValue);
                            }
						}
						//console.log(myKey + ' ' + myValue);
					  //text += "The number is " + i + "<br>";
					}
				}
			}

		}
		component.set('v.modalitaRecuperoMap',modalitaRecuperoMapSelect);
		//console.log('picklist dipendenti ' + JSON.stringify(component.get('v.ttAndMrList')));
	},
	verificaTT: function(component, event, helper) {
		var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');
		if(selectedTipoTrattativa=='08'){
			component.set('v.is08',true);
			//component.set('v.selectedAccountFromConf',null);
		} else if(selectedTipoTrattativa=='12'){
			component.set('v.is12',true);
			component.set('v.selectedAccountFromConf',null);
		} else {
			component.set('v.is08',false);
			component.set('v.is12',false);
		}

	}
})