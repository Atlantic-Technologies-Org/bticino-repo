({
	 selectRecord : function(component, event, helper){
    // get the selected Account from list
      var getSelectRecord = component.get("v.oSingleRec");
    // call the event
      var compEvent = component.getEvent("oSelectedEntityEvent");
    // set the Selected Account to the event attribute.
	var objectType = component.get('v.objectType');
	var accountMacrocatFilters = component.get('v.accountMacrocatFilters');
	if(objectType=='Account'){
		getSelectRecord.sobjectType='Account';
		compEvent.setParams({"accountByEvent" : getSelectRecord });
		compEvent.setParams({"accountMacrocatFilters" : accountMacrocatFilters });
	} else if(objectType=='Progetto'){
		getSelectRecord.sobjectType='Z_Progetto__c';
		compEvent.setParams({"progettoByEvent" : getSelectRecord });
	} else if(objectType=='User'){
		getSelectRecord.sobjectType='User';
		compEvent.setParams({"userByEvent" : getSelectRecord });
	} else if(objectType=='Product'){
		getSelectRecord.sobjectType='Product2';
		compEvent.setParams({"productByEvent" : getSelectRecord });
	} else if(objectType=='Campaign'){
		getSelectRecord.sobjectType='Campaign';
		compEvent.setParams({"campaignByEvent" : getSelectRecord });
	}
	compEvent.setParams({"typeOfObject" : objectType });
	console.log('selezionato ' + JSON.stringify(getSelectRecord) + ' ' + objectType)

    // fire the event

    compEvent.fire();
    },

		selectPromo : function(component, event, helper){
		 // get the selected Account from list
			 var getSelectPromo = component.get("v.oPromo");
		 // call the event
			 var compEvent = component.getEvent("oSelectedPromoEvent");
		 // set the Selected Account to the event attribute.
					compEvent.setParams({"promoByEvent" : getSelectPromo });
		 // fire the event

					compEvent.fire();
					console.log('fire ' + getSelectPromo)
		 },
})