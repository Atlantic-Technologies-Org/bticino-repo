({
	doInit: function(component, event, helper) {
		var recordId = component.get('v.recordId');
		var objectType = component.get('v.objectType');
        var labels = component.get('v.labelString');

		console.log('objectType ' + objectType + ' ' + recordId);

		if(objectType=='Progetto'){
			var action = component.get("c.fetchStartProgetto");
			action.setParams({
	            'idProgetto': recordId
	          });
	      // set a callBack
	        action.setCallback(this, function(response) {
	            var state = response.getState();
	            if (state === "SUCCESS") {
	                var storeResponse = response.getReturnValue();
					//console.log('response ' + JSON.stringify(storeResponse));

					component.set("v.selectedRecord", storeResponse);
					component.set('v.simpleNewCC.Z_Progetto__c',recordId);
					//component.set("v.selectedProject", storeResponse);
					var forclose = component.find("labelafter");
					$A.util.addClass(forclose, 'slds-show');
					$A.util.removeClass(forclose, 'slds-hide');
	            }

	        });
	      // enqueue the Action
	        $A.enqueueAction(action);
		} else if(objectType=='Account' && recordId!='' && recordId!=null){
			var action = component.get("c.fetchStartAccount");
			action.setParams({
	            'idAccount': recordId
	          });
	      // set a callBack
	        action.setCallback(this, function(response) {
	            var state = response.getState();
	            if (state === "SUCCESS") {
	                var storeResponse = response.getReturnValue();
					//console.log('response ' + JSON.stringify(storeResponse));
					component.set("v.selectedRecord", storeResponse);

					var forclose = component.find("labelafter");
					$A.util.addClass(forclose, 'slds-show');
					$A.util.removeClass(forclose, 'slds-hide');
	            }

	        });
	      // enqueue the Action
	        $A.enqueueAction(action);
		} else if(objectType=='Campaign' && component.get('v.oli') != null && component.get('v.oli.Promozione__c')!=null){
			var action = component.get("c.fetchStartCampaign");
			action.setParams({
	            'idCampagna': component.get('v.oli.Promozione__c')
	          });
	      // set a callBack
	        action.setCallback(this, function(response) {
	            var state = response.getState();
	            if (state === "SUCCESS") {
	                var storeResponse = response.getReturnValue();
					//console.log('response ' + JSON.stringify(storeResponse));

					component.set("v.selectedRecord", storeResponse);
					component.set('v.oli.Promozione__c',recordId);
					//component.set("v.selectedProject", storeResponse);
					var forclose = component.find("labelafter");
					$A.util.addClass(forclose, 'slds-show');
					$A.util.removeClass(forclose, 'slds-hide');
	            }

	        });
	      // enqueue the Action
	        $A.enqueueAction(action);
		} else if(objectType=='Product' && component.get('v.oli') != null && component.get('v.oli.Product2Id')!=null){
			var action = component.get("c.fetchStartProduct");
			action.setParams({
	            'idProdotto': component.get('v.oli.Product2Id')
	          });
	      // set a callBack
	        action.setCallback(this, function(response) {
	            var state = response.getState();
	            if (state === "SUCCESS") {
	                var storeResponse = response.getReturnValue();
					//console.log('response ' + JSON.stringify(storeResponse));

					component.set("v.selectedRecord", storeResponse);
					component.set('v.oli.Product2Id',recordId);
					//component.set("v.selectedProject", storeResponse);
					var forclose = component.find("labelafter");
					$A.util.addClass(forclose, 'slds-show');
					$A.util.removeClass(forclose, 'slds-hide');
	            }

	        });
	      // enqueue the Action
	        $A.enqueueAction(action);
		} else if(objectType=='User' && component.get('v.simpleNewProject') != null &&component.get('v.simpleNewProject.Id')!=null){
			var action = component.get("c.fetchStartUser");
			action.setParams({
	            'idUser': component.get('v.simpleNewProject.Z_ACD_KAP__c')
	          });
	      // set a callBack
	        action.setCallback(this, function(response) {
	            var state = response.getState();
	            if (state === "SUCCESS") {
	                var storeResponse = response.getReturnValue();
					//console.log('response ' + JSON.stringify(storeResponse));

					component.set("v.selectedRecord", storeResponse);
					//component.set('v.simpleNewProject.Z_ACD_KAP__c',recordId);
					component.set("v.selectedUser", storeResponse);
					var forclose = component.find("labelafter");
					$A.util.addClass(forclose, 'slds-show');
					$A.util.removeClass(forclose, 'slds-hide');
	            }

	        });
	      // enqueue the Action
	        $A.enqueueAction(action);
		}else if(objectType=='Campaign' && component.get('v.idCampagna') != null ){ //BICSWITCHON POC4 Promozione
            var action = component.get("c.fetchStartCampaign");
            action.setParams({
                'idCampagna': component.get('v.idCampagna')//BICSWITCHON POC4 Promozione
            });
            // set a callBack
            action.setCallback(this, function(response) {
                var state = response.getState();
                if (state === "SUCCESS") {
                    var storeResponse = response.getReturnValue();
                    //console.log('response ' + JSON.stringify(storeResponse));

                    component.set("v.selectedRecord", storeResponse);
                    //component.set("v.selectedProject", storeResponse);
                    var forclose = component.find("labelafter");
                    $A.util.addClass(forclose, 'slds-show');
                    $A.util.removeClass(forclose, 'slds-hide');
                }

            });
            // enqueue the Action
            $A.enqueueAction(action);
        }
	},

	keyPressController : function(component, event, helper) {
		// get the search Input keyword
		console.log('testiamo keypress ');
		var getInputkeyWord = component.get("v.SearchKeyWord");
		console.log('testiamo keypress '+getInputkeyWord);
		console.log('testiamo keypress '+getInputkeyWord.length);
		if( getInputkeyWord.length > 2 ){
		    console.log('testiamo keypress 1');
			var forOpen = component.find("searchRes");
			$A.util.addClass(forOpen, 'slds-is-open');
			$A.util.removeClass(forOpen, 'slds-is-close');
			helper.searchHelper(component,event,getInputkeyWord);
		} else {
		    console.log('testiamo keypress 2');
			component.set("v.listOfSearchRecords", null );
			var forclose = component.find("searchRes");
			$A.util.addClass(forclose, 'slds-is-close');
			$A.util.removeClass(forclose, 'slds-is-open');
		}
	},

 	// function for clear the Record Selaction
    clear :function(component,event,helper){
		helper.clear(component,event,helper);


	},

	validateFields: function (component,event,helper){
		var args = event.getParam("arguments");
        var accountId = args.account;
        var progettoId = args.progetto;
		var objectType = component.get('v.objectType');

		var inputField = component.find('inputField');
		var validationOk = true;

		//console.log('objectType ' + objectType + ' progettoId ' + progettoId + ' accountId ' + accountId);

	    if(progettoId=='') {

			validationOk = false;

	    }
		if(objectType == 'Account' && accountId=='') {
	        inputField.set('v.validity', {valid:false, badInput :true});
	        inputField.showHelpMessageIfInvalid();
			validationOk = false;

	    }

		return validationOk;
        //console.log('Inside Calc Score: ' + contactId + ' - ' + contactName);
	},

  	// This function call when the end User Select any record from the result list.
    handleComponentEvent : function(component, event, helper) {
		var simpleNewCC = component.get('v.simpleNewCC');
        var bStampaPreventivo = component.get('v.bStampaPreventivo');
		// get the selected Account record from the COMPONETN event
		var selectedAccountGetFromEvent = event.getParam("accountByEvent");
		var selectedUserGetFromEvent = event.getParam("userByEvent");
		var selectedProgettoGetFromEvent = event.getParam("progettoByEvent");
		var selectedProductGetFromEvent = event.getParam("productByEvent");
		var selectedCampaignGetFromEvent = event.getParam("campaignByEvent");
		var typeOfObject = event.getParam("typeOfObject");
		//alert('selectedUserGetFromEvent ' + JSON.stringify(selectedUserGetFromEvent));

		if(typeOfObject=='Account'){
			component.set("v.selectedAccount" , selectedAccountGetFromEvent);
			component.set("v.selectedRecord" , selectedAccountGetFromEvent);
			console.log(component.get("v.selectedRecord"));
            if(simpleNewCC!=null){
            	component.set('v.simpleNewCC.Z_Account__c',selectedAccountGetFromEvent.Id);
            }

		}


		if(typeOfObject=='User'){
			component.set("v.selectedUser" , selectedUserGetFromEvent);
			component.set("v.selectedRecord" , selectedUserGetFromEvent);
            if(component.get('v.simpleNewCC')!=null){
            	component.set('v.simpleNewCC.Z_Utente__c',selectedUserGetFromEvent.Id);
            }
            else if(component.get('v.simpleNewProject')!=null){
                component.set('v.simpleNewProject.Z_ACD_KAP__c',selectedUserGetFromEvent.Id);
            }

		}

		if(typeOfObject=='Progetto'){
			component.set("v.selectedProject" , selectedProgettoGetFromEvent);
			component.set("v.selectedRecord" , selectedProgettoGetFromEvent);
			component.set('v.simpleNewCC.Z_Progetto__c',selectedProgettoGetFromEvent.Id);

		}

		if(typeOfObject=='Product'){

			component.set("v.selectedProduct" , selectedProductGetFromEvent);
			component.set("v.selectedRecord" , selectedProductGetFromEvent);
			if(component.get('v.oli')!=null){
				component.set('v.oli.Product2Id',selectedProductGetFromEvent.Id);
			}
			else if(component.get('v.offerta')!=null){
				//component.set('v.selectedProductIdFromOfferta',selectedProductGetFromEvent.Id);
			}
			//console.log('verify prod ' +component.get('v.oli.Product2Id') );
		}

		if(typeOfObject=='Campaign'){
			component.set("v.selectedCampaign" , selectedCampaignGetFromEvent);
			component.set("v.selectedRecord" , selectedCampaignGetFromEvent);

            if(component.get('v.oli') != null && component.get('v.oli') != undefined){//BICSWITHON POC4
                component.set('v.oli.Promozione__c',selectedCampaignGetFromEvent.Id);
            }

		}


		var forclose = component.find("lookup-pill");
		$A.util.addClass(forclose, 'slds-show');
		$A.util.removeClass(forclose, 'slds-hide');

		var forclose = component.find("labelafter");
		$A.util.addClass(forclose, 'slds-show');
		$A.util.removeClass(forclose, 'slds-hide');



		var forclose = component.find("searchRes");
		$A.util.addClass(forclose, 'slds-is-close');
		$A.util.removeClass(forclose, 'slds-is-open');

		var lookUpTarget = component.find("lookupField");
		$A.util.addClass(lookUpTarget, 'slds-hide');
		$A.util.removeClass(lookUpTarget, 'slds-show');

	},
  // automatically call when the component is done waiting for a response to a server request.
    hideSpinner : function (component, event, helper) {
        var spinner = component.find('spinnerSearch');
        var evt = spinner.get("e.toggle");
        evt.setParams({ isVisible : false });
        evt.fire();
    },
 // automatically call when the component is waiting for a response to a server request.
    showSpinner : function (component, event, helper) {
        var spinner = component.find('spinnerSearch');
        var evt = spinner.get("e.toggle");
        evt.setParams({ isVisible : true });
        evt.fire();
    },

	verifyChangeLookup: function(component,event,helper){
		var oldValue = event.getParam('oldValue');
        var newValue = event.getParam('value');
		var emptyObject = {};

		//console.log('oldValue isEmptyObj ' + helper.isEmptyObj(oldValue));
		//console.log('newValue isEmptyObj ' + helper.isEmptyObj(newValue));

		if(helper.isEmptyObj(oldValue)==false && helper.isEmptyObj(newValue) == true){
			helper.clear(component,event,helper);
		}

		//
	},


	verifyChange: function(component,event,helper){

      var selectedRecord = component.get('v.selectedRecord');

      var eventIndex = event.getParam('index');

      var oldValue = event.getParam('oldValue');
			var newValue = event.getParam('value');



			if(selectedRecord!=null && selectedRecord!='' && selectedRecord!=undefined && selectedRecord!={}){

				var forclose = component.find("lookup-pill");
					 $A.util.addClass(forclose, 'slds-show');
					 $A.util.removeClass(forclose, 'slds-hide');


				var searchRes = component.find("searchRes");
					 $A.util.addClass(searchRes, 'slds-is-close');
					 $A.util.removeClass(searchRes, 'slds-is-open');

				var lookUpTarget = component.find("lookupField");
						$A.util.addClass(lookUpTarget, 'slds-hide');
						$A.util.removeClass(lookUpTarget, 'slds-show');




			}
    }
})