({
	helperMethod : function() {

	},

	selectTipoTT: function(component, event, helper) {
                var isVD = component.get('v.isVD');
    			var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');
    			var rigaWrapper = component.get('v.rigaWrapper');
    			var ttList  = component.get('v.ttList');
    			if(rigaWrapper.tipoTrattativa!='' && rigaWrapper.tipoTrattativa!='noVal'){
    				selectedTipoTrattativa = rigaWrapper.tipoTrattativa;
    			}

    			var tipiTrattativeMap = [];

    			 // BICSWT-872 - prezzo netto tipi trattativa: recupera tutti 20/07/2020
    			  // commentato, recupero i tipi trattative allo stesso modo anche per le PN
                console.log('rigaWrapper.isPN ' + rigaWrapper.isPN);
    			if(rigaWrapper.isPN){
    			    //console.log('sono in PN');
    				for(var key in ttList){
    					if(Object.values(ttList[key])=='10' || Object.values(ttList[key])=='11' || Object.values(ttList[key])=='06' || (Object.values(ttList[key])=='12') && isVD){
    						var isSelected = Object.values(ttList[key])==selectedTipoTrattativa?true:false;
    						tipiTrattativeMap.push({key:Object.keys(ttList[key]), value:Object.values(ttList[key]), selected:isSelected});
    					}
    				}
    			} else { // BICSWT-872 - prezzo netto tipi trattativa: recupera tutti 20/07/2020
    			     //console.log('sono in NPN');

    				//tipiTrattativeMap.push({value:'noVal',key:'--Seleziona--'});
    				for(var ind in rigaWrapper.tipiTrattativaMap){
    				     //console.log('key ' + rigaWrapper.tipiTrattativaMap[ind].key + ' value ' + rigaWrapper.tipiTrattativaMap[ind].value);

    					var isSelected = false;
    					if(rigaWrapper.tipiTrattativaMap[ind].value==selectedTipoTrattativa){
    						isSelected = true;
    					}
    					if(!isSelected && rigaWrapper.tipiTrattativaMap[ind].key==rigaWrapper.tipoTrattativa)
    						isSelected = true;
    					tipiTrattativeMap.push({key:rigaWrapper.tipiTrattativaMap[ind].key, value:rigaWrapper.tipiTrattativaMap[ind].value,  selected:isSelected});
    				}
                }

    			//} // BICSWT-872 - prezzo netto tipi trattativa: recupera tutti 20/07/2020

                 /*
    			for(var ind in rigaWrapper.tipiTrattativaMap){
                     //console.log('key ' + rigaWrapper.tipiTrattativaMap[ind].key + ' value ' + rigaWrapper.tipiTrattativaMap[ind].value);

                    var isSelected = false;
                    if(rigaWrapper.tipiTrattativaMap[ind].value==selectedTipoTrattativa){
                        isSelected = true;
                    }
                    if(!isSelected && rigaWrapper.tipiTrattativaMap[ind].key==rigaWrapper.tipoTrattativa)
                        isSelected = true;
                    tipiTrattativeMap.push({key:rigaWrapper.tipiTrattativaMap[ind].key, value:rigaWrapper.tipiTrattativaMap[ind].value,  selected:isSelected});
                }
                */

    			rigaWrapper.tipiTrattativaMap = tipiTrattativeMap;

    	},
	ricaricaModalitaRecupero: function(component, event, helper) {
	   var ttAndMrList = component.get('v.ttAndMrList');
	   var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');
	   var rigaWrapper = component.get('v.rigaWrapper');
	   if(rigaWrapper.tipoTrattativa!='' && rigaWrapper.tipoTrattativa!='noVal'){
		   selectedTipoTrattativa = rigaWrapper.tipoTrattativa;
	   }
	   //console.log('selectedTipoTrattativa ' + selectedTipoTrattativa + ' ' + rigaWrapper.tipoTrattativa);
	  	var modalitaRecuperoMapSelect = [];
	   var modalitaRecuperoMap = [];
	   var rtOpty = component.get('v.rtOpty');
	    modalitaRecuperoMapSelect.push({value:'noVal',key:'--Seleziona--'});
	   var modalitaRecupero = component.get('v.rigaWrapper.modalitaRecupero');
	   var modalitaRecupero4ProductMap = rigaWrapper.modalitaRecupero4ProductMap; //POC2 BICSWITCHON aggiunto controllo su MR ammesse per prodotto
	   var isPN = component.get('v.isPN');//BICSWITCHON
	   if(selectedTipoTrattativa!='noVal'){
		   for(var ind in ttAndMrList){
			 if(selectedTipoTrattativa==Object.values(ttAndMrList[ind].tipoTrattativa)){
				 modalitaRecuperoMap = ttAndMrList[ind].modalitaRecupero;
				 for(var key in modalitaRecuperoMap){
					 for (var i = 0; i < Object.keys(modalitaRecuperoMap[key]).length; i++) {
						 var modalitaRecuperoMapSingle = {};
						 var myKey =  Object.keys(modalitaRecuperoMap[key])[i];
						 var myValue =  Object.values(modalitaRecuperoMap[key])[i];
						 var isSelected =Object.values(modalitaRecuperoMap[key])[i]==rigaWrapper.modalitaRecupero?true:false;
						// console.log('mod rec ' + Object.values(modalitaRecuperoMap[key])[i] + ' ' + rigaWrapper.modalitaRecupero + ' isSelected ' + isSelected)
						// modalitaRecuperoMapSingle.key = Object.keys(modalitaRecuperoMap[key])[i];
						// modalitaRecuperoMapSingle.value = Object.values(modalitaRecuperoMap[key])[i];
						//  modalitaRecuperoMapSingle.selected =isSelected;

                        //POC2 BICSWITCHON aggiunto controllo su MR ammesse per prodotto
                        //if(!isPN || (isPN && Object.values(modalitaRecuperoMap[key])[i] != 'MR02')){//BICSWITCHON
						if(this.isMr4Product(modalitaRecupero4ProductMap,Object.values(modalitaRecuperoMap[key])[i]) && (!rigaWrapper.isPN || (rigaWrapper.isPN && Object.values(modalitaRecuperoMap[key])[i] != 'MR02'))){//BICSWITCHON
						    modalitaRecuperoMapSelect.push({key:Object.keys(modalitaRecuperoMap[key])[i], value:Object.values(modalitaRecuperoMap[key])[i], selected:isSelected});

                        }

						 /*if(i==0){BICSWITCHON
							  modalitaRecupero = Object.values(modalitaRecuperoMap[key])[i];
						 }*/

					 }
				 }
			 }
		 }
		 console.log('lista recuperi ' + JSON.stringify(modalitaRecuperoMapSelect));
		 console.log('lista recuperi ' + modalitaRecuperoMapSelect);
		 if(modalitaRecuperoMapSelect.length==2){//BICSWITCHON
		     modalitaRecuperoMapSelect[1].selected=true;//BICSWITCHON
		     modalitaRecuperoMapSelect[0].selected=false;//BICSWITCHON
		     modalitaRecupero = modalitaRecuperoMapSelect[1].value;
         }

         component.set('v.rigaWrapper.modalitaRecuperoMap',modalitaRecuperoMapSelect); //POC2 spostato
	   } else {

		   modalitaRecupero = 'noVal';
	   }


       console.log('modalità di recupero '+ modalitaRecuperoMapSelect.length);
       console.log('modalità di recupero '+ JSON.stringify(modalitaRecuperoMapSelect));

	   //component.set('v.rigaWrapper.modalitaRecuperoMap',modalitaRecuperoMapSelect); //POC2 spostato
	   component.set('v.rigaWrapper.modalitaRecupero',modalitaRecupero);//BICCSWITCHON
	   //v.rigaWrapper.tipoTrattativa
	   //component.find('selectTipoTrattativa').set('v.value',selectedTipoTrattativa);
	   component.set('v.rigaWrapper.tipoTrattativa',selectedTipoTrattativa);
	   //console.log('picklist dipendenti ' + JSON.stringify(component.get('v.ttAndMrList')));
   },

   //POC2 BICSWITCHON aggiunto controllo su MR ammesse per prodotto
   isMr4Product: function (map, value){
       console.log('value ' + value);
       var retValue = false;
       for(var key in map){
           if(value===map[key]){
               retValue = true;
               break;
           }
          console.log('--' + JSON.stringify(map[key]));
       }

       return retValue;
    },
   verificaTT: function(component, event, helper) {
	   var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');
	   if(selectedTipoTrattativa=='08' || selectedTipoTrattativa=='12'){
		   if(selectedTipoTrattativa=='08'){
			    component.set('v.is08',true);
				component.set('v.is12',false);
		   } else {
			   component.set('v.is08',false);
			   component.set('v.is12',true);
			   component.set('v.selectedAccount',null);
			 component.set('v.selectedRecord',null);
			 component.set('v.rigaWrapper.scontoGG',0.00);
			 component.set('v.rigaWrapper.sconto1',0.00);
			 component.set('v.rigaWrapper.sconto2',0.00);
			 component.set('v.rigaWrapper.sconto3',0.00);
			}


		} else {
		   component.set('v.is08',false);
		   component.set('v.is12',false);
	   }

        this.setInfo(component, event, helper);
        this.setScontoBase(component, event, helper);
   },


// BICSWT-872

   setTipoTrattativa4PN: function(component, event, helper, rigaWrapper, trattativeAmmesse) {
       var tipiTrattativeMap = [];
       	var modalitaRecuperoMap = [];
       var tipoTrattativa = 'noVal';
       var rtOpty = component.get('v.rtOpty');//BICSWITCHON POC4 Vendita al banco e Promo
       var modalitaRecupero = 'noVal';
       console.log('tipo trat ' + rigaWrapper.tipoTrattativa);
       if(!rigaWrapper.isVd){
            tipiTrattativeMap.push({value:'noVal',key:'--Seleziona--',selected:true});
       }
        for(var ind in rigaWrapper.tipiTrattativaMap){


            if(trattativeAmmesse!=null && trattativeAmmesse.includes(rigaWrapper.tipiTrattativaMap[ind].value) && (rigaWrapper.tipiTrattativaMap[ind].value=='10' || rigaWrapper.tipiTrattativaMap[ind].value=='11' || rigaWrapper.tipiTrattativaMap[ind].value=='06' || (rigaWrapper.tipiTrattativaMap[ind].value=='12' && rigaWrapper.isVd))){
               //console.log(' WhereIsTrap tipo ' + rigaWrapper.tipoTrattativa);

                var isSelected = false;
               /* if(rigaWrapper.tipoTrattativa!='' && rigaWrapper.tipoTrattativa!='noVal'){ BICSWITCHON
                    if(rigaWrapper.tipiTrattativaMap[ind].value==rigaWrapper.tipoTrattativa){

                        isSelected = true;
                        tipoTrattativa = rigaWrapper.tipiTrattativaMap[ind].value;
                       // component.find('selectTipoTrattativa').set('v.value',tipoTrattativa);
                    }
                } else {
                    if(rigaWrapper.tipiTrattativaMap[ind].value=='10'){

                        //console.log('ispn');
                        isSelected=true;
                        tipoTrattativa = '10';
                         //component.find('selectTipoTrattativa').set('v.value',tipoTrattativa);
                    }
                }*/
                if((rigaWrapper.tipiTrattativaMap[ind].value=='12' && rigaWrapper.isVd) ||
                    (!rigaWrapper.isVd && (((rtOpty == 'Vendita_al_banco' || rtOpty == 'Promo') && (rigaWrapper.tipiTrattativaMap[ind].value=='06' || rigaWrapper.tipiTrattativaMap[ind].value=='11' || rigaWrapper.tipiTrattativaMap[ind].value=='08') ) ||  (rtOpty != 'Vendita_al_banco' && rtOpty != 'Promo')) ) ){//BICSWITCHON POC4 Vendita al banco e Promo aggiunto RTOpty
                    console.log('Test 1 - ' + rigaWrapper.tipiTrattativaMap[ind].value);
                    tipiTrattativeMap.push({key:rigaWrapper.tipiTrattativaMap[ind].key, value:rigaWrapper.tipiTrattativaMap[ind].value, selected:isSelected});
                }
            }
        }

        console.log(' WhereIsTrap tipiTrattativeMap ' + JSON.stringify(tipiTrattativeMap) + ' tipoTrattativa ' + tipoTrattativa);

        component.set('v.rigaWrapper.tipiTrattativaMap',tipiTrattativeMap);
        if(rigaWrapper.tipoTrattativa=='' || rigaWrapper.tipoTrattativa=='noVal'){
             component.set('v.rigaWrapper.tipoTrattativa','noVal');
         }

        //component.set('v.rigaWrapper.tipoTrattativa',tipoTrattativa);

       var righeTipoTrat =  component.get('v.righeTipoTrat');
        var myRigaAndTipo =  {};
        myRigaAndTipo.rigaKey =  component.get('v.rigaWrapper.idWr')+'-'+component.get('v.rigaWrapper.isNegArt')+'-'+component.get('v.rigaWrapper.isPN');
        myRigaAndTipo.tipiTrattativaMap =  component.get('v.rigaWrapper.tipiTrattativaMap');
        righeTipoTrat.push(myRigaAndTipo);
        component.set('v.righeTipoTrat',righeTipoTrat);
        console.log('cambia!');
        if(!component.get('v.backFromFuture'))
         //component.find('selectTipoTrattativa').set('v.value',tipoTrattativa); //BICSWITCHON
        this.ricaricaModalitaRecupero(component, event, helper);
   },

   setTipoTrattativaFromProduct: function(component, event, helper, rigaWrapper, trattativeAmmesse) {
       //console.log('WhereIsTrap  1');
       var rtOpty = component.get('v.rtOpty');//BICSWITCHON POC4 Vendita al banco e Promo
      if(rigaWrapper.isNegArt){
        //  console.log(JSON.stringify('trattativeAmmesse ' + trattativeAmmesse));
        //  console.log('rigaWrapper.tipiTrattativaMap ' + JSON.stringify(rigaWrapper.tipiTrattativaMap));
         // if(trattativeAmmesse.includes(rigaWrapper.tipiTrattativaMap[ind].value)){
         // }

      }
       var tipiTrattativeMap = [];
       	var modalitaRecuperoMap = [];
         var newTipiTrattativeMap = [];
            newTipiTrattativeMap.push({value:'noVal',key:'--Seleziona--',selected:true});
            console.log('trattativeAmmesse ' + trattativeAmmesse);
            for(var ind in rigaWrapper.tipiTrattativaMap){
               console.log('rigaWrapper.isNegart ' + rigaWrapper.isNegArt + ' - ' + rigaWrapper.tipiTrattativaMap[ind].value);

                if(trattativeAmmesse!= null && trattativeAmmesse.includes(rigaWrapper.tipiTrattativaMap[ind].value) && ((!rigaWrapper.isNegArt && rigaWrapper.tipiTrattativaMap[ind].value!='10') || (rigaWrapper.tipiTrattativaMap[ind].value=='11' || rigaWrapper.tipiTrattativaMap[ind].value=='06' || (rigaWrapper.tipiTrattativaMap[ind].value=='12' && rigaWrapper.isVd)))){//BICSWITCHON la D era maiuscola invece che minuscola
console.log('MIRKOSIMONE:: ' + rigaWrapper.isNegArt + ' - ' + rigaWrapper.tipiTrattativaMap[ind].value);
                /*if(trattativeAmmesse!= null && trattativeAmmesse.includes(rigaWrapper.tipiTrattativaMap[ind].value) && (!rigaWrapper.isNegArt || (rigaWrapper.isNegArt && rigaWrapper.tipiTrattativaMap[ind].value!='10' && rigaWrapper.tipiTrattativaMap[ind].value!='01' && rigaWrapper.tipiTrattativaMap[ind].value!='02'))){*/
                    if((rigaWrapper.isVd == false && (((rtOpty == 'Vendita_al_banco' || rtOpty == 'Promo') && (rigaWrapper.tipiTrattativaMap[ind].value=='06' || rigaWrapper.tipiTrattativaMap[ind].value=='11' || rigaWrapper.tipiTrattativaMap[ind].value=='08') ) ||  (rtOpty != 'Vendita_al_banco' && rtOpty != 'Promo'))) || (rigaWrapper.isVd && (rigaWrapper.tipiTrattativaMap[ind].value =='12' || rigaWrapper.tipiTrattativaMap[ind].value =='11'))){//BICSWITCHON //BICSWITCHON POC4 Vendita al banco e Promo aggiunto RTOpty
                        console.log('MIRKOSIMONErigaWrapper.isNegart ' + rigaWrapper.isNegArt + ' - ' + rigaWrapper.tipiTrattativaMap[ind].value);

                        var macrocategoriaAccettata = false;//BICSWITCHON
                        macrocategoriaAccettata = rigaWrapper.macrocategoriaAccettata;//BICSWITCHON
                        var clienteFatturabile = false;//BICSWITCHON
                        clienteFatturabile = !rigaWrapper.clienteFinaleNonFatturabile;//BICSWITCHON
                        console.log('rigaWrapper test ' + macrocategoriaAccettata + ' - ' + rigaWrapper.tipiTrattativaMap[ind].value + '-'+clienteFatturabile);

console.log('SIMONEmacrocategoriaAccettata ' + macrocategoriaAccettata);
console.log('SIMONEclienteFatturabile ' + clienteFatturabile);
console.log('SIMONErigaWrapper.tipiTrattativaMap[ind].value ' + rigaWrapper.tipiTrattativaMap[ind].value);


                        if((rigaWrapper.tipiTrattativaMap[ind].value =='08' && macrocategoriaAccettata==true && clienteFatturabile == true) || rigaWrapper.tipiTrattativaMap[ind].value !='08') {//BICSWITCHON
                        console.log('SIMONErigaWrapper.isNegart ' + rigaWrapper.isNegArt + ' - ' + rigaWrapper.tipiTrattativaMap[ind].value);

                            var isSelected = (rigaWrapper.tipoTrattativa!='' && rigaWrapper.tipoTrattativa!='noVal' && rigaWrapper.tipiTrattativaMap[ind].value==rigaWrapper.tipoTrattativa)?true:false;

                            if(!(rigaWrapper.isNegArt && rigaWrapper.isVd && rigaWrapper.tipiTrattativaMap[ind].value !='12')){//BICSWITCHON
                                newTipiTrattativeMap.push({key:rigaWrapper.tipiTrattativaMap[ind].key, value:rigaWrapper.tipiTrattativaMap[ind].value, selected:isSelected});
                            }
                        }
                    } 
               }



               // BICSWT-872 - prezzo netto tipi trattativa: con recupera tutti, adeguato codice per pn, recupero prezzo netto, transfer order e le spot 06,08,12  - 20/07/2020, da confermare
               /*
               if(trattativeAmmesse!= null && trattativeAmmesse.includes(rigaWrapper.tipiTrattativaMap[ind].value) &&
                            ((!rigaWrapper.isNegArt && !rigaWrapper.isPN) ||
                            (rigaWrapper.isNegArt && rigaWrapper.tipiTrattativaMap[ind].value!='10' && rigaWrapper.tipiTrattativaMap[ind].value!='01' && rigaWrapper.tipiTrattativaMap[ind].value!='02') ||
                            (!rigaWrapper.isNegArt && rigaWrapper.isPN && (rigaWrapper.tipiTrattativaMap[ind].value=='10' || rigaWrapper.tipiTrattativaMap[ind].value=='06' || rigaWrapper.tipiTrattativaMap[ind].value=='08' || rigaWrapper.tipiTrattativaMap[ind].value=='12' || rigaWrapper.tipiTrattativaMap[ind].value=='11')) )){

                    var isSelected = (rigaWrapper.tipoTrattativa!='' && rigaWrapper.tipoTrattativa!='noVal' && rigaWrapper.tipiTrattativaMap[ind].value==rigaWrapper.tipoTrattativa)?true:false;

                    newTipiTrattativeMap.push({key:rigaWrapper.tipiTrattativaMap[ind].key, value:rigaWrapper.tipiTrattativaMap[ind].value, selected:isSelected});
               }*/

               if(trattativeAmmesse== null){
                    component.set('v.disabledCheck',true);
               }

            }



            //console.log('WhereIsTrap  2');
            console.log('tipi ' + JSON.stringify(newTipiTrattativeMap));
            component.set('v.rigaWrapper.tipiTrattativaMap',newTipiTrattativeMap);
            if(rigaWrapper.tipoTrattativa=='' || rigaWrapper.tipoTrattativa=='noVal')
                component.set('v.rigaWrapper.tipoTrattativa','noVal');

             var righeTipoTrat =  component.get('v.righeTipoTrat');
             var myRigaAndTipo =  {};
             myRigaAndTipo.rigaKey =  component.get('v.rigaWrapper.idWr')+'-'+component.get('v.rigaWrapper.isNegArt')+'-'+component.get('v.rigaWrapper.isPN');
             myRigaAndTipo.tipiTrattativaMap =  component.get('v.rigaWrapper.tipiTrattativaMap');
             righeTipoTrat.push(myRigaAndTipo);
             component.set('v.righeTipoTrat',righeTipoTrat);
             //console.log('cambia!');
            this.ricaricaModalitaRecupero(component, event, helper);
            // console.log('WhereIsTrap  3');

   },
       // BICSWT-872
     setScontoBase : function(component, event, helper){
            var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');
            var rigaWrapper = component.get('v.rigaWrapper');
            var rtOpty = component.get('v.rtOpty');
            console.log('set scontobase');
            if(selectedTipoTrattativa=='10'){
                component.set('v.rigaWrapper.scontoBase',component.get('v.saveScontoBase'));
                component.set('v.disableScontoBase',true);
                component.set('v.disableNettoIQ',true);
                component.set('v.disableMargin',false);
            }else{
                var disScontoBase = false;
                var disNettoIQ = false;
                if(rtOpty.includes('Vendita_al_banco') || rigaWrapper.creatoDaTO){
                    disScontoBase = true;
                    disNettoIQ = true;
                }
                component.set('v.disableScontoBase',disScontoBase);
                component.set('v.disableNettoIQ',disNettoIQ);
                component.set('v.disableMargin',true);
            }
        },

    //BICSWITCHON 16/07/2020
    setInfo : function(component, event, helper){
        var backFromFuture = component.get('v.backFromFuture');
        console.log('backFromFuture ' + backFromFuture);
        var selectedTipoTrattativa = component.find('selectTipoTrattativa').get('v.value');
        var selectedModRecupero = component.find('selectModalitaRecupero').get('v.value');
        var tipoTrattativaPrecedente = component.get("v.tipoTrattativaPrecedente");
        var productName = component.get("v.rigaWrapper.prodottoName");

        if( selectedTipoTrattativa!='01' && tipoTrattativaPrecedente!= selectedTipoTrattativa){
            //component.set('v.rigaWrapper.recupero',component.get('v.saveRecupero'));
            component.set('v.rigaWrapper.recuperoEditable',component.get('v.saveRecupero'));
        }

        if(selectedTipoTrattativa=='01' && tipoTrattativaPrecedente!= selectedTipoTrattativa){
            component.set('v.rigaWrapper.scontoBase',component.get('v.saveScontoBase'));
            component.set('v.rigaWrapper.nettoIQ',component.get('v.saveNettoIQ'));
            component.set('v.rigaWrapper.recupero',component.get('v.saveRecupero'));
            //component.set('v.rigaWrapper.recuperoEditable',component.get('v.saveRecupero'));
        }

        if(selectedTipoTrattativa=='10' || selectedTipoTrattativa=='12' ){
            component.set('v.rigaWrapper.scontoBase',component.get('v.saveScontoBase'));
            component.set('v.disableScontoBase',true);
        }else{
            component.set('v.disableScontoBase',false);
        }
        component.set("v.tipoTrattativaPrecedente",selectedTipoTrattativa);
    },
    setGG: function(component, event, helper,rigaWrapper, gg) {


    		var backFromFuture = component.get('v.backFromFuture');

    		//var gg = component.get('v.selectedAccount');

    		var ggId = null;
    		if(gg!=null)
    			ggId = gg.Id;


    		console.log('backFromFuture ' + backFromFuture + ' rigaWrapper ' + rigaWrapper.ggId + ' gg ' + gg.Id);
    		if(!backFromFuture || (ggId==null && rigaWrapper.ggId!=null) || (ggId!=null && ggId != rigaWrapper.ggId)){


    		//component.set('v.rigaWrapper.ggId',ggId);
    		//console.log('rigaWrapper ' + JSON.stringify(rigaWrapper));
    		if(gg!=null){


                var prodottoCodice4Method = rigaWrapper.prodottoCodice;
                if(rigaWrapper.isNegArt || rigaWrapper.isPN){
                    prodottoCodice4Method = rigaWrapper.prodottoCodiceSottoGruppo;
                }
                var sourceElement = rigaWrapper.optyName + ' / ' + rigaWrapper.prodottoCodice +' (GG: '+rigaWrapper.ggId+')';
                 component.set('v.loaded',false);
    			var action = component.get('c.calcolaScontoGG');
    			action.setParams({
    				'ggIdCliente' : gg.Z_IDCliente__c,
    				'productCode' : prodottoCodice4Method,
    				'sourceElement' : sourceElement
    			});

    			action.setCallback(this, function(response) {
    				var state = response.getState();
    				if (state === "SUCCESS") {
                        var storeResponse = response.getReturnValue();


                        console.log('calcola ' + JSON.stringify(storeResponse));
                        component.set('v.rigaWrapper.scontoGG',storeResponse[0]);
                        component.set('v.rigaWrapper.sconto1',storeResponse[1]);
                        component.set('v.rigaWrapper.sconto2',storeResponse[2]);
                        component.set('v.rigaWrapper.sconto3',storeResponse[3]);
                        component.set('v.loaded',true);
                        this.calcolaRecuperoFidelizzazione(component, event, helper); /*BICSWITCHON POC3 fidelizzazione*/




    				} else if (state === "INCOMPLETE") {
    					// do something
    					 component.set('v.loaded',true);
    				} else if (state === "ERROR") {
    				     component.set('v.loaded',true);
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

    		} else {
    			component.set('v.rigaWrapper.scontoGG',0.00);
    			component.set('v.rigaWrapper.sconto1',0.00);
    			component.set('v.rigaWrapper.sconto2',0.00);
    			component.set('v.rigaWrapper.sconto3',0.00);
    		}
    		}

    },

    /*BICSWITCHON POC3 fidelizzazione START*/
    	calcolaRecuperoFidelizzazione: function(component, event, helper) {

    	    var riga = component.get('v.rigaWrapper');
    	    var rtOpty = component.get('v.rtOpty');

            console.log('tipoTrattativa ' + riga.tipoTrattativa + ' rtOpty ' + rtOpty);
            console.log(' scontoFidelizzazione ' + riga.scontoFidelizzazione);

            if(riga.tipoTrattativa=='01' && rtOpty=='Lavoro' && riga.scontoFidelizzazione != null && riga.scontoFidelizzazione > 0 ){

                if(riga.scontoGG!='' && riga.scontoGG!=null){
                    var scontoBaseGG = riga.listinoGG*(1-(riga.scontoGG/100));
                    //console.log('scontoBaseGG ' + scontoBaseGG + ' scontoFinale ' + riga.scontoFinale + ' scontoFidelizzazione ' + riga.scontoFidelizzazione + ' scontoBase ' + riga.scontoBase);
                    //var myRecupero = (scontoBaseGG * ((riga.scontoFinale/100) - (riga.scontoFidelizzazione/100)) / (1 - (riga.scontoFidelizzazione/100))); //25/03/2021 richiesta di modifica calcolo
                    var myRecupero = (scontoBaseGG * ((riga.scontoFinale/100) - (riga.scontoFidelizzazione/100)) / (1 - (riga.scontoBase/100)));

                   //console.log('processaRiga scontoBaseGG ' + scontoBaseGG + ' riga.scontoFinale ' + riga.scontoFinale + ' riga.scontoFidelizzazione ' + riga.scontoFidelizzazione + ' ' + myRecupero);
                    component.set('v.rigaWrapper.recuperoEditable',myRecupero.toFixed(4));
                }
            }
    	 },
       /*BICSWITCHON POC3 fidelizzazione START*/

})