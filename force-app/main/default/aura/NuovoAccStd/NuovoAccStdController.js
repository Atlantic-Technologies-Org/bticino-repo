({
	doInit : function(component, event, helper) {
		// essendo un accordo studio di devono recuperare tutti i clienti presenti nell'elenco
		//correlato Clienti Coinvolti

		//Richiamo la funzione presente nell'helper
		helper.getThisCliCoin(component, helper);


	},

    handleRadioClick: function(component, event,helper){
        var idCliente= document.querySelector('input[name="options"]:checked').id;
        console.log('idCliente ' + idCliente);
				component.set ('v.cliSel', idCliente );
    }
})