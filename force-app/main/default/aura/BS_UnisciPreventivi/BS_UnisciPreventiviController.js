({
    disableSave: function(component, evt, helper) {
        var disableSave = evt.getParam("disableSave");
        var bPromo = component.get('v.promoKitTemplateTO');

        if(disableSave && bPromo){
            component.set('v.disableSave',true);
        }
        else{
            component.set('v.disableSave',false);
        }
    },
	doInit: function(component, evt, helper) {
        helper.loadAll(component, evt, helper);
		helper.goToRetrieveReportLink(component, evt, helper);
		helper.visualizeButton(component, evt, helper);

        console.log('testiamo se funziona');
		var vfOrigin = "https://" + component.get("v.vfHost");
		console.log('testiamo se funziona 1');
        window.addEventListener("message", $A.getCallback(function(event) {
            console.log('testiamo se funziona 2');
            if (event.origin !== vfOrigin) {
                // Not the expected origin: Reject the message!
                return;
            }
            // Handle the message
            console.log('tes ' +event.data);
        }), false);
	},

   goNext: function(component, evt, helper) {
	   component.set('v.notValid',false);
	   component.set('v.componentMessage','');
	   component.set('v.viewComponent',component.get('v.viewComponent')+1); 
	   console.log('viewComponent ' + component.get('v.viewComponent'));
	   if(component.get('v.viewComponent')==1){
		 component.set('v.titleCard','Seleziona Preventivi');
	 } else if(component.get('v.viewComponent')==2){

		 component.set('v.loaded',false);
		 if(component.get('v.righeCanvassList').length>0){
			 component.set('v.titleCard','Configura Canvass');
		 } else {
			 component.set('v.titleCard','Configura Righe Negoziazione');
		 }

	 }
  },

  goToReport: function(component, evt, helper) {
	  var urlReport = component.get('v.reportURL');

	  window.open(urlReport, '_blank', 'toolbar=0,location=0,menubar=0');
	  /*var urlEvent = $A.get("e.force:navigateToURL");
	     urlEvent.setParams({
	       "url": urlReport
	     });
	     urlEvent.fire();*/

  },

  goToPDF: function(component, evt, helper) {
  	  var urlPdf = $A.get('$Resource.pdfStrutturaProdotti');
        window.open(urlPdf, '_blank', 'toolbar=0,location=0,menubar=0');
    },

  changeStepComponent: function(component, evt, helper) {
	 if(component.get('v.viewComponent')==2){
		  if(component.get('v.righeCanvassList').length==0){
			  //alert(component.get('v.righeCanvassList'));
 			 component.set('v.viewComponent',3);
 		 }
	  }
  },

  goBack: function(component, evt, helper) {
	  component.set('v.notValid',false);
	  component.set('v.componentMessage','');
	  component.set('v.viewComponent',component.get('v.viewComponent')-1);
	  if(component.get('v.viewComponent')==1){
		  component.set('v.titleCard','Seleziona Preventivi');
	  } else if(component.get('v.viewComponent')==2){
		  if(component.get('v.righeCanvassList').length>0){
 			 component.set('v.titleCard','Configura Canvass');
 		 } else {
 			 component.set('v.titleCard','Configura Righe Negoziazione');
 		 }
	  }
 	},

	 goToAddRiga: function(component, evt, helper) {
		 var countOLI = component.get('v.newOLIcount');
		console.log('goToAddRiga ' + countOLI)
 		component.set('v.newOLIcount',countOLI+1);
 		console.log('goToAddRiga ' + component.get('v.newOLIcount'));
	 },

	 salvaOLI: function(component, evt, helper) { //BICSWITCHON vendita al banco, spostata function nell'helper

	     helper.salvaOLI(component, evt, helper, false);
	     /*
	     component.set('v.mapOliCanali',new Map());//BICSWITCHON BICSWT-981
	     component.set('v.executeCalcolaSalva',true);//BICSWITCHON BICSWT-981
		 component.set('v.loaded',false);
		 component.set('v.errorMessage','')
		 component.set('v.notValid',false);
		 component.set('v.componentMessage','');
		 var validFields = helper.verifyRequiredFields(component, evt, helper, true);
		 var oliList = component.get('v.oliList');
		 var opty = component.get('v.opty');

 		//console.log('calcola oliList! ' + JSON.stringify(oliList));
 		var newOLIList = component.get('v.newOLIList');
 		//console.log('calcola newOLIList! ' + JSON.stringify(newOLIList));

 		var totalList = oliList.concat(newOLIList);
		 console.log(' salvaoli calcola righe! ' + JSON.stringify(oliList));
         var atLeastProdNotActive =  helper.verifyActiveProducts(component, evt, helper, totalList);


         if(atLeastProdNotActive){
            component.set('v.loaded',true);
            component.set('v.errorMessage','Sono presenti dei prodotti non attivi. Escluderli o rieffettuare una nuova negoziazione');
         } else {
             if(validFields){
                 var creAction = component.get('c.calculateOli');
                creAction.setParams({
                    'oliList'   : totalList,
                    'opty'		: opty
                });


                creAction.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var oliWrapper = response.getReturnValue();

                        console.log('oliWrapper ' + JSON.stringify(oliWrapper));

                        var oliListFromWrapper = [];
                        for(var ind in oliWrapper){
                            //console.log('oli from wrapper ' + JSON.stringify(oliWrapper[ind].wrOli));
                            oliListFromWrapper.push(oliWrapper[ind].wrOli);
                        }

                        var oliListSaved = [];
                        var oliListNotSaved = [];
                        var countRows = 1;
                        for(var i in oliListFromWrapper){
                            for(var x in oliWrapper){
                                if(oliListFromWrapper[i]===oliWrapper[x].wrOli){



                                    oliListFromWrapper[i].NettoIQ__c = oliWrapper[x].wrNettoIQ;
                                    oliListFromWrapper[i].ScontoExtra__c = oliWrapper[x].wrScontoExtra;
                                    oliListFromWrapper[i].Recupero__c = oliWrapper[x].wrRecupero;
                                    //BICSWITCHON POC3 fidelizzazione START
                                    if(opty.RecordTypeName__c=='Lavoro'){
                                        var fidelizzazioneNull = 'ScontoFidelizzazione__c' in oliWrapper[x].wrOli ? false : true;
                                        if(fidelizzazioneNull){
                                            oliListFromWrapper[i].ScontoFidelizzazione__c = null;
                                        }
                                    }
                                    //BICSWITCHON POC3 fidelizzazione END

                                    console.log('my oli id ' + oliListFromWrapper[i].Id);
                                    if(oliListFromWrapper[i].Id!=undefined){
                                        oliListSaved.push(oliListFromWrapper[i]);
                                    } else {
                                        oliListFromWrapper[i].fakeId = countRows;
                                        oliListNotSaved.push(oliListFromWrapper[i]);
                                        countRows++;
                                    }

                                }
                            }
                        }

                        for(var ind in oliListSaved){
                            for(var y in oliList){
                                if(oliListSaved[ind].Id==oliList[y].Id){
                                    oliListSaved[ind].isDisabled = oliList[y].isDisabled;
                                }
                            }
                            //BICSWITCHON
                            oliListSaved[ind].Canale_di_Vendita__c = oliListSaved[ind].Canale_di_Vendita__c==null || oliListSaved[ind].Canale_di_Vendita__c==undefined || oliListSaved[ind].Canale_di_Vendita__c=='' ?'GG': oliListSaved[ind].Canale_di_Vendita__c;

                        }

                        for(var ind in oliListNotSaved){
                            for(var y in oliList){
                                if(oliListNotSaved[ind].Id==oliList[y].Id){
                                    oliListNotSaved[ind].isDisabled = oliList[y].isDisabled;
                                }
                            }
                            //BICSWITCHON
                            oliListNotSaved[ind].Canale_di_Vendita__c = oliListNotSaved[ind].Canale_di_Vendita__c==null || oliListNotSaved[ind].Canale_di_Vendita__c==undefined || oliListNotSaved[ind].Canale_di_Vendita__c=='' ?'GG': oliListNotSaved[ind].Canale_di_Vendita__c;

                        }

                        oliListSaved.sort((a, b) => (a.Product2.Name > b.Product2.Name) ? 1 : -1);//BICSWITCHON
                        var mapOliList = component.get('v.mapOliList');//BICSWITCHON
                        for(var ind in oliListSaved){//BICSWITCHON
                            mapOliList[oliListSaved[ind].Id] = oliListSaved[ind].Canale_di_Vendita__c;//BICSWITCHON
                        }
                        for(var ind in oliListNotSaved){//BICSWITCHON
                            mapOliList[oliListNotSaved[ind].Id] = oliListNotSaved[ind].Canale_di_Vendita__c;//BICSWITCHON
                        }
                        console.log('test 0000');
                        component.set('v.mapOliList',mapOliList);//BICSWITCHON

                        component.set('v.showMessageSave',false);//BICSWITCHON
                        component.set('v.oliList',oliListSaved);
                        component.set('v.newOLIList',oliListNotSaved);

                        component.set('v.notValid',false);
                        component.set('v.componentMessage','');
                        component.set('v.errorMessage','');
                        var isNotValidIq = helper.verifyIq(component, evt, helper, true);

                        if(!isNotValidIq){
                            var newOLIList = component.get('v.newOLIList');
                            console.log('oli già salvate ' + JSON.stringify(oliList));

                            //BICSWITCHON aggiungere HW
                            oliList = [];
                            oliList = component.get('v.oliList');

                            newOLIList.forEach(function(v){ delete v.fakeId });

                            var totalList = [];

                            for(var x in oliList){
                                totalList.push(oliList[x]);
                            }



                            for(var y in newOLIList){
                                totalList.push(newOLIList[y]);
                            }


                            var creAction = component.get('c.upsertOli');
                            creAction.setParams({
                                'oliToUpsert'   : totalList,
                                'opty' 			: opty
                            });


                            creAction.setCallback(this, function(response) {
                                var state = response.getState();
                                if (state === "SUCCESS") {
                                    var storeResponse = response.getReturnValue();
                                    if(storeResponse.length==0){
                                        //alert(storeResponse.length);
                                        component.set('v.startedSync',true);
                                    }

                                    var mapOliList = component.get('v.mapOliList');//BICSWITCHON
                                    for(var ind in storeResponse){
                                        console.log('pn ' + storeResponse[ind].PrezzoNetto__c);
                                        storeResponse[ind].isDisabled = !storeResponse[ind].PrezzoNetto__c;
                                        //BICSWITCHON
                                        storeResponse[ind].Canale_di_Vendita__c = storeResponse[ind].Canale_di_Vendita__c==null || storeResponse[ind].Canale_di_Vendita__c==undefined || storeResponse[ind].Canale_di_Vendita__c=='' ?'GG': storeResponse[ind].Canale_di_Vendita__c;
                                        mapOliList[storeResponse[ind].Id] = storeResponse[ind].Canale_di_Vendita__c;//BICSWITCHON
                                    }

                                    storeResponse.sort((a, b) => (a.Product2.Name > b.Product2.Name) ? 1 : -1);//BICSWITCHON
                                    component.set('v.oliList',storeResponse);
                                    //console.log('test 0000');
                                    component.set('v.mapOliList',mapOliList);

                                    component.set('v.showMessageSave',false);//BICSWITCHON

                                    var newOLIListDelete = [];
                                    component.set('v.newOLIList',newOLIListDelete);
                                    component.set('v.newOLIcount',0);
                                    $A.get('e.force:refreshView').fire();
                                    //console.log('creAction storeResponse ' + JSON.stringify(storeResponse));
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

                                    //alert(message);
                                    //$A.get("e.force:closeQuickAction").fire();
                                    // 'error', 'warning', 'success', or 'info'.
                                    //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
                                    component.set('v.errorMessage',message)
                                    console.error(message);
                                    component.set('v.loaded',true);
                                }
                            });
                            $A.enqueueAction(creAction);
                        } else {
                            component.set('v.loaded',true);
                        }

                    } else if (state === "INCOMPLETE") {
                        // do something
                    } else if (state === "ERROR") {
                        let errors = response.getError();
                        let message = 'Unknown error'; // Default error message
                        // Retrieve the error message sent by the server
                        if(errors && Array.isArray(errors) && errors.length > 0)
                            message = errors[0].message;

                        //alert(message);
                        //$A.get("e.force:closeQuickAction").fire();
                        // 'error', 'warning', 'success', or 'info'.
                        component.set('v.errorMessage',message)
                        //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
                        console.error(message);
                    }
                });
                $A.enqueueAction(creAction);
            } else {
                component.set('v.loaded',true);
            }
         }
         if(component.get('v.errorMessage')!=''){
             component.set('v.componentMessage','');
         }*/

	}, salvaOLIandGoToTrattativa : function(component, evt, helper) { //BICSWITCHON vendita al banco, salvo oli e genero trattativa
	    helper.salvaOLI(component, evt, helper, true);
	},


	goToCalcolaRighe: function(component, evt, helper) {
	    component.set('v.mapOliCanali',new Map());//BICSWITCHON BICSWT-981
	    component.set('v.executeCalcolaSalva',true);//BICSWITCHON BICSWT-981
	    component.set('v.showMessageSave',false);
		component.set('v.loaded',false);
		component.set('v.notValid',false);
		component.set('v.componentMessage','');
		component.set('v.errorMessage','')
		var validFields = helper.verifyRequiredFields(component, evt, helper, false);
		var oliList = component.get('v.oliList');
		var opty = component.get('v.opty');
		//console.log('calcola oliList! ' + JSON.stringify(oliList));
		var newOLIList = component.get('v.newOLIList');
		//console.log('calcola newOLIList! ' + JSON.stringify(newOLIList));
		var totalList = oliList.concat(newOLIList);

        console.log('SLantini calcola newOLIList! ' + JSON.stringify(newOLIList));
        console.log('calcola oliList! ' + JSON.stringify(totalList));
        var atLeastProdNotActive =  helper.verifyActiveProducts(component, evt, helper, totalList);

		//totalList.push.apply(totalList, newOLIList);
		//console.log('calcola calcola righe! ' + JSON.stringify(totalList));
		//validFields = false;
		//alert('validFields ' + validFields);
		if(atLeastProdNotActive){
		    component.set('v.loaded',true);
		    component.set('v.errorMessage','Sono presenti dei prodotti non attivi. Escluderli o rieffettuare una nuova negoziazione');
        } else {
            if(validFields){
                var creAction = component.get('c.calculateOli');
                creAction.setParams({
                    'oliList'   : totalList,
                    'opty'		: opty,
                    'JSONoliList' : JSON.stringify(totalList) 
                });


                creAction.setCallback(this, function(response) {
                    var state = response.getState();
                    if (state === "SUCCESS") {
                        var oliWrapper = response.getReturnValue();

                        //console.log('oliWrapper ' + JSON.stringify(oliWrapper));

                        var oliListFromWrapper = [];
                        for(var ind in oliWrapper){
                            //console.log('oli from wrapper ' + JSON.stringify(oliWrapper[ind].wrOli));
                            if(JSON.stringify(oliWrapper[ind].wrOli.Sconto_base_default__c)==undefined ||JSON.stringify(oliWrapper[ind].wrOli.Sconto_base_default__c)==null){//BICSWITCHON
                                oliWrapper[ind].wrOli.Sconto_base_default__c=null;//BICSWITCHON
                            }
                            oliListFromWrapper.push(oliWrapper[ind].wrOli);
                        }

                        var totalRecuperoOliSaved = 0;
                        var totalNettoIQOliSaved = 0;
                        var totalVendutoOliSaved = 0;//BICSWITCHON POC4

                        var totalRecuperoOliNotSaved = 0;
                        var totalNettoIQOliNotSaved = 0;
                        var totalVendutoOliNotSaved = 0;//BICSWITCHON POC4

                        var oliListSaved = [];
                        var oliListNotSaved = [];
                        var countRows = 1;
                        for(var i in oliListFromWrapper){
                            for(var x in oliWrapper){
                                if(oliListFromWrapper[i]===oliWrapper[x].wrOli){
                                    oliListFromWrapper[i].NettoIQ__c = oliWrapper[x].wrNettoIQ;
                                    console.log('SLantini::TestFormattazione::'+oliListFromWrapper[i].NettoIQ__c);
                                    console.log('SLantini::TestFormattazione::'+oliWrapper[x].wrNettoIQ);
                                    oliListFromWrapper[i].ScontoExtra__c = oliWrapper[x].wrScontoExtra;
                                    oliListFromWrapper[i].ScontoFinale__c = oliWrapper[x].wrScontoFinale;
                                    oliListFromWrapper[i].Recupero__c = oliWrapper[x].wrRecupero;
                                    //console.log('my oli id ' + oliListFromWrapper[i].Id);

                                    if(oliListFromWrapper[i].Id!=undefined){
                                        totalRecuperoOliSaved += oliWrapper[x].wrRecupero;
                                        totalNettoIQOliSaved += oliWrapper[x].wrNettoIQ;
                                        totalVendutoOliSaved += oliWrapper[x].wrOli.ValoreVenduto__c!= undefined && oliWrapper[x].wrOli.ValoreVenduto__c != null ? oliWrapper[x].wrOli.ValoreVenduto__c : 0;////BICSWITCHON POC4
                                        //BICSWT-1189 18/10/2021 commentato
                                        //if(oliListFromWrapper[i].OliType__c=='QMC' && oliListFromWrapper[i].CreatoDaWizard__c){
                                        //    totalNettoIQOliSaved += oliListFromWrapper[i].TotaleTrasformazione__c;
                                        //}
                                        oliListSaved.push(oliListFromWrapper[i]);
                                    } else {
                                        totalRecuperoOliNotSaved += oliWrapper[x].wrRecupero;
                                        totalNettoIQOliNotSaved += oliWrapper[x].wrNettoIQ;
                                        totalVendutoOliNotSaved += oliWrapper[x].wrOli.ValoreVenduto__c!= undefined && oliWrapper[x].wrOli.ValoreVenduto__c != null ? oliWrapper[x].wrOli.ValoreVenduto__c : 0;//BICSWITCHON POC4

                                        oliListFromWrapper[i].fakeId = countRows;
                                        //BICSWT-1189 18/10/2021 commentato
                                        //if(oliListFromWrapper[i].OliType__c=='QMC' && oliListFromWrapper[i].CreatoDaWizard__c){
                                        //    totalNettoIQOliNotSaved += oliListFromWrapper[i].TotaleTrasformazione__c;
                                        //}
                                        oliListNotSaved.push(oliListFromWrapper[i]);
                                        countRows++;
                                    }

                                }
                            }
                        }



                        for(var ind in oliListSaved){
                            for(var y in oliList){
                                if(oliListSaved[ind].Id==oliList[y].Id){
                                    oliListSaved[ind].isDisabled = oliList[y].isDisabled;
                                }
                            }
                        }

                        for(var ind in oliListNotSaved){
                            for(var y in oliList){
                                if(oliListNotSaved[ind].Id==oliList[y].Id){
                                    oliListNotSaved[ind].isDisabled = oliList[y].isDisabled;
                                }
                            }
                        }



                        oliListSaved.sort((a, b) => (a.Product2.Name > b.Product2.Name) ? 1 : -1);//BICSWITCHON
                        component.set('v.oliList',oliListSaved);
                        component.set('v.newOLIList',oliListNotSaved);


                        var totalRecupero = totalRecuperoOliSaved + totalRecuperoOliNotSaved;
                        var totalNettoIQ = totalNettoIQOliSaved + totalNettoIQOliNotSaved;
                        var totalVenduto = totalVendutoOliSaved + totalVendutoOliNotSaved;//BICSWITCHON POC4

                        //console.log('this netto controller');
                        component.set('v.nettoTotal',totalNettoIQ);
                        component.set('v.recuperoTotal',totalRecupero);
                        component.set('v.vendutoTotal',totalVenduto);//BICSWITCHON POC4

                        component.set('v.notValid',false);
                        component.set('v.componentMessage','');
                        component.set('v.errorMessage','')
                        var isValidIq = helper.verifyIq(component, evt, helper, false);
                        //console.log('after ' + JSON.stringify(oliListFromWrapper));

                        component.set('v.loaded',true);
                        //$A.get("e.force:closeQuickAction").fire();
                        //$A.get('e.force:refreshView').fire();



                    } else if (state === "INCOMPLETE") {
                        component.set('v.loaded',true);
                        // do something
                    } else if (state === "ERROR") {
                        let errors = response.getError();
                        let message = 'Unknown error'; // Default error message
                        // Retrieve the error message sent by the server
                        if(errors && Array.isArray(errors) && errors.length > 0)
                            message = errors[0].message;

                        //alert(message);
                        //$A.get("e.force:closeQuickAction").fire();
                        // 'error', 'warning', 'success', or 'info'.
                        component.set('v.errorMessage',message)
                        //helper.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
                        console.error(message);
                        component.set('v.loaded',true);
                    }
                });
                $A.enqueueAction(creAction);
            } else {
                component.set('v.loaded',true);
            }
        }

        if(component.get('v.errorMessage')!=''){
            component.set('v.componentMessage','');
        }
	},

      // automatically call when the component is done waiting for a response to a server request.
    hideSpinner : function (component, event, helper) {
        component.set('v.loaded', true);
    },
 // automatically call when the component is waiting for a response to a server request.
    showSpinner : function (component, event, helper) {
        component.set('v.loaded', false);
    },
    showHideSpinner: function (component, event, helper) {
        component.set('v.loaded', !component.get('v.loaded'));
    },
    goToComponentPrev: function (component, event, helper) {
		component.set('v.notValid',false);
		component.set('v.componentMessage','');
         component.set('v.oliList',[]);
         //console.log('test 0000');
         component.set('v.mapOliList',new Map());//BICSWITCHON
        component.set('v.mapOliCanali',new Map());//BICSWITCHON BICSWT-981
        component.set('v.executeCalcolaSalva',true);//BICSWITCHON BICSWT-981

        component.set('v.showMessageSave',false);//BICSWITCHON
        component.set('v.whatComponent','prevComponent');
        component.set('v.viewComponent',1);
		component.set('v.titleCard','Seleziona preventivi');
    },

	changeViewComponent: function (component, event, helper) {
		helper.goToComponentOliHelper(component, event, helper);

		var countOLI = component.get('v.newOLIcount');
		//console.log('changeViewComponent ' + countOLI)
		component.set('v.newOLIcount',countOLI+1);
		console.log('changeViewComponent ' + component.get('v.newOLIcount'));
	},

     calcolaTotali: function (component, event, helper) {
    	 console.log('ricalcolo totali');
         helper.calcolaTotaliHelper(component, event, helper);
         helper.checkTrattative(component, event, helper);
     },

	goToComponentOli: function (component, event, helper) {
		helper.goToComponentOliHelper(component, event, helper);
    },

    //BICSWITCHON BICSWT-981
    resetMessageSave: function (component, event, helper) {
        var showMessage = false;
        showMessage = component.get('v.showMessageSave');
        //console.log('testiamo ' + showMessage);
        if(showMessage){
            component.set('v.componentMessage','');
        }
    },
    //BICSWITCHON POC4 Ricerca gerarchica
   closeRicercaGerarchica:function(component,event,helper){
       var cmpTarget = component.find('Modalbox');
       var cmpBack = component.find('Modalbackdrop');
       $A.util.removeClass(cmpBack,'slds-backdrop--open');
       $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
   },
   //BICSWITCHON POC4 Ricerca gerarchica
   openRicercaGerarchica: function(component,event,helper) {
       var cmpTarget = component.find('Modalbox');
       var cmpBack = component.find('Modalbackdrop');
       $A.util.addClass(cmpTarget, 'slds-fade-in-open');
       $A.util.addClass(cmpBack, 'slds-backdrop--open');
   },
   //BICSWITCHON POC4 Ricerca gerarchica
   addNewProduct: function(component,event,helper){
       var cmpTarget = component.find('Modalbox');
       var cmpBack = component.find('Modalbackdrop');
       $A.util.removeClass(cmpBack,'slds-backdrop--open');
       $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
       var countNewOli = component.get('v.newOLIcount');
       var idNewOli = component.get('v.idNewOli');
       var countOLI = component.get('v.newOLIcount');
       component.set('v.newOLIcount',countOLI+idNewOli.length);
       var newCountOli = component.get('v.newOLIcount');
       var newOLIList = component.get('v.newOLIList');


       var newOLIList = component.get('v.newOLIList');
       console.log('newOLIList xx ' + JSON.stringify(newOLIList));

       var opty = component.get('v.opty');

       var action = component.get("c.popolaScontoBaseGerarchia");
       action.setParams({"idsProducts": idNewOli,"opty":opty});
       action.setCallback(this, function(response) {
           var state = response.getState();
           if(state === "SUCCESS") {
               var mappaSconti = response.getReturnValue();
               var mapCreaOliList  = component.get('v.mapCreaOliList');
               var count = 0;
               var listOli = [];
               for(var ind in newOLIList){


                   if(ind>countNewOli-1){
                       console.log('test prod ');
                       var scontoBase = mappaSconti[idNewOli[count]][0]==-100?null:mappaSconti[idNewOli[count]][0];
                       newOLIList[ind].Product2Id = idNewOli[count];
                       newOLIList[ind].isDisabled = true;
                       if(newOLIList[ind].Product2Id== idNewOli[count] && !newOLIList[ind].CreatoDaWizard__c){
                            newOLIList[ind].ScontoBase__c = scontoBase;
                            newOLIList[ind].Sconto_base_default__c = scontoBase;
                            if(opty.RecordTypeDevName__c=='Lavoro'){
                                var scontoFidelizzazione = mappaSconti[idNewOli[count]][1];
                                newOLIList[ind].ScontoFidelizzazione__c = scontoFidelizzazione;
                            }
                       }
                       mapCreaOliList[newOLIList[ind].fakeId] = newOLIList[ind].Canale_di_Vendita__c;//BICSWITCHON

                       count +=1;
                   }
                    console.log('testiamo ' + JSON.stringify(newOLIList[ind]));
                    if(newOLIList[ind].Product2Id != undefined && newOLIList[ind].Product2Id != null && newOLIList[ind].Product2Id != ''){
                        listOli.push(newOLIList[ind]);
                    }
               }
               component.set('v.mapCreaOliList',mapCreaOliList);
               component.set('v.idNewOli',[]);
               component.set('v.newOLIList',listOli);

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

})