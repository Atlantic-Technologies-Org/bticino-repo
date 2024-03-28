({
	responsiveCSSBS : function(component, event, helper) {
		var responsiveTableBS = document.querySelector('[aria-label="responsiveTableBS"]');
		console.log(responsiveTableBS);
		console.log(JSON.stringify(responsiveTableBS));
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
	retrieveOfferta : function(component){
		var helper = this;
		var getOffertaAction = component.get('c.getOfferta');
		var recId = component.get('v.recordId');
		getOffertaAction.setParams({parameterId : recId});
		getOffertaAction.setCallback(component, function (result) {
			var state = result.getState();
			if (state === "SUCCESS") {
				var offerta = result.getReturnValue();
				component.set("v.offerta", offerta);
				if(offerta!=null & offerta.Opportunity__r!=null)//MRigamonti 30/05/2019 fix Cannot read property 'RecordType' of undefined
					component.set("v.recordTypeOfferta",offerta.Opportunity__r.RecordType.Name);
				var recordType = component.get("v.recordTypeOfferta");
				if(recordType == 'Opportunità Veloce'){
					component.set("v.bValidRecordType",false);
				}
			}
			else if (state === "INCOMPLETE") {
				console.log("Operation Incomplete");
				// do something
			}
			else if(state === "ERROR"){
				var errors = result.getError();
				if (errors) {

				} else {
					console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(getOffertaAction);

	},
	retrieveListGruppi: function(component){
		var helper = this;
		var getGruppiAction = component.get('c.getGruppi');
		var recId = component.get('v.recordId');
		getGruppiAction.setParams({parameterId : recId});
		getGruppiAction.setCallback(component, function (result) {
			var state = result.getState();
			if (state === "SUCCESS") {
				var gruppiPicklist = result.getReturnValue();
				component.set("v.listGruppi", gruppiPicklist);
				console.log('MIRKO:::listGruppi:::'+gruppiPicklist);
			}
			else if (state === "INCOMPLETE") {
				console.log("Operation Incomplete");
				// do something
			}
			else if(state === "ERROR"){
				var errors = result.getError();
				if (errors) {

				} else {
					console.log("Unknown error");
				}
			}
		});
		$A.enqueueAction(getGruppiAction);
	},
	saveProd : function(component){
		var helper = this;
		var action = component.get('c.updatePrevForProduct');
		var recId = component.get('v.recordId');
		var listProdWr = component.get('v.listProdWr');
		var listProdUpd = [];
		for (var j = 0; j < listProdWr.length; j++) {
			if((listProdWr[j].bModificato)==true){
				listProdUpd.push(listProdWr[j]);
			}
			else {
				for(var i = 0; i < listProdWr[j].lstRighe.length; i++) {
					if((listProdWr[j].lstRighe[i].bModificato)==true){
						listProdUpd.push(listProdWr[j]);
						break;
					}
				}
			}
		}
		console.log('##MIRKO:::listProdUpd::'+JSON.stringify(listProdUpd));
		if(listProdUpd.length > 0){
			action.setParams({parameterId:recId, listProdWr:listProdUpd});
			action.setCallback(component, function (result) {
				var state = result.getState();
				console.log('##MIRKO::state::'+state);
				if (component.isValid() && state === "SUCCESS") {
					$A.get('e.force:refreshView').fire();
					$A.get("e.force:closeQuickAction").fire();
				}
				else if (state === "INCOMPLETE") {
					console.log("Operation Incomplete");
					// do something
				}
 				else if (state === "ERROR") {
					var errors = result.getError();
				}

			});
			$A.enqueueAction(action);
		}
		else{
			component.set('v.messaggioErrore','Nessun Cambiamento Apportato');
		}
	},
	save : function(component){
		var helper = this;
		var action = component.get('c.updateAllPrev');
		var recId = component.get('v.recordId');
		var bUdp = component.get('v.bChoice');
		var prodId = component.get('v.selectedProductIdFromOfferta');
		var listGroupSelected = component.get('v.listSelectedGruppi');
		var sType = component.get('v.firstOpzione');
		action.setParams({parameterId:recId, bUpd:bUdp, strGroup:listGroupSelected, prodId:prodId, sType:sType});
		action.setCallback(component, function (result) {
			var state = result.getState();
			console.log('##MIRKO::state::'+state);
			if (component.isValid() && state === "SUCCESS") {
				$A.get('e.force:refreshView').fire();
				$A.get("e.force:closeQuickAction").fire();
			}
			else if (state === "INCOMPLETE") {
				console.log("Operation Incomplete");
				// do something
			}
			else if (state === "ERROR") {
				var errors = result.getError();
				console.log('##MIRKO:::errors::'+JSON.stringify(errors));
				if (errors) {

				}
				else{

					console.log("Unknown error");
				}
			}

		});
		$A.enqueueAction(action);
	},
	retrieveListProdWr : function(component){
		var helper = this;
		var action = component.get('c.getRigheProdDistinct');
		var recId = component.get('v.recordId');
		action.setParams({parameterId:recId});
		action.setCallback(component, function (result) {
			var state = result.getState();
			if (state === 'SUCCESS') {
				console.log('SUCCESSONE');
				console.log('SUCCESSONE');
				var listProds = result.getReturnValue();
				var listIni = result.getReturnValue();
				var listDefault = result.getReturnValue();
				
				component.set('v.listProdWr',listProds);
				component.set('v.listProdIniWr',listIni);
				component.set('v.listProdDefaultWr',listDefault);
				
				/**START sezione inerente la paginazione**/
				var pageSize = component.get("v.pageSize");
				component.set("v.totalRecords", component.get("v.listProdIniWr").length);
		  		component.set("v.startPage", 0);
		  		component.set("v.endPage", pageSize - 1);
				var PagList = [];
				for(var i=0; i<pageSize; i++) {
				  if(component.get("v.listProdIniWr").length> i)
				  	PagList.push(result.getReturnValue()[i]);
				}
				component.set('v.paginationList', PagList);
				
				console.log('PAGINAZIONE::pageSize::'+pageSize);
				console.log('PAGINAZIONE::totalRecords::'+component.get("v.listProdIniWr").length);
				console.log('PAGINAZIONE::startPage::'+component.get("v.startPage"));  
				console.log('PAGINAZIONE::endPage::'+component.get("v.endPage")); 
				console.log('PAGINAZIONE::paginationList::'+component.get('v.paginationList')); 
				
				
				/**END sezione inerente la paginazione**/                
				
				//var copia = Object.assign({}, obj);
				//component.set('v.listProdDefaultWr',Object.assign({}, component.get('v.listProdIniWr')));


			}else if(state === "INCOMPLETE"){
				console.log('INCOMPLETONE');
			}else if(state === "ERROR"){
				var errors = result.getError();
				console.log('AAA:::'+JSON.stringify(errors));
			}
		});
		$A.enqueueAction(action);

	},
	retrieveProdInGroupWr: function(component){
		var listaProdWrScelti = component.get('v.listProdWr');
		var prodId = component.get('v.selectedProductIdFromOfferta');
		console.log('listaProdWrScelti: '+listaProdWrScelti);
		if(listaProdWrScelti==null) {
			component.set('v.listProdIniWr', component.get("v.listProdWr"));
			component.set('v.paginationList', component.get("v.listProdIniWr"));
		}
		else {
			for (var i = 0; i < listaProdWrScelti.length; i++) {
				if(listaProdWrScelti[i].idProdotto == prodId){
					component.set("v.listProdWr", listaProdWrScelti[i]);
					component.set("v.paginationList", listaProdWrScelti[i]);
				}
			}
		}

		// var helper = this;
		// var action = component.get('c.getRigheProdWr');
		// var listaProdWrScelti = component.get('v.listProdWr');
		// var recId = component.get('v.recordId');
		// var prodId = component.get('v.selectedProductIdFromOfferta');
		// var bScelta=false;
		// var bModificato=false;
		// for (var i = 0; i < listaProdWrScelti.length; i++) {
		// 	if(listaProdWrScelti[i].idProdotto == prodId){
		// 		bScelta = listaProdWrScelti[i].bPrezzoNetto;
		// 		bModificato = listaProdWrScelti[i].bModificato;
		// 	}
		// }

		// //action.setParams({parameterId : recId , prodId : prodId});
		// action.setParams({parameterId : recId , prodId : prodId, bScelta : bScelta, bModificato : bModificato});
		// action.setCallback(component, function (result) {
		// 	var state = result.getState();
		// 	if (state === "SUCCESS") {
		// 		component.set("v.listProdWr", result.getReturnValue());
		// 		component.set('v.paginationList', result.getReturnValue());
		// 		/*var pageSize = component.get("v.pageSize");
		// 		component.set("v.totalRecords", component.get("v.listProdIniWr").length);
		// 		component.set("v.startPage", 0);
		// 		component.set("v.endPage", pageSize - 1);
		// 		var PagList = [];
		// 		for(var i=0; i<pageSize; i++) {
		// 			if(component.get("v.listProdIniWr").length> i)
		// 				PagList.push(result.getReturnValue()[i]);
		// 		}
		// 		component.set('v.paginationList', PagList);*/
		// 	}
		// 	else if (state === "INCOMPLETE") {
		// 		console.log("Operation Incomplete");

		// 	}
		// 	else if (state === "ERROR") {
		// 		var errors = result.getError();
		// 		console.log('###MIRKO::search::'+JSON.stringify(errors));
		// 	}
		// });
		// $A.enqueueAction(action);
	}

})