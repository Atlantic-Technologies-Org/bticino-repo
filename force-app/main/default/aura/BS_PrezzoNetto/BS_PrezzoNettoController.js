({
	doInit : function(component, event, helper) {        
        helper.retrieveOfferta(component); 
        helper.retrieveListGruppi(component);
        helper.retrieveListProdWr(component);

    },
    salva : function(component, event, helper){
        helper.save(component);
    },
    salvaProd : function(component,event,helper){
        helper.saveProd(component);
    },
    onMultiSelectChange: function(component) {
        var selectCmp = component.find("InputSelectMultiple");
        var listaSemiColumn = selectCmp.get("v.value");
        var groupSelectedName = listaSemiColumn.split(";");
        component.set("v.listSelectedGruppi",groupSelectedName);
        component.set("v.countSelGruppi",groupSelectedName.length);
        if(groupSelectedName == ''){
            component.set("v.countSelGruppi",0);
        }

    },
    /*paginationListChange: function(component, event, helper) { // function che scatta ogni volta che viene modificata la lista presente nella tabella di visualizzazione
        //component.set("v.selectedRecordList",component.get("v.oProductList"));
        helper.updateCheckBoxDataTable(component, helper);
    },*/
    handleComponentEvent : function(component, event, helper) {


        // get the selected Account record from the COMPONETN event
        var selectedProductGetFromEvent = event.getParam("productByEvent");
        var typeOfObject = event.getParam("typeOfObject");

        if(typeOfObject=='Product'){
            component.set("v.selectedProduct" , selectedProductGetFromEvent);
            component.set("v.selectedProductIdFromOfferta",selectedProductGetFromEvent.Id);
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
    overRender : function(component,event,helper){
        helper.responsiveCSSBS(component, event, helper);
    },
    search : function(component,event,helper){
        //helper.retrieveProdInGroup(component);
        console.log('MIRKO INIZIO SEARCH');
        helper.retrieveProdInGroupWr(component);
        console.log('MIRKO FINE SEARCH');
    },
	verifyChangeProduct: function(component,event,helper){
        console.log('###MIRKO:::verifyChangeProduct');
		var selProd = component.get('v.selectedProduct');
        if(selProd.Name==null || selProd.Name=='' ){
			component.set('v.selectedProductIdFromOfferta','');
            var listaIniziale = component.get('v.listProdIniWr');
            var listaProdWrScelti = component.get('v.listProdWr');

            for (var i = 0; i < listaIniziale.length; i++) {
                for (var j = 0; j < listaProdWrScelti.length; j++) {
                    if(listaIniziale[i].idProdotto == listaProdWrScelti[j].idProdotto){
                        listaIniziale[i].bPrezzoNetto = listaProdWrScelti[j].bPrezzoNetto;
                        listaIniziale[i].bModificato = listaProdWrScelti[j].bModificato;
                    }
                }
            }
            
            
            var pageSize = component.get("v.pageSize");
            component.set("v.totalRecords", component.get("v.listProdIniWr").length);
            component.set("v.startPage", 0);
            component.set("v.endPage", pageSize - 1);
            var PagList = [];
            for(var i=0; i<pageSize; i++) {
                if(component.get("v.listProdIniWr").length> i)
                    PagList.push(component.get("v.listProdIniWr")[i]);
                
            }
            component.set('v.paginationList', PagList);            
			component.set('v.listProdWr',listaIniziale);
		}
    },
    verifyFirstOption : function(component,event,helper){
        console.log('###MIRKO:::verifyFirstOption');
        component.set('v.bSelect',true);
        component.set('v.bChoice',true);
		component.set('v.listSelectedGruppi',[]);
		component.set('v.countSelGruppi',0);
        component.set('v.selectedProductIdFromOfferta','');
        component.set('v.rigaList',[]);
    },


	changeEditedList: function(component,event,helper){
    alert(JSON.stringify(component.get('v.editedList')));

	},

})