({
    responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBSRicProdotti"]');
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
	getProdottiList : function(component, event, helper) { // function richiamata per effettuare la callback di ricerca prodotti
		var searchFilter = component.get("v.SearchKeyWord");
		var oProductList = component.get("v.oProductList");
		var searchByLetter = component.get('v.searchByLetterVar');
        var isMetel = component.get("v.isMetel");
		console.log('getProdottiList searchFilter ' + searchFilter);
		console.log( ' listaProdotti ' + JSON.stringify(oProductList));
		console.log( ' searchByLetter ' + searchByLetter);
		//component.set("v.productList", []);
		var action = component.get("c.getProdotti");

		action.setParams({
				searchFilter : searchFilter,
				notInListProducts : oProductList,
				searchByLetter : searchByLetter,
                isMetel : isMetel
		});
		action.setCallback(this, function(response) {
        	var state = response.getState();
        	if (state === "SUCCESS") {
				var storeResponse = response.getReturnValue();

				//se non trovo prodotti mostro un messaggio not found
				if (storeResponse.length == 0) {
					component.set("v.Message", 'Nessun risultato');
                    component.set('v.disableScroll',false);
				} else {
					component.set("v.Message", '');
                    component.set('v.disableScroll',true);
				}

				component.set("v.listOfSearchRecords", storeResponse);
				component.set("v.productList", response.getReturnValue());

				/**START sezione inerente la paginazione**/
				var pageSize = component.get("v.pageSize");
				component.set("v.totalRecords", component.get("v.productList").length);
          		component.set("v.startPage", 0);
          		component.set("v.endPage", pageSize - 1);
				if(searchByLetter!='')
					component.set('v.searchByLetterVar','');
				var PagList = [];
				for(var i=0; i<pageSize; i++) {
				  if(component.get("v.productList").length> i)
				  	PagList.push(response.getReturnValue()[i]);
				}
				component.set('v.paginationList', PagList);
				/**END sezione inerente la paginazione**/
			} else if (state === "INCOMPLETE") {
				// do something
        	} else if (state === "ERROR") {
				let errors = response.getError();
				let message = 'Unknown error'; // Default error message
				// Retrieve the error message sent by the server
				if(errors && Array.isArray(errors) && errors.length > 0)
					message = errors[0].message;

				console.error(message);
			}
		});
		$A.enqueueAction(action);
	},

	goToSearchByLetter: function(component, event, helper) { // function che cerca i prodotti per start whit lettera selezionata
	//	helper.searchByLetter(component, helper);
	},

	onlyUnique: function (origArr,helper) { // elimina i duplicati dalla lista
		var newArr = [],
			origLen = origArr.length,
			found, x, y;

		for (x = 0; x < origLen; x++) {
			found = undefined;
			for (y = 0; y < newArr.length; y++) {
				if (origArr[x].Id === newArr[y].Id) {
					found = true;
					break;
				}
			}
			if (!found) {
				newArr.push(origArr[x]);
			}
		}
		return newArr;
	},

	updateCheckBoxDataTable: function (component, helper) { // aggiorna le checkbox del datatable
		console.log('updateCheckBoxDataTable ');
		var selectedRecordList = component.get("v.selectedRecordList");
		var paginationList = component.get('v.paginationList');
        console.log('selectedRecordList ' + JSON.stringify(selectedRecordList));
        console.log('paginationList ' + JSON.stringify(paginationList));

		/*var listId = [];
		for(var i in selectedRecordList){
			for(var x in paginationList){
				if(selectedRecordList[i].Id === paginationList[x].Id){
					listId.push(paginationList[x].Id);
				}
			}
		}
		component.find("paginationList").set("v.selectedRows", listId);*/

        var checkboxes = component.find("checkbox");
        //console.log('find ' + JSON.stringify(component.find("checkbox")));
        if(!checkboxes) {   // Find returns zero values when there's no items
            checkboxes = [];
        } else if(!checkboxes.length) { // Find returns a normal object with one item
            checkboxes = [checkboxes];

        }
        /*
        checkboxes
        .filter(checkbox => checkbox.get("v.value"))    // Get only checked boxes
        .forEach(checkbox => selectedRows.push(checkbox.get("v.name")));   // And get the labels
        */
        //component.set("v.selectedCities", selected);    // Set to display
        //alert('1');

        if(checkboxes.length>0){

            for(var ind in checkboxes){
                if(!this.isEmptyObj(checkboxes[ind])){
                    checkboxes[ind].set("v.value", false);
                }

            }

            if(selectedRecordList.length>0){
                //alert('2');
                for(var i in selectedRecordList){
                    //alert('3 ' + selectedRecordList[i].Id);
                    for(var ind in checkboxes){
                        var obj = checkboxes[ind];
                        //alert('is empty ' + this.isEmptyObj(obj));
                        //alert(Object.keys(obj).length === 0 && obj.constructor === Object);
                        console.log('mychck obj ' + JSON.stringify(obj));
                        if(!this.isEmptyObj(obj)){

                        console.log('mychck ' + JSON.stringify(mychck));

                        var mychck= obj.get("v.name");
                        //alert('4 '+ mychck.Id + ' ' + mychck.Name);


                            //alert('mychck ' + JSON.stringify(mychck));
                            //alert('selId' + selectedRecordList[i].Id + ' - ' + mychck.Id);
                            if(mychck !=null && mychck!= undefined && selectedRecordList[i].Id === mychck.Id){
                                //console.log(mychck.Name);
                                checkboxes[ind].set("v.value", true);
                            }
                        }
                    }
                }
            }
        }

        //alert('5');




		component.set('v.verifyInsert',true);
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

    updateSelectedProductList: function(component, event, helper){ // function richiamata dalle azioni sulle checkboxes della lista

		var paginationList = component.get('v.paginationList'); //lista prodotti restituita dalle query
		//var selectedRows = event.getParam('selectedRows'); //lista prodotti flaggati dall'elenco
		var oProductList = component.get('v.oProductList'); //lista prodotti già selezionati
		var verifyInsert = component.get('v.verifyInsert');
		//console.log('updateSelectedProductList paginationList ' + JSON.stringify(paginationList));

        var selectedRows = [], checkboxes = component.find("checkbox");
        if(!checkboxes) {   // Find returns zero values when there's no items
            checkboxes = [];
        } else if(!checkboxes.length) { // Find returns a normal object with one item
            checkboxes = [checkboxes];
        }
        checkboxes
        .filter(checkbox => checkbox.get("v.value"))    // Get only checked boxes
        .forEach(checkbox => selectedRows.push(checkbox.get("v.name")));   // And get the labels
        //component.set("v.selectedCities", selected);    // Set to display
        console.log('mychecks ' + selectedRows);



        console.log('updateSelectedProductList selectedRows '+ selectedRows);
		console.log('updateSelectedProductList oProductList '+ JSON.stringify(oProductList));
		console.log('verifyInsert ' + verifyInsert);

		if(verifyInsert){
			if(selectedRows.length>0) { // verifico se ci sono degli elementi flaggati
				console.log('righe selezionate ' + selectedRows.length);
				for(var i=0; i<selectedRows.length; i++){
					oProductList.push(selectedRows[i]);
				}

				var lostArray = [];
				for(var j = 0; j < paginationList.length; j++) {
					if (selectedRows.indexOf(paginationList[j]) == -1){
					 	lostArray.push(paginationList[j]);
					}
			  	}

				for(var j in oProductList) {
					for(var i in lostArray){
						if(oProductList[j].Id===lostArray[i].Id){
							oProductList.splice(j, 1);
					 	}
					}
				}
			} else { //tutti gli elementi della lista NON sono flaggati

				console.log('nessuna riga selezionata');
				console.log('oProductList ' + oProductList.length);
				console.log('paginationList ' + paginationList.length);

				var lostArray = [];

				for(var z in oProductList) {
					console.log('oProductList ' + oProductList[z].Id);
					for(var k in paginationList){
						if(oProductList[z].Id === paginationList[k].Id){
							var index = oProductList.indexOf(oProductList[z]);
							console.log('my index ' + index);
							if(index > -1) {
								lostArray.push(oProductList[z]);
								console.log('found ' + JSON.stringify(oProductList[z]));
							}
						}
					}
				}

				if(lostArray.length>0){
					for(var j in oProductList) {
						for(var i in lostArray){
							if(oProductList[j].Id===lostArray[i].Id){
								oProductList.splice(j, 1);
						 	}
						}
					}
				}
			}
		}
		var uniqueList = oProductList.length>0?this.onlyUnique(oProductList, helper):[];
		component.set('v.selectedRecordList',uniqueList);
		component.set('v.oProductList',uniqueList);
		component.set('v.verifyInsert',true);
		console.log('final List ' + component.get('v.oProductList'));

	},

	showSpinner : function (component, event, helper) { //mostra lo spinner in attesa della risposta dal server
		var spinner = component.find('spinner');
	    var evt = spinner.get("e.toggle");
	    evt.setParams({ isVisible : true });
	    evt.fire();
	},

	hideSpinner : function (component, event, helper) { //nasconde lo spinner dopo la risposta del server
		//console.log('hideSpinner');
	    var spinner = component.find('spinner');
	    var evt = spinner.get("e.toggle");
	    evt.setParams({ isVisible : false });
	    evt.fire();
	},

	handleComponentEvent : function(component, event, helper) { //handle event, la function scatta quando viene selezionato un record dalla lista

		console.log('handleComponentEvent');
		var selectedProductGetFromEvent = event.getParam("productByEvent");
		var selectedListOfProductGetFromEvent = event.getParam("listOfProductByEvent");
		console.log('arrived eventList ' + JSON.stringify(selectedListOfProductGetFromEvent));
		component.set("v.selectedRecord" , selectedProductGetFromEvent);
		component.set("v.selectedRecordList" , selectedListOfProductGetFromEvent);
		component.set("v.oProductList", selectedListOfProductGetFromEvent);

		this.updateCheckBoxDataTable(component, helper);

		var forclose = component.find("lookup-pill");
		  $A.util.addClass(forclose, 'slds-show');
		//$A.util.removeClass(forclose, 'slds-hide');

		//var forclose = component.find("labelafter");
		//    $A.util.addClass(forclose, 'slds-show');
		//    $A.util.removeClass(forclose, 'slds-hide');

		var forclose = component.find("searchRes");
		$A.util.addClass(forclose, 'slds-is-close');
		$A.util.removeClass(forclose, 'slds-is-open');

		var lookUpTarget = component.find("lookupField");
		//$A.util.addClass(lookUpTarget, 'slds-hide');
		$A.util.removeClass(lookUpTarget, 'slds-show');
	},

	clear :function(component,event,helper){ // evento onclick, la funzione scatta quando viene eliminato uno dei record selezionati dalla lookup
		console.log('clear');
        //console.log(event);
		var pillTarget = component.find("lookup-pill");
		var lookUpTarget = component.find("lookupField");
		//var labelafter = component.find("labelafter");


		// $A.util.addClass(labelafter, 'slds-hide');
		// $A.util.removeClass(labelafter, 'slds-show');

		// $A.util.addClass(pillTarget, 'slds-hide');
		// $A.util.removeClass(pillTarget, 'slds-show');

		$A.util.addClass(lookUpTarget, 'slds-show');
        // $A.util.removeClass(lookUpTarget, 'slds-hide');
		//component.set('v.selectedRecord', null);

		// component.set('v.paginationList', null);
		var target = event.currentTarget;
        //var target = event.getSource();
        //console.log('target ' + JSON.stringify(target));
		var dataEle = target.getAttribute("data-index"); // elemento cliccato
		var allElement = component.get("v.selectedRecordList");
		for(var i=0; i<allElement.length;i++){
			if(i == dataEle){
				// selected Item
				var group = component.get("v.selectedRecordList");
				group.splice(i, 1);
				component.set("v.selectedRecordList", group );
				component.set("v.oProductList", group );
			}
		}
        component.set("v.SearchKeyWord",null);
		component.set("v.listOfSearchRecords", null );
        component.set('v.disableScroll',false);
		this.updateCheckBoxDataTable(component, helper);
    },



})