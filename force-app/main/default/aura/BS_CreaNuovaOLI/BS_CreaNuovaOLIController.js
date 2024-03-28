({
	doInit : function(component, event, helper) {

		var recordId = component.get('v.recordId');
		var countNewOli = component.get('v.newOLIcount');
		var newOLIList = component.get('v.newOLIList');
		var mapOliList = component.get('v.mapOliList');//BICSWITCHON
		console.log('debugERROR  countNewOli ' + countNewOli + ' newOLIList.length ' + newOLIList.length + ' newOLIList ' + JSON.stringify(newOLIList));
		/*if(countNewOli>newOLIList.length){//BICSWITCHON POC4 Ricerca gerarchica
			var singleOli = {'sobjectType':'OpportunityLineItem', 'OpportunityId':recordId, 'fakeId':'1', 'CreatoDaWizard__c':false, 'Quantity' : 1, 'Canale_di_Vendita__c':'GG'};
			newOLIList.push(singleOli);
			component.set('v.newOLIList',newOLIList);

			mapOliList[singleOli.fakeId] = singleOli.Canale_di_Vendita__c;//BICSWITCHON
            component.set('v.mapOliList',mapOliList);//BICSWITCHON


			console.log('aggiungo riga');
		}*/
		if(countNewOli>newOLIList.length){//BICSWITCHON POC4 Ricerca gerarchica
            for(var i = newOLIList.length; countNewOli > i; i++){
                console.log('count i  ' + i );
                var singleOli = {'sobjectType':'OpportunityLineItem', 'OpportunityId':recordId, 'fakeId': i+1 , 'CreatoDaWizard__c':false, 'Quantity' : 1, 'Canale_di_Vendita__c':'GG'};
                newOLIList.push(singleOli);

                console.log('debugERROR newOLIList  ' + JSON.stringify(newOLIList));

                console.log('debugERROR mapOliList  ' + JSON.stringify(mapOliList));

                mapOliList[singleOli.fakeId] = singleOli.Canale_di_Vendita__c;//BICSWITCHON

                console.log('aggiungo riga');
            }
            component.set('v.newOLIList',newOLIList);
            component.set('v.mapOliList',mapOliList);//BICSWITCHON
        }
        console.log('testiamo opty passed');
        var opty = component.get('v.opty');
        if(opty!= null && opty != undefined){
            component.set('v.optyPassed',true);
        }
	},
	formattedDecimal: function (component, event, helper) {
        var valueRow = event.target.value;
        var idRow = event.target.id;
        console.log('valuerow ' + valueRow + ' idRow ' + idRow);
        helper.formatHelper(component, valueRow, idRow);
    },
	addRow: function(component, event, helper) {
		var recordId = component.get('v.recordId');
		var countNewOli = component.get('v.newOLIcount'); 
		var newOLIList = component.get('v.newOLIList');
        var mapOliList = component.get('v.mapOliList');//BICSWITCHON

		console.log('countNewOli ' + countNewOli + ' newOLIList.length ' + newOLIList.length + ' newOLIList ' + JSON.stringify(newOLIList));
		/*if(countNewOli>newOLIList.length){//BICSWITCHON POC4 Ricerca gerarchica
			//addRowInOLI = newOLIList;
			var singleOli = {'sobjectType':'OpportunityLineItem', 'OpportunityId':recordId, 'fakeId':countNewOli, 'CreatoDaWizard__c':false, 'Quantity' : 1};
			newOLIList.push(singleOli);
			mapOliList[singleOli.fakeId] = singleOli.Canale_di_Vendita__c;//BICSWITCHON
		}
		console.log('after add ' + JSON.stringify(newOLIList));
		component.set('v.newOLIList',newOLIList);
		component.set('v.mapOliList',mapOliList);//BICSWITCHON
*/
        if(countNewOli>newOLIList.length){//BICSWITCHON POC4 Ricerca gerarchica
		    for(var i = newOLIList.length; countNewOli > i; i++){
		        console.log('count i  ' + i );
                var singleOli = {'sobjectType':'OpportunityLineItem', 'OpportunityId':recordId, 'fakeId': i+1 , 'CreatoDaWizard__c':false, 'Quantity' : 1, 'Canale_di_Vendita__c':'GG'};
                newOLIList.push(singleOli);


                mapOliList[singleOli.fakeId] = singleOli.Canale_di_Vendita__c;//BICSWITCHON



                console.log('aggiungo riga');
            }
            component.set('v.newOLIList',newOLIList);
            component.set('v.mapOliList',mapOliList);//BICSWITCHON
        }
	},
	deleteRow: function(component, event, helper) {
		var idRow = event.target.id;
		let mapOliCanali = component.get('v.mapOliCanali');//BICSWITCHON BICSWT-981
		delete mapOliCanali[idRow];
		component.set('v.mapOliCanali',mapOliCanali);//BICSWITCHON BICSWT-981
		var showMessageSave = false;
		if(JSON.stringify(mapOliCanali) != '{}'){
            showMessageSave = true;
        }
        component.set('v.showMessageSave',showMessageSave);//BICSWITCHON BICSWT-981
		console.log('cancella ' + idRow);
		var newOLIList = component.get('v.newOLIList');
		var mapOliList = component.get('v.mapOliList');//BICSWITCHON
		var countNewOli = component.get('v.newOLIcount');
		var listAfterDelete = [];
		for(var ind in newOLIList){
			if(newOLIList[ind].fakeId!=idRow){
				listAfterDelete.push(newOLIList[ind]);
				mapOliList[newOLIList[ind].fakeId] = newOLIList[ind].Canale_di_Vendita__c;//BICSWITCHON
			}
		}



		console.log('lista cancellata ' + JSON.stringify(listAfterDelete));

		component.set('v.newOLIList',listAfterDelete);
		component.set('v.mapOliList',mapOliList);//BICSWITCHON
		component.set('v.newOLIcount',countNewOli-1);

	},
	handleComponentEvent : function(component, event, helper) {

    // get the selected Account record from the COMPONETN event

	var selectedProductGetFromEvent = event.getParam("productByEvent");
	var selectedCampaignGetFromEvent = event.getParam("campaignByEvent");
	var typeOfObject = event.getParam("typeOfObject");

	console.log('after event ' + typeOfObject + ' product ' + JSON.stringify(selectedProductGetFromEvent));
	if(typeOfObject=='Product')
		component.set("v.selectedProduct" , selectedProductGetFromEvent);

	if(typeOfObject=='Campaign')
		component.set("v.selectedCampaign" , selectedCampaignGetFromEvent);


	},

	goToPopolaScontoBase: function(component, event, helper) {

		var newOLIList = component.get('v.newOLIList');
		console.log('newOLIList xx ' + JSON.stringify(newOLIList));

		var product = component.get('v.selectedProduct');
		var opty = component.get('v.opty');

		console.log('area ' + opty.Area__c);
		console.log('product ' + product.Id);

		var action = component.get("c.popolaScontoBase");
		action.setParams({"product": product,"opty":opty});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if(state === "SUCCESS") {
			    var listaSconti = response.getReturnValue();
				var scontoBase = listaSconti[0]==-100?null:listaSconti[0];

				console.log('success');
				console.log('scontoBase per ' + product.Name  + ' opty.RecordTypeName__c  ' + opty.RecordTypeDevName__c + ' retrun '  +JSON.stringify(listaSconti));



				var newOLIList = component.get('v.newOLIList');
				var mapOliList = component.get('v.mapOliList');//BICSWITCHON
				for(var ind in newOLIList){

					if(newOLIList[ind].Product2Id== product.Id && !newOLIList[ind].CreatoDaWizard__c){

						newOLIList[ind].ScontoBase__c = scontoBase;
						newOLIList[ind].Sconto_base_default__c = scontoBase;
						if(opty.RecordTypeDevName__c=='Lavoro'){
						    var scontoFidelizzazione = listaSconti[1];
						    newOLIList[ind].ScontoFidelizzazione__c = scontoFidelizzazione;
                        }
					}
					mapOliList[newOLIList[ind].fakeId] = newOLIList[ind].Canale_di_Vendita__c;//BICSWITCHON
				}
				component.set('v.newOLIList',newOLIList);
                component.set('v.mapOliList',mapOliList);

			} else if (state === "ERROR"){
				var errors = response.getError();
				if(errors) {
					if (errors[0] && errors[0].message) {
						alert(errors[0].message);

					}
				} else {
					 alert('Si è verificato un errore sconosciuto. Contatta l\'amministratore di sistema');

				}
			}
		});
		$A.enqueueAction(action);
	},
	//BICSWITCHON aggiungere HW
    handleOliChange : function(component, event, helper) {

        var opty = component.get('v.opty');
        var canale =opty.Abilitazione_Canale__c;
        console.log('canale ' + canale);
        helper.setMapCanali(component,event,helper,canale);

    },

    //BICSWITCHON
    resetSconti : function(component, event, helper){
        var oliList = component.get('v.newOLIList');
        var mapOliList = component.get('v.mapOliList');
        let mapOliCanali = component.get('v.mapOliCanali');//BICSWITCHON BICSWT-981
        let showMessageSave = false;//BICSWITCHON BICSWT-981

        for(var ind in oliList){
            var id = oliList[ind].fakeId;
            var oliOfMap = mapOliList[id];
            let mapOliCanali = component.get('v.mapOliCanali');//BICSWITCHON BICSWT-981
            let showMessageSave = false;//BICSWITCHON BICSWT-981

            if(oliOfMap!=null){
                if(oliList[ind].Canale_di_Vendita__c != oliOfMap){
                    oliOfMap = oliList[ind].Canale_di_Vendita__c;
                    if(!isNaN(oliList[ind].Sconto_base_default__c) ){
                        oliList[ind].ScontoBase__c = oliList[ind].Sconto_base_default__c;
                    }
                    mapOliList[id] = oliOfMap;

                    //BICSWITCHON BICSWT-981
                    let canaleOfMap = mapOliCanali[id];
                    console.log('canale temp ' + canaleOfMap);
                    console.log('canale temp ' + id);
                    if(oliList[ind].Canale_di_Vendita__c != 'GG'){
                        if(canaleOfMap != null && canaleOfMap != undefined){
                            if(oliList[ind].Canale_di_Vendita__c != canaleOfMap){
                                mapOliCanali[id] = oliList[ind].Canale_di_Vendita__c;
                                showMessageSave = true;
                            }
                        }else{
                            mapOliCanali[id] = oliList[ind].Canale_di_Vendita__c;
                            showMessageSave = true;
                        }
                    }else {
                        if(canaleOfMap != null && canaleOfMap != undefined){
                            delete mapOliCanali[id];
                        }
                    }//BICSWITCHON BICSWT-981 END
                }
            }


        }
        console.log('controllo mapOliCanali 2 ' + JSON.stringify(mapOliCanali) );
        if(JSON.stringify(mapOliCanali) != '{}'){
            showMessageSave = true;
        }
        component.set('v.showMessageSave',showMessageSave);//BICSWITCHON BICSWT-981
        component.set('v.mapOliList',mapOliList);
        component.set('v.newOLIList',oliList);
        component.set('v.mapOliCanali',mapOliCanali);//BICSWITCHON BICSWT-981

    },
    //BICSWITCHON BICSWT-981
    resetMap : function(component, event, helper){
        var executeCalcolaSalva = false;
        executeCalcolaSalva = component.get('v.executeCalcolaSalva');
        let mapOliCanali = component.get('v.mapOliCanali');//BICSWITCHON BICSWT-981
        if(executeCalcolaSalva){
            component.set('v.mapOliCanali',new Map());//BICSWITCHON BICSWT-981
            component.set('v.executeCalcolaSalva',false);//BICSWITCHON BICSWT-981
        }
    },
    //BICSWITCHON segnalazioni
    setOptyPassed : function(component, event, helper){
        console.log('testiamo opty passed');
        var opty = component.get('v.opty');
        console.log('testiamo opty passed ' + JSON.stringify(opty));
        if(opty!= null && opty != undefined){
            console.log('testiamo opty passed');
            component.set('v.optyPassed',true);
        }
    }
})