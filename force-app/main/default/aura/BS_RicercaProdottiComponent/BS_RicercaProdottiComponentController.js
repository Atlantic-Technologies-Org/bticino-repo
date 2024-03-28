({
	doInit : function(component, event, helper) {
		component.set('v.columns', [
			{label: 'Nome', fieldName: 'Name', type: 'text'},
			{label: 'Codice Prodotto', fieldName: 'ProductCode'}
	 	]);
		component.set('v.verifyInsert',true);
		//helper.getProdottiList(component, event, helper);
	},

	reDoInit: function(component, event, helper) { // pulsante ricarica prodotti
		console.log('sccatto');
		component.set("v.SearchKeyWord",null);
		component.set("v.listOfSearchRecords", null );
		component.set('v.verifyInsert',true);
		helper.getProdottiList(component, event, helper);
	},

	render : function(component, event, helper) {
	    var ret = this.superRender();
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
	    return ret;
	},

	changeMetel: function(component,event,helper){
		var isChecked = component.get("v.isMetel");
		var SearchKeyWord = component.get('v.SearchKeyWord');
        console.log("§§§checked: "+isChecked);
		if(SearchKeyWord!= '' && SearchKeyWord!= null && SearchKeyWord.length>4){
			var forOpen = component.find("searchRes");
			$A.util.addClass(forOpen, 'slds-is-open');
			$A.util.removeClass(forOpen, 'slds-is-close');
			component.set('v.verifyInsert',false);
			
			helper.getProdottiList(component, event, helper);
		}


    },

    overRender : function(component,event,helper){
    	helper.responsiveCSSBS(component, event, helper);
    },
	goToSearchByLetter: function(component, event, helper) { // function che cerca i prodotti per start whit lettera selezionata
		component.set('v.searchByLetterVar',event.target.id);
		helper.getProdottiList(component, event, helper);
	},

	paginationListChange: function(component, event, helper) { // function che scatta ogni volta che viene modificata la lista presente nella tabella di visualizzazione
		//component.set("v.selectedRecordList",component.get("v.oProductList"));
		helper.updateCheckBoxDataTable(component, helper);
	},

	updateSelectedProductList: function(component, event, helper){ // function richiamata dalle azioni sulle checkboxes della lista
		helper.updateSelectedProductList(component, event, helper);
	},

	goToConfiguraRichiestaProdotti : function (component, event, helper) {
		if(component.get('v.originComponent')!=''){
			component.set('v.verifyProducts',true);
		} else {
			component.set('v.viewComponent',2);
			component.set('v.from1to2',true);
		}


	},

	/**START funzioni inerenti la ricerca dei prodotti**/

	keyPressController : function(component, event, helper) { //evento onchange, la funzione scatta quando viene effettuato un input nella lookup di ricerca dei prodotti
		console.log('keyPressController');
    	var getInputkeyWord = component.get("v.SearchKeyWord");
		if(getInputkeyWord.length > 4 ){
			var forOpen = component.find("searchRes");
		 	$A.util.addClass(forOpen, 'slds-is-open');
		 	$A.util.removeClass(forOpen, 'slds-is-close');
			component.set('v.verifyInsert',false);
			helper.getProdottiList(component, event, helper);
			/*
			window.setTimeout( //aggiungo delay perchè, quando si digita velocemente, le risposte lato server potrebbero arrivare in un ordine diverso
		        $A.getCallback(function() {
					component.set('v.verifyInsert',false);
					helper.getProdottiList(component, event, helper);
				}), 800
		    );
			*/
		} else {

			//console.log('before ' + JSON.stringify(component.get("v.productList")));


				component.set('v.disableScroll',false);
				component.set("v.listOfSearchRecords", null );
				if(component.get("v.productList")!= null && component.get("v.productList").length < 1){
					component.set("v.productList", null);
				}
				//component.set('v.paginationList', null);
				var forclose = component.find("searchRes");
				$A.util.addClass(forclose, 'slds-is-close');
				$A.util.removeClass(forclose, 'slds-is-open');

				//console.log('after ' + component.get("v.productList"));



		}
	},

	clear :function(component,event,helper){ // evento onclick, la funzione scatta quando viene eliminato uno dei record selezionati dalla lookup
		helper.clear(component,event,helper);
    },

  	handleComponentEvent : function(component, event, helper) { //handle event, la function scatta quando viene selezionato un record dalla lista
		helper.handleComponentEvent(component, event, helper);
	},

	hideSpinner : function (component, event, helper) { //nasconde lo spinner dopo la risposta del server
		helper.hideSpinner(component, event, helper);
	},

	showSpinner : function (component, event, helper) { //mostra lo spinner in attesa della risposta dal server
		helper.showSpinner(component, event, helper);
	},

	/**END funzioni inerenti la ricerca dei prodotti**/


})