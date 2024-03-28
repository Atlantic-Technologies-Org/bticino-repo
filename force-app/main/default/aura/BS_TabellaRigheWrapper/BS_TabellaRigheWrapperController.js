({
	overRender : function(component,event,helper){
 	   helper.responsiveCSSBS(component, event, helper);
    },
	doInit : function(component, event, helper) {
		//console.log(JSON.stringify(component.get('v.selectedRigheList')));
	},
	//Segnalazine 159B MRicotta
    recalculateRecupero : function(component, event, helper) {
        console.log('testiamo 1234');
        var righeList = component.get('v.righeList');
        var selectedRigheList = component.get('v.selectedRigheList');
        var totRecupero = 0;
        var changeValue = false;
        for(var i = 0; i < selectedRigheList.length; i++) {
            for(var key in righeList){
                if(righeList[key].idWr===selectedRigheList[i].idWr){
                    console.log('test 2 ' +JSON.stringify(righeList[key]));
                    if(righeList[key].tipoTrattativa != righeList[key].oldTipoTrattativa){
                        righeList[key].oldTipoTrattativa = righeList[key].tipoTrattativa;
                        righeList[key].recupero = 0;
                        changeValue= true;
                    }
                    if(righeList[key].tipoTrattativa =='01'){
                        totRecupero = parseFloat(totRecupero) + parseFloat(righeList[key].recuperoEditable) ;
                    }else{
                        totRecupero = parseFloat(totRecupero) + parseFloat(righeList[key].recupero) ;
                    }
                }

            }
        }

        if(changeValue==true){
            component.set('v.righeList',righeList);
            component.set('v.totRecupero',totRecupero);
        }

    }

})