({
	formatHelper: function (component, valueRow, idRow){
		var oliList= component.get('v.newOLIList');
		var oliFormattedList = [];
		console.log('formatHelper ' + idRow + ' ' + valueRow);

        var mapOliList = component.get('v.mapOliList');//BICSWITCHON
		for(var ind in oliList){
			if(oliList[ind].ScontoBase__c==valueRow && !this.isEmpty(valueRow) && idRow.includes('scontoBase')){
				oliList[ind].ScontoBase__c = Number(valueRow);
				console.log('oliList[ind].ScontoBase__c ' + oliList[ind].ScontoBase__c);

			} else if(oliList[ind].ScontoFinale__c==valueRow && !this.isEmpty(valueRow) && idRow.includes('scontoFinale')){
				oliList[ind].ScontoFinale__c = Number(valueRow);
				 console.log('oliList[ind].ScontoFinale__c ' + oliList[ind].ScontoFinale__c);
			}
			oliFormattedList.push(oliList[ind]);
			mapOliList[oliList[ind].Id] = oliList[ind].Canale_di_Vendita__c;//BICSWITCHON

		}

		component.set('v.newOLIList',oliFormattedList);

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
   }
})