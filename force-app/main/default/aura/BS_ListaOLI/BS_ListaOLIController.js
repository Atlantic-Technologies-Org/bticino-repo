({
    changeKit : function  (component, event, helper) {
        var valueRow = event.target.value;
        var compEvent = component.getEvent("ChangeNumberKitNegoziazione");
        var optyKIT = component.get('v.opty.PromoKitTemplateTO__c');

        if(optyKIT && (valueRow=='' || valueRow== null || valueRow=='undefined' || valueRow=='0'|| valueRow==0 || valueRow<0)){
           component.set('v.messageKit', 'Kit è un campo obbligatorio deve essere maggiore o uguale a 1');
           compEvent.setParams({"disableSave" : true });
        }
        else{
            component.set('v.messageKit', '');
            compEvent.setParams({"disableSave" : false });
        }
        compEvent.fire();


    },

      // automatically call when the component is done waiting for a response to a server request.
    hideSpinner : function (component, event, helper) {
        component.set('v.loaded', true);
    },
 // automatically call when the component is waiting for a response to a server request.
    showSpinner : function (component, event, helper) {
        component.set('v.loaded', false);
    },

    formattedDecimal: function (component, event, helper) {
        var valueRow = event.target.value;
        var idRow = event.target.id;
        //console.log('valuerow ' + valueRow + ' idRow ' + idRow);
        helper.formatHelper(component, valueRow, idRow);
    },
	doInit : function(component, event, helper) {
		component.set('v.errorMessage','');
		var recordId = component.get('v.recordId');
        var action01 = component.get('c.retrieveOpportunity');
        action01.setParams({'recordId' : recordId});
        action01.setCallback(this, function(response01) {
            var state01 = response01.getState();
            if (state01 === "SUCCESS") {
                var storeResponse01 = response01.getReturnValue();
                var storeNumKit = storeResponse01.QtaKitTemplateTO__c;
                var optyKIT = storeResponse01.PromoKitTemplateTO__c;
                if(optyKIT && (storeNumKit == '' || storeNumKit == null || storeNumKit == 'undefined' || storeNumKit == '0'|| storeNumKit == 0 || storeNumKit < 0)){
                    component.set('v.messageKit', 'Kit è un campo obbligatorio deve essere maggiore o uguale a 1');
                }
            }
            else{
                component.set('v.messageKit', '');
            }
        });
        $A.enqueueAction(action01);







/*

		if(kitOnOpty != null){
		    console.log('###MIRKO::DENTRO::');
		    component.set('v.defaultKit',kitOnOpty);
		    console.log('###MIRKO::DENTRO::defaultKit::'+component.get('v.defaultKit'));
		}
*/

		var preventiviSelezionatiList = component.get('v.preventiviSelezionatiList');
		console.log('preventivi '+JSON.stringify(preventiviSelezionatiList) );

		var righeCanvassList = component.get('v.righeCanvassList');
		component.set('v.errorMessage','');
		component.set('v.loaded',false);

		//console.log('BS_ListaOLIController, doInit - Preventivi selezionati: ' + JSON.stringify(preventiviSelezionatiList));
		//console.log('BS_ListaOLIController, doInit - Righe Canvass ' + JSON.stringify(righeCanvassList));
		if(preventiviSelezionatiList.length>0){
		    var action = component.get('c.countOLI');
            		action.setParams({
            			'preventiviList' : preventiviSelezionatiList
            		});
             		action.setCallback(this, function(response) {
            			var state = response.getState();
            			if (state === "SUCCESS") {
            				var storeResponse = response.getReturnValue();
            				var countRighePreventivo = storeResponse[0];
            				var limiteCount = storeResponse[1];
            				console.log('BS_ListaOLIController, doInit action countOLI - countRighePreventivo : ' + countRighePreventivo + ' limiteCount ' + limiteCount);
            				if(countRighePreventivo>0){

            					var isFutureAction = false;
            					if(limiteCount==0 || countRighePreventivo>limiteCount){
            						isFutureAction = true;
            					}



            					var creAction = component.get('c.oliCreation');
            					creAction.setParams({
            						'preventiviList'   : preventiviSelezionatiList,
            						'righeCanvassList' : righeCanvassList,
            						'isFutureAction'   : isFutureAction,
            						'optyId'		   : recordId,
            						'isWS'             : false //BICSWITCHON
            					});
            					creAction.setCallback(this, function(response) {
            						var state = response.getState();
            						if (state === "SUCCESS") {
            							var storeResponse = response.getReturnValue();
            							if(storeResponse!=null){
            								if(storeResponse.length==0){
            									//alert(storeResponse.length);
            									component.set('v.startedSync',true);
            								}

                                            var mapOliList = component.get('v.mapOliList');//BICSWITCHON

            								for(var ind in storeResponse){
            									//console.log('pn ' + storeResponse[ind].PrezzoNetto__c);
            									storeResponse[ind].isDisabled = !storeResponse[ind].PrezzoNetto__c;
            									//BICSWITCHON
            									storeResponse[ind].Canale_di_Vendita__c = storeResponse[ind].Canale_di_Vendita__c==undefined || storeResponse[ind].Canale_di_Vendita__c==null ? 'GG':storeResponse[ind].Canale_di_Vendita__c;
                                                mapOliList[storeResponse[ind].Id] = storeResponse[ind].Canale_di_Vendita__c;//BICSWITCHON

            								}
                                            console.log('test 0000');
                                            component.set('v.mapOliList',mapOliList);//BICSWITCHON

                                            storeResponse.sort((a, b) => (a.Product2.Name > b.Product2.Name) ? 1 : -1);//BICSWITCHON
            								component.set('v.oliList',storeResponse);
            								console.log('creAction storeResponse ' + JSON.stringify(storeResponse));
                                            component.set('v.loaded',true);

            							} else {
            								component.set('v.errorVd',true);
                                            component.set('v.loaded',true);
            							}
                                        console.log('testiamo opty passed');
                                        var opty = component.get('v.opty');
                                        console.log('testiamo opty passed ' + JSON.stringify(opty));
                                        if(opty!= null && opty != undefined){
                                            console.log('testiamo opty passed');
                                            component.set('v.optyPassed',true);
                                        }

            						} else if (state === "INCOMPLETE") {
                                        component.set('v.loaded',true); 
            							// do something
            						} else if (state === "ERROR") {

            							let errors = response.getError();
            							let message = 'Unknown error'; // Default error message
            							// Retrieve the error message sent by the server
            							if(errors && Array.isArray(errors) && errors.length > 0)
            								message = errors[0].message;

            							component.set('v.errorMessage',message)
            							//$A.get("e.force:closeQuickAction").fire();
            							// 'error', 'warning', 'success', or 'info'.
            							//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
            							console.error(message);
                                        component.set('v.loaded',true);

            						}
            					});
            					$A.enqueueAction(creAction);
            				} else {
                                 component.set('v.loaded',true);
                                 console.log('testiamo opty passed');
                                 var opty = component.get('v.opty');
                                 console.log('testiamo opty passed ' + JSON.stringify(opty));
                                 if(opty!= null && opty != undefined){
                                     console.log('testiamo opty passed');
                                     component.set('v.optyPassed',true);
                                 }
                            }

            			} else if (state === "INCOMPLETE") {
                            component.set('v.loaded',true);
            				// do something
            			} else if (state === "ERROR") {
            				let errors = response.getError();
            				let message = 'Unknown error'; // Default error message
            				// Retrieve the error message sent by the server
            				if(errors && Array.isArray(errors) && errors.length > 0)
            					message = errors[0].message;

            				component.set('v.errorMessage',message)
            				//$A.get("e.force:closeQuickAction").fire();
            				// 'error', 'warning', 'success', or 'info'.
            				//helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
            				console.error(message);
                            component.set('v.loaded',true);
            			}

            		});
            		$A.enqueueAction(action);
        } else {
            component.set('v.loaded',true);
        }

        helper.helperOptyChange(component,event,helper);
	},

	checkBoxEvent : function(component,event,helper){

 	   var selectedRows = [], checkboxes = component.find("checkboxPN");
 	   if(!checkboxes) {   // Find returns zero values when there's no items
 		   checkboxes = [];
 	   } else if(!checkboxes.length) { // Find returns a normal object with one item
 		   checkboxes = [checkboxes];
 	   }
 	   checkboxes
 	   .filter(checkbox => checkbox.get("v.value"))    // Get only checked boxes
 	   .forEach(checkbox => selectedRows.push(checkbox.get("v.name")));   // And get the labels
 	   //component.set("v.selectedCities", selected);    // Set to display
	   if(checkboxes[0].get("v.value")){
		   //alert(JSON.stringify(checkboxes[0].get("v.name")));
		   selectedDocList.push(checkboxes[0].get("v.name"));
	   } else {
		   selectedDocList.splice(selectedDocList.indexOf(checkboxes[0].get("v.name")),1);
	   }

 	   //console.log('selectedPreventiviList ' + JSON.stringify(selectedPreventiviList));
 	   component.set('v.selectedPreventiviList',selectedPreventiviList);
    },

	overRender : function(component,event,helper){
 	   helper.responsiveCSSBS(component, event, helper);
    },
	deleteRow: function(component, event, helper) {
		var idRow = event.target.id;
		let mapOliCanali = component.get('v.mapOliCanali');//BICSWITCHON BICSWT-981
        delete mapOliCanali[idRow];//BICSWITCHON BICSWT-981
        console.log(' mapOliCanali ' + JSON.stringify(mapOliCanali));//BICSWITCHON BICSWT-981
        component.set('v.mapOliCanali', mapOliCanali);//BICSWITCHON BICSWT-981
        var showMessageSave = false;//BICSWITCHON BICSWT-981
        if(JSON.stringify(mapOliCanali) != '{}'){//BICSWITCHON BICSWT-981
            showMessageSave = true;
        }
        component.set('v.showMessageSave',showMessageSave);//BICSWITCHON BICSWT-981
		//console.log('cancella ' + idRow);
		var newOLIList = component.get('v.newOLIList');
		//var countNewOli = component.get('v.newOLIcount');
		var listAfterDeleteNew = [];
		for(var ind in newOLIList){
			if(newOLIList[ind].Id!=idRow){
				listAfterDeleteNew.push(newOLIList[ind]);
			}
		}
		//console.log('lista cancellata NEW ' + JSON.stringify(listAfterDeleteNew));
		component.set('v.newOLIList',listAfterDeleteNew);

		var oliList = component.get('v.oliList');
		//var countNewOli = component.get('v.newOLIcount');
		var listAfterDelete = [];
		for(var ind in oliList){
			if(oliList[ind].Id!=idRow){
				listAfterDelete.push(oliList[ind]);
			}
		}
		//console.log('lista cancellata ' + JSON.stringify(listAfterDelete));
		component.set('v.oliList',listAfterDelete);
		helper.deleteOli(component, event, helper, idRow);

		//component.set('v.countNewOli',countNewOli-1);
    },

		handleComponentEvent : function(component, event, helper) {

	    // get the selected Account record from the COMPONETN event

		var selectedProductGetFromEvent = event.getParam("productByEvent");
		var selectedCampaignGetFromEvent = event.getParam("campaignByEvent");
		var typeOfObject = event.getParam("typeOfObject");

		//console.log('after event ' + typeOfObject + ' product ' + JSON.stringify(selectedProductGetFromEvent));
		if(typeOfObject=='Product')
			component.set("v.selectedProduct" , selectedProductGetFromEvent);

		if(typeOfObject=='Campaign')
			component.set("v.selectedCampaign" , selectedCampaignGetFromEvent);

    },
    handleOliChange : function(component, event, helper) {
        //BICSWITCHON aggiungere HW
        var listOli = component.get('v.oliList');
        if(listOli.length>0){

            var canale =listOli[0].Opportunity.Abilitazione_Canale__c;
            console.log('canale ' + canale);
            helper.setMapCanali(component,event,helper,canale);

        }




    },
    //BICSWITCHON
    resetSconti : function(component, event, helper){
        var oliList = component.get('v.oliList');
        var mapOliList = component.get('v.mapOliList');
        let mapOliCanali = component.get('v.mapOliCanali');//BICSWITCHON BICSWT-981
        let showMessageSave = false;//BICSWITCHON BICSWT-981

        console.log('controllo mapOliCanali ' + JSON.stringify(mapOliCanali) );
        console.log('controllo mapOliCanali ' + JSON.stringify(mapOliList) );
        for(let ind in oliList){
            var id = oliList[ind].Id;
            var oliOfMap = mapOliList[id];
            console.log('controllo id ' + id );


            if(oliOfMap!=null){
                if(oliList[ind].Canale_di_Vendita__c != oliOfMap){
                    oliOfMap = oliList[ind].Canale_di_Vendita__c;
                    if(!isNaN(oliList[ind].Sconto_base_default__c) ){
                        oliList[ind].ScontoBase__c = oliList[ind].Sconto_base_default__c;
                    }
                    if(!isNaN(oliList[ind].Sconto_finale_default__c)){
                        oliList[ind].ScontoFinale__c = oliList[ind].Sconto_finale_default__c;
                    }
                    mapOliList[oliList[ind].Id] = oliOfMap;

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
        component.set('v.oliList',oliList);
        component.set('v.mapOliCanali',mapOliCanali);//BICSWITCHON BICSWT-981

    },

    goToHandleOptyChange: function(component, event, helper) {

        helper.helperOptyChange(component,event,helper);
    },
    closeModal:function(component,event,helper){
           var cmpTarget = component.find('Modalbox');
           var cmpBack = component.find('Modalbackdrop');
           $A.util.removeClass(cmpBack,'slds-backdrop--open');
           $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
       },
   openmodal: function(component,event,helper) {
       var cmpTarget = component.find('Modalbox');
       var cmpBack = component.find('Modalbackdrop');
       $A.util.addClass(cmpTarget, 'slds-fade-in-open');
       $A.util.addClass(cmpBack, 'slds-backdrop--open');
   }


})