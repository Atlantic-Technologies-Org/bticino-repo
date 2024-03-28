({
	verifyCheck : function(component, event, helper) {
		var bChoice = component.get('v.bChoiceRiga');
        console.log('MIRKO::verifyCheck on Row::bChoice: '+bChoice);
        component.set('v.bModifyRigaWr',true);
        component.set('v.riga.bPrezzoNetto',bChoice);
        component.set('v.riga.bModificato',true);
        console.log('MIRKO::verifyCheck on Row::bModifyRigaWr: '+component.get('v.bModifyRigaWr'));

        var riga = component.get('v.riga');
        console.log('MIRKO::verifyCheck on Row::riga'+riga);
        if(!bChoice)
            riga.PrezzoNetto = riga.ListinoRR;
        component.set('v.riga',riga);
	},
    verifyCheckSingleRow : function(component, event, helper) {
        console.log('MIRKO::verifyCheckSingleRow on Riga::');
        
        component.set('v.bModifyRigaWr',true);
        component.set('v.riga.bModificato',true);
        
        var riga = component.get('v.riga');
        if(!riga.bPrezzoNetto)
            riga.PrezzoNetto = riga.ListinoRR;
        component.set('v.riga',riga);
        //var mirko = component.get('v.riga.bModificato');
        //console.log('MIRKO::verifyCheckSingleRow::mirko::'+mirko);
        
        //var simone = component.get('v.riga.bModificato');
        //console.log('MIRKO::verifyCheckSingleRow::simone::'+simone);
        
	}/*,
	changeRigaPN : function(component, event, helper) {
        var riga = component.get('v.riga');
		var valueCheck = component.find('chkPN').get('v.value');
		alert('valuecheck ' + valueCheck);
		alert(component.get('v.riga.bPrezzoNetto'));
        alert(component.get('v.riga.bModificato'));
		var editedList = [];
		editedList.push(riga);
		component.set('v.editedList',editedList);
	}*/
})