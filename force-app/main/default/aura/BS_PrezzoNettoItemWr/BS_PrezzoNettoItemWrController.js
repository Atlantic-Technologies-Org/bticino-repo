({
    doInit : function(component, event, helper) {
        var prodotto = component.get('v.prodotto');
        console.log('PrezzoNetto ' + JSON.stringify(prodotto));
        //if(!prodotto.bPrezzoNetto)
        console.log('nrighe ' + prodotto.numeroRighe)
        var prezzonettovalue = prodotto.totListinoRR;
        if(prodotto.numeroRighe==1){
            prezzonettovalue = prodotto.lstRighe[0].PrezzoNetto
        } else {
            var findDifference = false;
            for(var ind in prodotto.lstRighe){
                if(prodotto.lstRighe[ind].PrezzoNetto !=prezzonettovalue){
                    findDifference = true;
                    break;
                }
            }
            if(findDifference){
                prezzonettovalue = null
            }

        }
        prodotto.PrezzoNetto = prezzonettovalue;
        component.set('v.prodotto',prodotto );
    },
	verifyCheck : function(component, event, helper) {
		var bChoice = component.get('v.bChoiceProd');
        console.log('MIRKO::verifyCheck on Prod::bChoice: '+bChoice);
        component.set('v.bModifyProdWr',true);
        //var righeProdotto = component.get('v.prodotto.lstRighe');
        component.set('v.prodotto.bPrezzoNetto',bChoice);
        component.set('v.prodotto.bModificatoDistinto',bChoice);
        component.set('v.prodotto.bModificato',true);
        // for(var i=0; i<righeProdotto.length; i++) {
        //     righeProdotto[i].bPrezzoNetto = bChoice;
        //     if(!bChoice)
        //         righeProdotto[i].PrezzoNetto = righeProdotto[i].ListinoRR;
        // }
        // component.set('v.prodotto.lstRighe',righeProdotto);
        console.log('MIRKO::verifyCheck on Prod::bModifyProdWr: '+component.get('v.bModifyProdWr'));
	},
    verifyCheckSingleRow : function(component, event, helper) {
        console.log('MIRKO::verifyCheckSingleRow on Item::');

        component.set('v.bModifyProdWr',true);
        component.set('v.prodotto.bModificato',true);

        var prodotto = component.get('v.prodotto');
        if(!prodotto.bPrezzoNetto)
            prodotto.PrezzoNetto = prodotto.totListinoRR;

        //var righeProdotto = component.get('v.prodotto.lstRighe');
        /*for(var i=0; i<prodotto.lstRighe.length; i++) {
            prodotto.lstRighe[i].bPrezzoNetto = prodotto.bPrezzoNetto;
            if(!prodotto.bPrezzoNetto)
                prodotto.lstRighe[i].PrezzoNetto = prodotto.lstRighe[i].ListinoRR;
        }*/

		/*LaTrap*/
		for(var i=0; i<prodotto.lstRighe.length; i++) {
			var varPN = prodotto.lstRighe[i].PrezzoNetto;
			prodotto.lstRighe[i].bPrezzoNetto = prodotto.bPrezzoNetto;
			console.log('importi child ' + prodotto.lstRighe[i].PrezzoNetto);
			console.log('originale price ' + varPN)
			if(prodotto.lstRighe[i].PrezzoNetto!=null){
				console.log('ho un prezzo netto popolato');
				if(prodotto.bPrezzoNetto){
					if(prodotto.PrezzoNetto == null){
						prodotto.lstRighe[i].PrezzoNetto = varPN;
					} else {
						if(prodotto.PrezzoNetto == prodotto.totListinoRR){
							console.log('il prezzo netto è uguale al listino');
							prodotto.lstRighe[i].PrezzoNetto = prodotto.lstRighe[i].ListinoRR;
						} else {
								console.log('il prezzo netto non è uguale al listino');
								prodotto.lstRighe[i].PrezzoNetto = prodotto.PrezzoNetto;
						}
					}

				} else {
					prodotto.lstRighe[i].PrezzoNetto = prodotto.lstRighe[i].ListinoRR;
				}

			} else {
				prodotto.lstRighe[i].PrezzoNetto = prodotto.lstRighe[i].ListinoRR;
			}
		}
		/**/



        //component.set('v.prodotto.lstRighe',righeProdotto);
        component.set('v.prodotto',prodotto );

        //var mirko = component.get('v.riga.bModificato');
        //console.log('MIRKO::verifyCheckSingleProd::mirko::'+mirko);

        //var simone = component.get('v.riga.bModificato');
        //console.log('MIRKO::verifyCheckSingleProd::simone::'+simone);

    },
    differenziaSingleRow : function(component, event, helper) {
		var bChoice = component.get('v.prodotto.bModificatoDistinto');
        component.set('v.prodotto.bModificatoDistinto',!bChoice);
    }
    /*,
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