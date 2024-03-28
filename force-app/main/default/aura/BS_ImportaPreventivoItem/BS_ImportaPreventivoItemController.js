({
	onRadio : function(component, event, helper) {
		var listWr = component.get('v.listWr');
        var listPag = component.get('v.paginationList');
        var idPrevSelected = component.get('v.riga');
        
        for (var i = 0; i < listWr.length; i++) {
            if(listWr[i].idPreventivo != idPrevSelected.idPreventivo){
                listWr[i].bSelezionato=false;
            }
        }
        for (var i = 0; i < listPag.length; i++) {
            if(listPag[i].idPreventivo != idPrevSelected.idPreventivo){
                listPag[i].bSelezionato=false;
            }
        }
        component.set('v.prev2ImportId',idPrevSelected.idPreventivo);
        component.set('v.listWr',listWr);
        component.set('v.paginationList',listPag);
		component.set('v.bImportaBtn',false);
        helper.countRighePrev(component, event, helper);
	}
})