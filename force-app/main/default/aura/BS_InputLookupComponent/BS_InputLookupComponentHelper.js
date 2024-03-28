({
	doInit : function(component,event,getInputkeyWord) {
	//	component.set('v.selectedRecord',component.get('v.quadrista'));
	},
	searchHelper : function(component,event,getInputkeyWord) {
		// call the apex class method
		var objectType =  component.get("v.objectType");
		var productFilters = component.get('v.productFilters');
		var accountMacrocatFilters = component.get('v.accountMacrocatFilters');


		var action;
		console.log('search ' + objectType+ ' ' + getInputkeyWord + ' ' + JSON.stringify(productFilters) + ' accountMacrocatFilters = ' + accountMacrocatFilters );
		if(objectType=='Account'){
			if(accountMacrocatFilters!='' && accountMacrocatFilters!=null){
				action = component.get("c.fetchAccountMacrocategoria");
				action.setParams({
					'searchKeyWord': getInputkeyWord,
					'accountMacrocatFilters' : accountMacrocatFilters
				});
			} else {
				action = component.get("c.fetchAccount");
				action.setParams({
					'searchKeyWord': getInputkeyWord,
					'mapAccountFilters' : component.get('v.mapAccountFilters')
				});
			}

		} else if(objectType=='User'){
			action = component.get("c.fetchUser");
			action.setParams({
				'searchKeyWord': getInputkeyWord,
				'allRecords': component.get('v.allRecords')
			});
		} else if(objectType=='Progetto'){
			action = component.get("c.fetchProgetto");
			action.setParams({
				'searchKeyWord': getInputkeyWord
			});
		} else if(objectType=='Product'){
			if(component.get("v.offerta")!=null){
				action = component.get("c.fetchProductFromOfferta");
				action.setParams({
					'searchKeyWord': getInputkeyWord,
					'offerta' : component.get("v.offerta")
				});
			} else {

				console.log('productFilters debug ' + productFilters);
				if(productFilters!=''){
					action = component.get("c.fetchProductFiltered");
					action.setParams({
						'productFilters': productFilters,
						'searchKeyWord': getInputkeyWord
					});
				} else {
					action = component.get("c.fetchProduct");
					action.setParams({
						'searchKeyWord': getInputkeyWord
					});
				}

			}
		}  else if(objectType=='Campaign' && component.get("v.idAccount")!=''){
            action = component.get("c.fetchCampaignTrattative");
            action.setParams({
                'searchKeyWord': getInputkeyWord,
                'idAccount': component.get('v.idAccount')
            });
        }else if(objectType=='Campaign' ){
			action = component.get("c.fetchCampaign");
			action.setParams({
				'searchKeyWord': getInputkeyWord
			}); 
		}

		// set param to method
		/*if(component.get("v.offerta")==null && productFilters==''){
			action.setParams({
				'searchKeyWord': getInputkeyWord
			});
		}*/

		// set a callBack
		action.setCallback(this, function(response) {
			var state = response.getState();
			if (state === "SUCCESS") {

			var storeResponse = response.getReturnValue();
			//console.log('response ' + JSON.stringify(storeResponse));
			// if storeResponse size is equal 0 ,display No Result Found... message on screen.
			if (storeResponse.length == 0) {
				component.set("v.Message", 'Nessun risultato');
			} else {
				component.set("v.Message", '');
			}

			// set searchResult list with return value from server.
				component.set("v.listOfSearchRecords", storeResponse);
			}

		});
		// enqueue the Action
		$A.enqueueAction(action);

	},
	isEmptyObj: function(obj) {

	    // null and undefined are "empty"
	    if (obj == null) return true;

	    // Assume if it has a length property with a non-zero value
	    // that that property is correct.
	    if (obj.length > 0)    return false;
	    if (obj.length === 0)  return true;

	    // If it isn't an object at this point
	    // it is empty, but it can't be anything *but* empty
	    // Is it empty?  Depends on your application.
	    if (typeof obj !== "object") return true;

	    // Otherwise, does it have any properties of its own?
	    // Note that this doesn't handle
	    // toString and valueOf enumeration bugs in IE < 9
	    for (var key in obj) {
	        if (hasOwnProperty.call(obj, key)) return false;
	    }

	    return true;
	},
	// function for clear the Record Selaction
    clear :function(component,event,helper){

		var pillTarget = component.find("lookup-pill");
		var lookUpTarget = component.find("lookupField");
		var labelafter = component.find("labelafter");
		console.log('this is clear');

		$A.util.addClass(labelafter, 'slds-hide');
		$A.util.removeClass(labelafter, 'slds-show');

		$A.util.addClass(pillTarget, 'slds-hide');
		$A.util.removeClass(pillTarget, 'slds-show');

		$A.util.addClass(lookUpTarget, 'slds-show');
		$A.util.removeClass(lookUpTarget, 'slds-hide');

		component.set("v.SearchKeyWord",null);
		component.set("v.listOfSearchRecords", null );
		component.set("v.selectedRecord" , null);
		var typeOfObject = component.get('v.objectType');
        var bStampaPreventivo = component.get('v.bStampaPreventivo');
		if(typeOfObject=='Account'){
            if(component.get('v.simpleNewCC')!=null){
                component.set('v.simpleNewCC.Z_Account__c','');
            }
            else{
                component.set('v.selectedAccount',null);
            }

		}
		if(typeOfObject=='User'){
            if(component.get('v.simpleNewCC')!=null){
                component.set('v.simpleNewCC.Z_Utente__c','');
            }
            if(component.get('v.simpleNewProject')!=null){
                component.set('v.simpleNewProject.Z_ACD_KAP__c','');
            }

		}
		if(typeOfObject=='Progetto'){
			component.set('v.simpleNewCC.Z_Progetto__c','');
		}
		if(typeOfObject=='Product'){
			if(component.get('v.oli')!=null){
				component.set('v.oli.Product2Id','');
			}
			else if(component.get('v.offerta')!=null){
				component.set('v.selectedProduct',{});

			}

		}
		if(typeOfObject=='Campaign'){
		    if(component.get('v.oli') != null && component.get('v.oli') != undefined){//BICSWITHON POC4
			    component.set('v.oli.Promozione__c','');
			}
		}
	},
})