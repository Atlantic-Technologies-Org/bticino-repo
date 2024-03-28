({
	responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBS"]');
		//console.log(responsiveTableBS);
		//console.log(JSON.stringify(responsiveTableBS));
		$A.util.addClass(responsiveTableBS, 'slds-table');
		$A.util.addClass(responsiveTableBS, 'slds-table_bordered');
		$A.util.addClass(responsiveTableBS, 'slds-table_fixed-layout');
		$A.util.addClass(responsiveTableBS, 'slds-max-medium-table_stacked-horizontal');
		$A.util.addClass(responsiveTableBS, 'slds-m-vertical_small');
		$A.util.addClass(responsiveTableBS, 'slds-wrap');


		var isMobile = $A.get("$Browser.isPhone");
		console.log('isMobile ' +isMobile);
		if(!isMobile){
			var dynamicTruncates = document.querySelectorAll('[aria-label="dynamicTruncate"]');

			for (var i = 0; i < dynamicTruncates.length; i++) {
			  $A.util.addClass(dynamicTruncates[i], 'slds-truncate');
			}
		}
	},

	goToRetrieveReportLink: function(component, event, helper) {

		var action = component.get('c.retrieveReportLink');
  		action.setCallback(this, function(response) {
  			var state = response.getState();
  			if (state === "SUCCESS") {
  				var storeResponse = response.getReturnValue();

  				component.set('v.reportURL',storeResponse);

  			} else if (state === "INCOMPLETE") {
  				// do something
  			} else if (state === "ERROR") {
  				let errors = response.getError();
  				let message = 'Unknown error'; // Default error message
  				// Retrieve the error message sent by the server
  				if(errors && Array.isArray(errors) && errors.length > 0)
  					message = errors[0].message;

  				//alert(message);
  				$A.get("e.force:closeQuickAction").fire();
  				// 'error', 'warning', 'success', or 'info'.
  				this.showToast(component, event, this, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
  				console.error(message);
  			}
  		});
  		$A.enqueueAction(action);

	},

    showToast : function(component, event, helper, messageTitle, message, type ) {

			var toastEvent = $A.get("e.force:showToast");
			toastEvent.setParams({
				"title": messageTitle,
				"message": message,
				"type" : type
			});
			toastEvent.fire();
	  },

	  verifyIq: function(component, evt, helper, isSaveAction) {

		  var iqValid = true;

		  var oliList = component.get('v.oliList');
		  var newOLIList = component.get('v.newOLIList');
		  var opty = component.get('v.opty');
		  //console.log('verify oliList ' + JSON.stringify(oliList));
		  //console.log('verify newOLIList ' + JSON.stringify(newOLIList));
		  console.log(newOLIList.length);
		  var totalList = oliList;
		  if(newOLIList.length>0){

			  totalList = oliList.concat(newOLIList);
		  }
		  //console.log('my array ' + JSON.stringify(totalList));

		  //console.log('verify totalList ' + JSON.stringify(totalList));
		  for(var ind in totalList){




               // console.log('TotaleTrasformazione__c = ' + totalList[ind].TotaleTrasformazione__c);
               // console.log('NettoIQ__c = ' + totalList[ind].NettoIQ__c);
               // console.log('PrezzoPreventivista__c = ' + totalList[ind].PrezzoPreventivista__c);

                var nettoIQ4Math = (totalList[ind].NettoIQ__c * 100) / 100;
                var prezzoPreventivista4Math = (totalList[ind].PrezzoPreventivista__c * 100) / 100;
                var nettoIQ4MathQMC = ((totalList[ind].NettoIQ__c+totalList[ind].TotaleTrasformazione__c) * 100) / 100;
                var nettoIQ4MathQMCFlat = totalList[ind].NettoIQ__c+totalList[ind].TotaleTrasformazione__c
                var prezzoPreventivista4MathQMC = (totalList[ind].PrezzoPreventivista__c * 100) / 100;

                //console.log('prezzo minimo ' + totalList[ind].PrezzoMinimo__c + ' OLI type ' + totalList[ind].OliType__c);

                /*
                 if(totalList[ind].OliType__c=='QMC'){
                      console.log('QMC calcolo prezzo netto         flat ' + nettoIQ4MathQMCFlat + ' old ' + nettoIQ4MathQMC);
                      console.log('QMC calcolo prezzo preventivista ' + prezzoPreventivista4MathQMC);
                      console.log('QMC totale, netto iq è minore?');
                      console.log(nettoIQ4MathQMC < prezzoPreventivista4MathQMC);
                 } else {
                      console.log('NO QMC calcolo prezzo netto         ' + nettoIQ4Math);
                      console.log('NO QMC calcolo prezzo preventivista ' + prezzoPreventivista4Math);
                      console.log('NO QMC totale, netto iq è minore? ');
                      console.log(nettoIQ4Math < prezzoPreventivista4Math);
                 }
                 */

                if(totalList[ind].PrezzoMinimo__c && (
                    (totalList[ind].OliType__c!='QMC' && nettoIQ4Math < prezzoPreventivista4Math) ||
                    (totalList[ind].OliType__c=='QMC' && nettoIQ4MathQMC < prezzoPreventivista4MathQMC)
                )){
                    var gapNoQMC = prezzoPreventivista4Math-nettoIQ4Math;
                    var gapQMC = prezzoPreventivista4MathQMC-nettoIQ4MathQMC;

                    if((totalList[ind].OliType__c!='QMC' && gapNoQMC>5) || totalList[ind].OliType__c=='QMC' && gapQMC>5 ){
                        iqValid = false;
                        break;
                    }

               }

                /*
			  if(totalList[ind].PrezzoMinimo__c && (
			    (totalList[ind].OliType__c!='QMC' && (Math.round(totalList[ind].NettoIQ__c * 100) / 100)<(Math.round(totalList[ind].PrezzoPreventivista__c * 100) / 100)) ||
			    (totalList[ind].OliType__c=='QMC' && (Math.round((totalList[ind].NettoIQ__c+totalList[ind].TotaleTrasformazione__c) * 100) / 100)<(Math.round(totalList[ind].PrezzoPreventivista__c * 100) / 100)))){

				  iqValid = false;
				  break;
			  }
			  */
		  }
          

		  if(!iqValid){
			  component.set('v.notValid',true);
			  component.set('v.componentMessage','Per gli articoli a prezzo minimo il Netto IQ deve essere maggiore del prezzo preventivista');
			  //returnVale = false;
		  } else {
			   component.set('v.notValid',false);
			  if(isSaveAction){
				  component.set('v.componentMessage','Le modifiche sono state salvate.');
			  } else {
				  component.set('v.componentMessage','Premere \'Salva\' per rendere effettive le modifiche.');
			  }


		}

		return !iqValid;
	  },

	  verifyActiveProducts: function(component, evt, helper, totalList) {
	     var notActiveProds = false;
            for(var ind in totalList){
                console.log('non attivo ' +  totalList[ind].NotActiveProduct__c);

                if(totalList[ind].NotActiveProduct__c!='' && totalList[ind].NotActiveProduct__c!=undefined && totalList[ind].NotActiveProduct__c!='undefined'){
                    notActiveProds = true;
                    break;
                }
                //oliListFromWrapper.push(oliWrapper[ind].wrOli);
            }

            return notActiveProds;
	  },

	  verifyRequiredFields: function(component, evt, helper, isSaveAction) {
			var returnVale = true;
			var iqValid = true;
			var scontiValid = true;
			var scontiValidMax = true;
			var productValid = true;
			var validQuantity = true;
			var oliList = component.get('v.oliList');
			var newOLIList = component.get('v.newOLIList');
			var opty = component.get('v.opty');
			//console.log('verify oliList ' + JSON.stringify(oliList));
			//console.log('verify newOLIList ' + JSON.stringify(newOLIList));
			//console.log(newOLIList.length);
			var totalList = oliList;
			if(newOLIList.length>0){

				totalList = oliList.concat(newOLIList);
			}
			//console.log('my array ' + JSON.stringify(totalList));

			//console.log('verify totalList ' + JSON.stringify(totalList));
			for(var ind in totalList){
				//alert('this ' +totalList[ind].Id + ' ' + totalList[ind].NettoIQ__c);

				if((/*!opty.Vendita_Diretta__c  BICSWITCHON aggiungere HW */ totalList[ind].Canale_di_Vendita__c == 'GG' && (this.isEmpty(totalList[ind].Product2Id) || this.isEmpty(totalList[ind].ScontoBase__c) || this.isEmpty(totalList[ind].ScontoFinale__c) || this.isEmpty(totalList[ind].NettoIQ__c))) || (/*opty.Vendita_Diretta__c  //BICSWITCHON aggiungere HW */ totalList[ind].Canale_di_Vendita__c != 'GG'  && (this.isEmpty(totalList[ind].Product2Id) || this.isEmpty(totalList[ind].Quantity) || this.isEmpty(totalList[ind].NettoIQ__c))) ){
				//console.log(JSON.stringify(totalList[ind]));
					returnVale = false;
					break;
				}
			}


			if(returnVale){
				var productArray = [];
				for(var ind in totalList){
					//console.log('prodotto ' + totalList[ind].Product2Id);
					if(productArray.includes(totalList[ind].Product2Id)){
						productValid = false;
						break;
					} else {
						productArray.push(totalList[ind].Product2Id);
					}
				}
			}

			if(returnVale){
				for(var ind in totalList){
					//alert('prezzo minimo ' + totalList[ind].PrezzoMinimo__c + ' è qmc ' + totalList[ind].OliType__c + ' netto ' + Math.round(totalList[ind].NettoIQ__c * 100) / 100 + ' netto + trasf ' + Math.round((totalList[ind].NettoIQ__c+totalList[ind].TotaleTrasformazione__c) * 100) / 100+ ' prezzo preventivista ' + totalList[ind].PrezzoPreventivista__c );
					if(totalList[ind].PrezzoMinimo__c && ((totalList[ind].OliType__c!='QMC' && (Math.round(totalList[ind].NettoIQ__c * 100) / 100)<totalList[ind].PrezzoPreventivista__c) || (totalList[ind].OliType__c=='QMC' && (Math.round((totalList[ind].NettoIQ__c+totalList[ind].TotaleTrasformazione__c) * 100) / 100)<totalList[ind].PrezzoPreventivista__c))){
                        iqValid = false;
                        break;
                    }
				}
			}

			//console.log('ret val ' + returnVale);
			if(returnVale){
			    var opty = component.get('v.opty');
				for(var ind in totalList){
					//console.log('base ' + totalList[ind].ScontoBase__c + ' finale ' +  totalList[ind].ScontoFinale__c);
					if(totalList[ind].ScontoBase__c > totalList[ind].ScontoFinale__c && (!opty.RecordTypeDevName__c.includes('Promo') || opty.CondizioneFissaCampagna__c!='Sconto Extra') ){
						scontiValid = false;
						break;
					}
				}
			}


			if(returnVale){
				for(var ind in totalList){

					if(totalList[ind].ScontoBase__c > 100 || totalList[ind].ScontoFinale__c > 100){
						scontiValidMax = false;
						break;
					}
				}
			}

			/*if(returnVale){
                for(var ind in totalList){
                    if(totalList[ind].Quantity<1){
                        validQuantity = false;
                        break;
                    }
                }
            }*/


			if(!returnVale){
				component.set('v.notValid',true);
				component.set('v.componentMessage','Articolo/Famiglia, Sconto Base, Sconto Finale e Netto IQ sono campi obbligatori');
			} else {
				if(!scontiValid){
					component.set('v.notValid',true);
					component.set('v.componentMessage','Lo sconto base non può essere maggiore dello sconto finale');
					//returnVale = false;
				} else {

					if(!scontiValidMax){
						component.set('v.notValid',true);
						component.set('v.componentMessage','Il valore massimo degli sconti è \'100\'');
					} else {
					    if(!validQuantity){
					        component.set('v.notValid',true);
                            component.set('v.componentMessage','Quantità è un campo obbligatorio');
                         } else {
                             component.set('v.notValid',false);
                            if(isSaveAction){
                                component.set('v.componentMessage','Le modifiche sono state salvate.');
                            } else {
                                component.set('v.componentMessage','Premere \'Salva\' per rendere effettive le modifiche.');
                            }
                         }

					}

				}
			}
		  //console.log('verifica campi');

		  returnVale = !component.get('v.notValid');

		  return returnVale;
	  },

	  isEmpty: function (field){

		  if(field==0){
			  return false;
		  } else {
			  if(field=='' || field==null || field==undefined){

				 return true;
			 } else {

				  return false;
			 }
		  }


	  },

	  goToComponentOliHelper: function (component, event, helper){
		  component.set('v.notValid',false);
	  	component.set('v.componentMessage','');
	  	component.set('v.titleCard','Gestisci righe Negoziazione');
	     	component.set('v.whatComponent','oliComponent');
	  		if(component.get('v.viewComponent')==3){
	  			this.loadAll(component, event, helper);
	  		} else {
	  		    var oliProductList = component.get('v.oliProductList');//BICSWITCHON
	  		    oliProductList.sort((a, b) => (a.Product2.Name > b.Product2.Name) ? 1 : -1);//BICSWITCHON
                var mapOliList = component.get('v.mapOliList');//BICSWITCHON
                for(var ind in oliProductList){//BICSWITCHON
                    mapOliList[oliProductList[ind].Id] = oliProductList[ind].Canale_di_Vendita__c;//BICSWITCHON
                }
                //console.log('test 0000');
                component.set('v.mapOliList',mapOliList);//BICSWITCHON 


	  			component.set('v.oliList',oliProductList);

	  		}
	  		component.set('v.viewComponent',0);
	  },

	  loadAll : function (component, event, helper){
		  var recordId = component.get('v.recordId');
  		var action = component.get('c.initialOliList');
  		var bDisableChild = false;
  		action.setParams({
  			'recordId' : recordId
  		});
  		action.setCallback(this, function(response) {
  			var state = response.getState();
  			if (state === "SUCCESS") {
                var storeResponse = response.getReturnValue();
               // console.log('test '+JSON.stringify(storeResponse));
                component.set('v.opty',storeResponse);
                var numKit = storeResponse.QtaKitTemplateTO__c;
                if(numKit == '' || numKit == null || numKit == 'undefined' || numKit == '0'|| numKit == 0 || numKit < 0){
                    bDisableChild = true;
                }
                else{
                    bDisableChild = false;
                }
                console.log('###MIRKOINIT::disableSave'+component.get('v.disableSave'));
                var blockButton = false;//BICSWICHON POC3
                blockButton = storeResponse.StageName.includes("Chiusa");//BICSWICHON POC3
                component.set('v.blockButton' , blockButton);//BICSWICHON POC3

                var setGoToSGTrattativa = storeResponse.RecordTypeDevName__c.includes('Vendita_al_banco') || storeResponse.RecordTypeDevName__c.includes('Promo'); //BICSWICHON POC3/4
                component.set('v.goToSGTrattativa' , setGoToSGTrattativa);//BICSWICHON POC3/4

                var famArtTemplateTO =  storeResponse.FamArtTemplateTO__c;
                var promoKitTemplateTO =  storeResponse.PromoKitTemplateTO__c;

                if(!storeResponse.RecordTypeDevName__c.includes('Promo')){
                    famArtTemplateTO = '';
                }

                component.set('v.FamArtTemplateTO',famArtTemplateTO);
                component.set('v.promoKitTemplateTO',promoKitTemplateTO);
                if(bDisableChild && promoKitTemplateTO){
                    component.set('v.disableSave',true);
                }
                else{
                    component.set('v.disableSave',false);
                }

                var showUnisciPreventivi = true;
                if(/*storeResponse.RecordTypeDevName__c.includes('Vendita_al_banco') ||segnalazione id68*/ (storeResponse.RecordTypeDevName__c.includes('Promo') && famArtTemplateTO=='Famiglia') || (storeResponse.RecordTypeDevName__c.includes('Promo') && famArtTemplateTO=='Articolo' && promoKitTemplateTO ) || (storeResponse.RecordTypeDevName__c.includes('Promo') && (famArtTemplateTO=='' || famArtTemplateTO==null))){
                    showUnisciPreventivi = false;
                }

                component.set('v.showUnisciPreventivi',showUnisciPreventivi);



                console.log('Opty loaded: ' + JSON.stringify(storeResponse));
                  if(storeResponse.OpportunityLineItems!=null && storeResponse.OpportunityLineItems.length>0){

                   /* var totalRecupero =0;
                    var totalNettoIQ = 0;



                    for(var ind in storeResponse.OpportunityLineItems){
                        var objOp = storeResponse.OpportunityLineItems[ind];
                        totalRecupero += objOp.Recupero__c;
                        totalNettoIQ += objOp.NettoIQ__c;
                        if(objOp.OliType__c=='QMC' && objOp.CreatoDaWizard__c){
                            totalNettoIQ += objOp.TotaleTrasformazione__c;
                        }
                        objOp.isDisabled = !objOp.PrezzoNetto__c;
                    }


                    console.log('this netto helper');
                    component.set('v.nettoTotal',totalNettoIQ);
                    component.set('v.recuperoTotal',totalRecupero);*/
                    //BICSWITCHON
                    var mapOliList = component.get('v.mapOliList');//BICSWITCHON
                    var qmcNoPrevetivo = false;
                    for(var ind in storeResponse.OpportunityLineItems){

                        storeResponse.OpportunityLineItems[ind].Canale_di_Vendita__c = storeResponse.OpportunityLineItems[ind].Canale_di_Vendita__c==null || storeResponse.OpportunityLineItems[ind].Canale_di_Vendita__c==undefined || storeResponse.OpportunityLineItems[ind].Canale_di_Vendita__c=='' ?'GG': storeResponse.OpportunityLineItems[ind].Canale_di_Vendita__c;
                        mapOliList[storeResponse.OpportunityLineItems[ind].Id] = storeResponse.OpportunityLineItems[ind].Canale_di_Vendita__c;//BICSWITCHON

                        if(!storeResponse.OpportunityLineItems[ind].CreatoDaWizard__c && storeResponse.OpportunityLineItems[ind].Product2.Name.includes('QMC SU COMMESSA')){
                            qmcNoPrevetivo = true;
                        }

                    }


                    component.set('v.qmcNoPreventivo',false);//MRicotta BICSWT-1217
                    if(qmcNoPrevetivo && storeResponse.RecordTypeDevName__c=='Lavoro'){//MRicotta BICSWT-1217
                        component.set('v.qmcNoPreventivo',true);//MRicotta BICSWT-1217
                    }
                    //console.log('mappa oliList ' + JSON.stringify(mapOliList));//BICSWITCHON
                    storeResponse.OpportunityLineItems.sort((a, b) => (a.Product2.Name > b.Product2.Name) ? 1 : -1);//BICSWITCHON


                    component.set('v.oliList',storeResponse.OpportunityLineItems);
                    component.set('v.mapOliList',mapOliList);//BICSWITCHON
                    component.set('v.showMessageSave',false);//BICSWITCHON

                    component.set('v.oliProductList',storeResponse.OpportunityLineItems);
                    this.checkTrattative(component, event, helper);
                    this.calcolaTotaliHelper(component, event, helper);
                    component.set('v.whatComponent','oliComponent');
                    component.set('v.whatComponent','oliComponent');
                    component.set('v.viewComponent',0);
                  component.set('v.titleCard','Gestisci righe Negoziazione');
                  } else {
                  component.set('v.titleCard','Seleziona preventivi');
                    component.set('v.whatComponent','prevComponent');
                    component.set('v.viewComponent',1);
                  } 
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
  				$A.get("e.force:closeQuickAction").fire();
  				// 'error', 'warning', 'success', or 'info'.
  				this.showToast(component, event, this, 'Attenzione!', message+'. Contatta l\'amministartore del sistema', 'error');
  				console.error(message);
				component.set('v.loaded',true);
  			}
  		});
  		$A.enqueueAction(action);
	  },

	  calcolaTotaliHelper:  function (component, event, helper){
	    console.log('ricalcolo totali helper');
        var oliList = component.get('v.oliList');
        var opty = component.get('v.opty');
        console.log('oliList ' + oliList);
        var totalRecupero =0;
        var totalNettoIQ = 0;
        var totalVenduto = 0;//BICSWITCHON POC4
        if(oliList!=null && oliList.length>0){


            var qmcNoPrevetivo = false;//MRicotta	BICSWT-1217
            for(var ind in oliList){
                var objOp = oliList[ind];
                console.log('testiamo wrOli ' + objOp.NettoIQ__c);
                console.log('testiamo wrOli ' + objOp.ValoreVenduto__c);
                totalRecupero += objOp.Recupero__c;
                totalNettoIQ += objOp.NettoIQ__c;
                totalVenduto += objOp.ValoreVenduto__c!=undefined && objOp.ValoreVenduto__c != null ? objOp.ValoreVenduto__c : 0 ;//BICSWITCHON POC4
                //BICSWT-1189 18/10/2021 commentato
                //if(objOp.OliType__c=='QMC' && objOp.CreatoDaWizard__c){
                //    totalNettoIQ += objOp.TotaleTrasformazione__c;
                //}
                objOp.isDisabled = !objOp.PrezzoNetto__c;

                //MRicotta	BICSWT-1217
                if(!oliList[ind].CreatoDaWizard__c && oliList[ind].Product2.Name.includes('QMC SU COMMESSA')){
                    qmcNoPrevetivo = true;
                }
            }

            component.set('v.qmcNoPreventivo',false);//MRicotta BICSWT-1217
            if(qmcNoPrevetivo && opty.RecordTypeDevName__c=='Lavoro'){//MRicotta BICSWT-1217
                component.set('v.qmcNoPreventivo',true);//MRicotta BICSWT-1217
            }

            //console.log('this netto helper');

        }
            component.set('v.nettoTotal',totalNettoIQ);
            component.set('v.recuperoTotal',totalRecupero);
            component.set('v.vendutoTotal',totalVenduto);//BICSWITCHON POC4

    },
    navigateToQuickAction : function(component, event, helper) { //BICSWITCHON vendita al banco, salvo oli e genero trattativa
     console.log('salvaOLI navigateToQuickAction ' );
        var actionAPI = component.find("quickActionAPI");
            var args = { actionName :"Opportunity.GeneraTrattativa" };
            actionAPI.selectAction(args).then(function(result) {
                // Action selected; show data and set field values

            }).catch(function(e) {
                if (e.errors) {
                       console.log('salvaOLI e.errors ' +e.errors );
                        console.log('salvaOLI e.errors ' +JSON.stringify(e.errors ));
                    // If the specified action isn't found on the page,
                    // show an error message in the my component
                }
        });
    },
    salvaOLI: function(component, evt, helper, goToTrattativa) { //BICSWITCHON vendita al banco, spostata function nell'helper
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
                    'opty'		: opty,
                    'JSONoliList' : JSON.stringify(totalList)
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
                                    oliListFromWrapper[i].ScontoFinale__c = oliWrapper[x].wrScontoFinale;//BICSWITCHON POC4
                                    /*BICSWITCHON POC3 fidelizzazione START*/
                                    if(opty.RecordTypeDevName__c=='Lavoro'){
                                        var fidelizzazioneNull = 'ScontoFidelizzazione__c' in oliWrapper[x].wrOli ? false : true;
                                        if(fidelizzazioneNull){
                                            oliListFromWrapper[i].ScontoFidelizzazione__c = null;
                                        }
                                    }
                                    /*BICSWITCHON POC3 fidelizzazione END*/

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
                                    console.log('MIRKO::salvaOLI goToTrattativa ' + goToTrattativa);
                                    if(goToTrattativa){
                                        helper.navigateToQuickAction(component, event, helper);
                                    } else {
                                        var storeResponse = response.getReturnValue();
                                        if(storeResponse.length==0){
                                            //alert(storeResponse.length);
                                            component.set('v.startedSync',true);
                                        }

                                        var mapOliList = component.get('v.mapOliList');//BICSWITCHON
                                        var qmcNoPrevetivo = false;
                                        for(var ind in storeResponse){
                                            console.log('pn ' + storeResponse[ind].PrezzoNetto__c);
                                            storeResponse[ind].isDisabled = !storeResponse[ind].PrezzoNetto__c;
                                            //BICSWITCHON
                                            storeResponse[ind].Canale_di_Vendita__c = storeResponse[ind].Canale_di_Vendita__c==null || storeResponse[ind].Canale_di_Vendita__c==undefined || storeResponse[ind].Canale_di_Vendita__c=='' ?'GG': storeResponse[ind].Canale_di_Vendita__c;
                                            mapOliList[storeResponse[ind].Id] = storeResponse[ind].Canale_di_Vendita__c;//BICSWITCHON

                                            if(!storeResponse[ind].CreatoDaWizard__c && storeResponse[ind].Product2.Name.includes('QMC SU COMMESSA')){
                                                qmcNoPrevetivo = true;
                                            }

                                        }


                                        component.set('v.qmcNoPreventivo',false);//MRicotta BICSWT-1217
                                        if(qmcNoPrevetivo && opty.RecordTypeDevName__c=='Lavoro'){//MRicotta BICSWT-1217
                                            component.set('v.qmcNoPreventivo',true);//MRicotta BICSWT-1217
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
                                    }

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
         }

    },
    checkTrattative : function(component, event, helper) { //BICSWITCHON per opportunità cliente inibisco la modifica delle righe se sono state già create trattative per quei prodotti
      var recordId = component.get('v.recordId');
      		var action = component.get('c.oliFromRigheMDN');
      		action.setParams({
      			'recordId' : recordId
      		});
      		action.setCallback(this, function(response) {
      			var state = response.getState();
      			if (state === "SUCCESS") {
                    var storeResponse = response.getReturnValue();
                    component.set('v.oliWithTrattativa',storeResponse);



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
      				$A.get("e.force:closeQuickAction").fire();
      				// 'error', 'warning', 'success', or 'info'.
      				this.showToast(component, event, this, 'Attenzione!', message+'. Contatta l\'amministratore del sistema', 'error');
      				console.error(message);
    				component.set('v.loaded',true);
      			}
      		});
      		$A.enqueueAction(action);
    },

    visualizeButton : function(component,event,helper) {
        var action = component.get('c.enableButton');
        action.setCallback(this, function(response) {
            var state = response.getState();
            if (state === "SUCCESS") {
                var storeResponse = false;
                var storeResponse = response.getReturnValue();
                component.set('v.buttonEnabled',storeResponse);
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
                $A.get("e.force:closeQuickAction").fire();
                // 'error', 'warning', 'success', or 'info'.
                this.showToast(component, event, this, 'Attenzione!', message+'. Contatta l\'amministratore del sistema', 'error');
                console.error(message);
                component.set('v.loaded',true);
            }
        });
        $A.enqueueAction(action);
    }


})