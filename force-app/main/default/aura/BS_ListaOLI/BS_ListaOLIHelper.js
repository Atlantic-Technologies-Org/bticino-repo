({
	responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBSListaOli"]');
		//console.log(responsiveTableBS);
		//console.log(JSON.stringify(responsiveTableBS));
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
	},

	deleteOli : function(component, event, helper, idRow) {
		var idOliToDelete = idRow;
		var action = component.get('c.deleteOli');
		action.setParams({
			'idOliToDelete' : idOliToDelete 
		});
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();
				this.showToast(component, event, helper, storeResponse, 'La riga è stata cancellata con successo', 'success');


			} else if (state === "INCOMPLETE") {
				// do something
			} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;



				// 'error', 'warning', 'success', or 'info'.
				this.showToast(component, event, helper, 'Attenzione!', message+'. Contatta l\'amministratore del sistema', 'error');
				console.error(message);
				//$A.get("e.force:closeQuickAction").fire();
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

	  formatHelper: function (component, valueRow, idRow){
		  var oliList= component.get('v.oliList');
		  var oliFormattedList = [];
		  console.log('formatHelper ' + idRow + ' ' + valueRow);

		  for(var ind in oliList){
			  if(oliList[ind].ScontoBase__c==valueRow && !this.isEmpty(valueRow) && idRow.includes('scontoBase')){
				  oliList[ind].ScontoBase__c = Number(valueRow);
				  console.log('oliList[ind].ScontoBase__c ' + oliList[ind].ScontoBase__c);

			  } else if(oliList[ind].ScontoFinale__c==valueRow && !this.isEmpty(valueRow) && idRow.includes('scontoFinale')){
				  oliList[ind].ScontoFinale__c = Number(valueRow);
				   console.log('oliList[ind].ScontoFinale__c ' + oliList[ind].ScontoFinale__c);
			  } else if(oliList[ind].NettoIQ__c==valueRow && !this.isEmpty(valueRow) && idRow.includes('nettoIQ')){
				  oliList[ind].NettoIQ__c = Number(valueRow);
				   console.log('oliList[ind].NettoIQ__c ' + oliList[ind].NettoIQ__c);
			  }
			   oliFormattedList.push(oliList[ind]);
		  }

		  component.set('v.oliList',oliFormattedList);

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
        //BICSWITCHON aggiungere HW 
	  setMapCanali: function (component,event,helper,canale){
          console.log('----------');
          var action1 = component.get("c.getCanali");
          action1.setParams({
              'canale' : canale
          });
          action1.setCallback(this, function(response) {
              var state = response.getState();
              if (state === "SUCCESS") {
                  var storeResponse = response.getReturnValue();
                  console.log('mappa '+JSON.stringify(storeResponse));
                  if(storeResponse!=null){
                      var canaleMap = [];
                      for (var key in storeResponse){
                          console.log('key '+ key);
                          var objCanale = {key:key, value:storeResponse[key]};
                          if(!canaleMap.includes(objCanale)){
                                canaleMap.push(objCanale);
                          }
                      }


                      component.set('v.mapCanali',canaleMap);
                      console.log('mappa '+component.get('v.mapCanali'));
                  } else {
                      component.set('v.errorVd',true);
                      component.set('v.loaded',true);
                  }
              } else if (state === "INCOMPLETE") {
                  component.set('v.loaded',true);
              } else if (state === "ERROR") {
                  let errors = response.getError();
                  let message = 'Unknown error';
                  if(errors && Array.isArray(errors) && errors.length > 0)
                    message = errors[0].message;
                  component.set('v.errorMessage',message)
                  console.error(message);
                  component.set('v.loaded',true);
              }

          });
          $A.enqueueAction(action1);
	},
	helperOptyChange: function(component, event, helper) {

        //alert("old value: " + event.getParam("oldValue"));
        //alert("current value: " + event.getParam("value"));
        var opty = component.get('v.opty');
        console.log('test opty ' + JSON.stringify(opty));
        if(opty!=null){

            var setShowPreventivista = true;
            var setShowPrezzoNetto = true;
            var setShowCanale = true;
            var setShowTH1 = true;
            var setShowVDHW = true;
            var setShowSemaforo = true;
            var setShowCodiceArticolo = false;

            console.log('handleOptyChange opty.RecordTypeDevName__c ' + opty.RecordTypeDevName__c);



            if(opty.RecordTypeDevName__c.includes('Cliente') || opty.RecordTypeDevName__c.includes('Vendita_al_banco') || opty.RecordTypeDevName__c.includes('Promo')){
                setShowPreventivista = false;
                if(opty.RecordTypeDevName__c.includes('Vendita_al_banco')){
                    setShowPrezzoNetto = false;
                    setShowCanale = false;
                    setShowVDHW = false;
                }
                 if(opty.RecordTypeDevName__c.includes('Promo')){
                  //setShowVDHW = false;
                    setShowSemaforo = false;
                    setShowCodiceArticolo = true;
                 }
                if(opty.RecordTypeDevName__c.includes('Cliente')){
                    setShowTH1 = false;

                }
            }


 
            var setShowFidelizzazione = false;
            var setShowTH2 = false;
            var setShowRecupero = false;
            if(opty.RecordTypeDevName__c.includes('Lavoro')){ 
                setShowFidelizzazione = true;
                setShowTH2 = true;
            }
            if(opty.RecordTypeDevName__c.includes('Vendita_al_banco') ){
                setShowRecupero = true;
            }

            console.log('handleOptyChange setShowRecupero ' + setShowRecupero);

            component.set('v.showPreventivista',setShowPreventivista);
            component.set('v.showPrezzoNetto',setShowPrezzoNetto);
            component.set('v.showCanale',setShowCanale);
            component.set('v.showFidelizzazione',setShowFidelizzazione);
            component.set('v.showTH1',setShowTH1);
            component.set('v.showTH2',setShowTH2);
            component.set('v.showRecupero',setShowRecupero);
            component.set('v.showVDHW',setShowVDHW);
            component.set('v.showSemaforo',setShowSemaforo);
            component.set('v.showCodiceArticolo',setShowCodiceArticolo);

            console.log('handleOptyChange showRecupero ' + component.get('v.showRecupero'));
        }
    }
})