({
	doInit : function(component, event, helper) {

		var actionPrevFiles = component.get("c.retrievePreventiviAndFiles");
		actionPrevFiles.setParams({"recordId": component.get("v.recordId")});
        actionPrevFiles.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
				var preventiviAndDocsList = response.getReturnValue();
                //component.set('v.preventiviAndDocsList',preventiviAndDocsList);

				var preventiviAndDocsListAttr = [];

				for(var i = 0; i<Object.keys(preventiviAndDocsList).length; i++){
					var myObject = {};

					var prevString = Object.keys(preventiviAndDocsList)[i];
					//var arrayPreventivo = prevString.split(":");
					console.log('prevString ' + prevString);

					//[Z_Offerta__c (Name:Complesso Residenziale Le Vignole, Z_Tipo__c:Generico, Z_Stato__c:Elaborata, Z_TotNettoIQ__c:4064.35, Id:a280Q000000zACLQA2, ContentDocumentLinks:common.api.soap.wsdl.QueryResult@1)]

					var keyValue = prevString.replace('[Z_Offerta__c (','').replace(')]','');
					keyValue = keyValue.split(', ');
					var pr = {};
					keyValue.forEach(function(property) {
						var prsplit = property.split(':');
						pr[prsplit[0]] = prsplit[1];
					});


					myObject.preventivo = pr;
					myObject.listaDocs = Object.values(preventiviAndDocsList)[i];
					preventiviAndDocsListAttr.push(myObject);
					console.log('prev string ' + Object.keys(preventiviAndDocsList)[i]);
					console.log('prev obj 1 ' + pr);
						console.log('prev obj 2 ' + JSON.stringify(pr));
				}

				component.set('v.preventiviAndDocsList',preventiviAndDocsListAttr);
				//console.log(JSON.stringify(component.get('v.preventiviAndDocsList')));

			} else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                  conosle.log('error ' + JSON.stringify(errors));
                }
            }
        });
        $A.enqueueAction(actionPrevFiles);

		var action = component.get("c.getOptyFiles");
        action.setParams({"recordId": component.get("v.recordId")});
        action.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                console.log('success');
              	component.set('v.docList',response.getReturnValue());

            }else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                  conosle.log('error ' + JSON.stringify(errors));
                }
            }
        });
        $A.enqueueAction(action);

        var actionRT = component.get("c.getMapRecordType");
        actionRT.setCallback(this, function(response) {
            var state = response.getState();
            if(state === "SUCCESS") {
                console.log('success');
              	component.set('v.idAllRT',response.getReturnValue());
                helper.setRecordType(component, event, helper);

            }else if (state === "ERROR"){
                var errors = response.getError();
                if(errors) {
                  conosle.log('error ' + JSON.stringify(errors));
                }
            }
        });
        $A.enqueueAction(actionRT);
        console.log('test');
        console.log('test ' + JSON.stringify(component.get('v.opty')));
	},
	// automatically call when the component is done waiting for a response to a server request.
	  hideSpinner : function (component, event, helper) {
		  var spinner = component.find('spinnerSearch');
		   $A.util.toggleClass(spinner, "slds-hide");
		 /* var evt = spinner.get("e.toggle");
		  evt.setParams({ isVisible : false });
		  evt.fire();*/
	  },
   // automatically call when the component is waiting for a response to a server request.
	  showSpinner : function (component, event, helper) {
		  var spinner = component.find('spinnerSearch');
		   $A.util.toggleClass(spinner, "slds-show");
		 /* var evt = spinner.get("e.toggle");
		  evt.setParams({ isVisible : true });
		  evt.fire();*/
	  },

	overRender : function(component,event,helper){
    	helper.responsiveCSSBS(component, event, helper);
    },
	handleSuccess: function(component,event,helper){
		component.set('v.errorMessage','');
		var selectedDocList = component.get('v.selectedDocList');
		var selectedPreventiviList = component.get('v.selectedPreventiviList');
		var selectedDocPrevList = component.get('v.selectedDocPrevList');
		var fields = event.getParams().response;
		console.log('fields ' + JSON.stringify(fields));
		console.log('docList ' + JSON.stringify(selectedDocList));
		console.log('prevList ' + JSON.stringify(selectedPreventiviList));
		console.log('docPrevList ' + JSON.stringify(selectedDocPrevList));
		if((selectedDocList!=undefined && selectedDocList.length>0) || (selectedPreventiviList!=undefined && selectedPreventiviList.length>0)){

			var listOfPrevsDocs = [];
			if(selectedDocPrevList!=undefined && selectedDocPrevList.length>0 ){
				for(var x in selectedPreventiviList){
					for(var y in selectedDocPrevList){
						if(selectedDocPrevList[y].LinkedEntityId==selectedPreventiviList[x].Id){
							listOfPrevsDocs.push(selectedDocPrevList[y]);
						}
					}
				}
			}

			//start
			var action = component.get("c.clonaTotalOpty");
	        action.setParams({"recordId": fields.id,"docList":selectedDocList,"preventiviList":selectedPreventiviList,"docPrevsList":listOfPrevsDocs,"oldId":component.get('v.recordId'),"nameRT":component.get('v.nameRT')});
	        action.setCallback(this, function(response) {
	            var state = response.getState();
	            if(state === "SUCCESS") {
					var isFuture = response.getReturnValue();
					component.set('v.isFutureCreation',isFuture);
					var messageIsFuture = "/"+fields.id;
					component.set('v.messageIsFuture',messageIsFuture);
	                console.log('success');
					if(!isFuture){
						var sObjectEvent = $A.get("e.force:navigateToSObject");
						sObjectEvent.setParams({
							"recordId": fields.id
						})
						sObjectEvent.fire();
					} else {
						component.set('v.loaded',true);
					}
				 } else if (state === "ERROR"){
	                var errors = response.getError();
					component.set('v.loaded',true);



	                if(errors) {
						if (errors[0] && errors[0].message) {
							 component.set('v.errorMessage',errors[0].message);

	                    }
	                } else {
						 component.set('v.errorMessage','Si è verificato un errore sconosciuto. Contatta l\'amministratore di sistema');

                	}
	            }
	        });
	        $A.enqueueAction(action);
			//end
		} else{
			var action = component.get("c.setIdtoclone");
	        action.setParams({"newId": fields.id,"oldId":component.get('v.recordId'), "nameRT":component.get('v.nameRT')});
	        action.setCallback(this, function(response) {
	            var state = response.getState();
	            if(state === "SUCCESS") {
					var sObjectEvent = $A.get("e.force:navigateToSObject");
					sObjectEvent.setParams({
						"recordId": fields.id
					})
					sObjectEvent.fire();
				 } else if (state === "ERROR"){
	                var errors = response.getError();




	                if(errors) {
						if (errors[0] && errors[0].message) {
							 component.set('v.errorMessage',errors[0].message);

	                    }
	                } else {
						 component.set('v.errorMessage','Si è verificato un errore sconosciuto. Contatta l\'amministratore di sistema');

                	}
	            }
	        });
	        $A.enqueueAction(action);

			//fields.Id > Id opty appena clonata.
			// component.get('v.recordId') id dell'opty originale


		}





	 //  component.find("form").submit(fields);
    },
	salvaForm: function(component,event,helper){
		component.set('v.step','salva');
		component.set('v.loaded',false);
		//alert('verify');
	},
	verifyFields: function(component,event,helper){
		component.set('v.step','verify');

		//alert('verify');
	},

	handleSubmit: function(component,event,helper){
		// alert('submit ' + component.get('v.step'));
		var fields = event.getParams();
        console.log('fields ' + JSON.stringify(fields));

		 if(component.get('v.step')=='verify'){
			event.preventDefault(); // stop form submission
            var opty = component.get('v.opty'); 

			if(opty.RecordTypeDevName__c.includes('Vendita_al_banco') &&  (fields.fields.Z_GGRiferimento__c == null || fields.fields.Z_GGRiferimento__c == undefined || fields.fields.Z_GGRiferimento__c == '' ) ){
			    let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({title: 'Errore', mode: 'sticky', message: 'Il GG punto vendita è obbligatorio', type: 'ERROR'});
                toastEvent.fire();
            }else if(opty.RecordTypeDevName__c.includes('Promo') &&  (fields.fields.Z_GGRiferimento__c == null || fields.fields.Z_GGRiferimento__c == undefined || fields.fields.Z_GGRiferimento__c == '' || fields.fields.Campagna_promozionale__c == null || fields.fields.Campagna_promozionale__c == undefined || fields.fields.Campagna_promozionale__c == '') ){
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({title: 'Errore', mode: 'sticky', message: 'I campi GG punto vendita e campagna promozionale sono obbligatori', type: 'ERROR'});
                toastEvent.fire();
            }else if(opty.RecordTypeDevName__c.includes('Lavoro') &&  (fields.fields.Stato__c == null || fields.fields.Stato__c == undefined || fields.fields.Stato__c == '') ){
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({title: 'Errore', mode: 'sticky', message: 'Il campo Stato è obbligatorio', type: 'ERROR'});
                toastEvent.fire();
            }else if(opty.RecordTypeDevName__c.includes('Lavoro') &&  (fields.fields.NumeroUnitaImmobiliari__c == null || fields.fields.NumeroUnitaImmobiliari__c == undefined || fields.fields.NumeroUnitaImmobiliari__c == '') && fields.fields.Mercato__c=='RESIDENZIALE'){
                let toastEvent = $A.get("e.force:showToast");
                toastEvent.setParams({title: 'Errore', mode: 'sticky', message: 'Il campo N# unità immobiliari è obbligatorio', type: 'ERROR'});
                toastEvent.fire();
            }else{

                var divForm = component.find('divForm');
                $A.util.removeClass(divForm, 'slds-show');
                $A.util.addClass(divForm, 'slds-hide');
                var divOptyDocs = component.find('divOptyDocs');
                $A.util.removeClass(divOptyDocs, 'slds-show');
                $A.util.addClass(divOptyDocs, 'slds-hide');

                var divPreventivi = component.find('divPreventivi');
                $A.util.removeClass(divPreventivi, 'slds-hide');
                $A.util.addClass(divPreventivi, 'slds-show');

                var divSalva = component.find('divSalva');
                $A.util.removeClass(divSalva, 'slds-hide');
                $A.util.addClass(divSalva, 'slds-show');
            }
		 }
	 },

	goToStep1 : function(component,event,helper){
		var divForm = component.find('divForm');
		$A.util.removeClass(divForm, 'slds-hide');
		$A.util.addClass(divForm, 'slds-show');
		var divOptyDocs = component.find('divOptyDocs');
		$A.util.removeClass(divOptyDocs, 'slds-hide');
		$A.util.addClass(divOptyDocs, 'slds-show');

		var divPreventivi = component.find('divPreventivi');
		$A.util.removeClass(divPreventivi, 'slds-show');
		$A.util.addClass(divPreventivi, 'slds-hide');

		var divSalva = component.find('divSalva');
		$A.util.removeClass(divSalva, 'slds-show');
		$A.util.addClass(divSalva, 'slds-hide');


    },

	goToStep2 : function(component,event,helper){

		console.log('recordUi' + JSON.stringify(recordUi));
		var divForm = component.find('divForm');
		$A.util.removeClass(divForm, 'slds-show');
		$A.util.addClass(divForm, 'slds-hide');
		var divOptyDocs = component.find('divOptyDocs');
		$A.util.removeClass(divOptyDocs, 'slds-show');
		$A.util.addClass(divOptyDocs, 'slds-hide');

		var divPreventivi = component.find('divPreventivi');
		$A.util.removeClass(divPreventivi, 'slds-hide');
		$A.util.addClass(divPreventivi, 'slds-show');

		var divSalva = component.find('divSalva');
		$A.util.removeClass(divSalva, 'slds-hide');
		$A.util.addClass(divSalva, 'slds-show');


    },

	handleError: function(component, event) {
        var fields = event.getParams();
        console.log('fields ' + JSON.stringify(fields));
		component.set('v.loaded',true);
		var divForm = component.find('divForm');
		$A.util.removeClass(divForm, 'slds-hide');
		$A.util.addClass(divForm, 'slds-show');
		var divOptyDocs = component.find('divOptyDocs');
		$A.util.removeClass(divOptyDocs, 'slds-hide');
		$A.util.addClass(divOptyDocs, 'slds-show');

		var divPreventivi = component.find('divPreventivi');
		$A.util.removeClass(divPreventivi, 'slds-show');
		$A.util.addClass(divPreventivi, 'slds-hide');

		var divSalva = component.find('divSalva');
		$A.util.removeClass(divSalva, 'slds-show');
		$A.util.addClass(divSalva, 'slds-hide');
	},
	goToSetRecordType: function(component, event, helper) {
        helper.setRecordType(component, event, helper);
        component.set('v.rtOpty',component.get('v.opty.RecordTypeDevName__c'));
        console.log('v.opty.RecordTypeDevName__c ' + component.get('v.opty.RecordTypeDevName__c'));
    }


})