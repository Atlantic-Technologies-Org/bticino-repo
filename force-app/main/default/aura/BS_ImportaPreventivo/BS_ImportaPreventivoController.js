({
	doInit : function(component, event, helper) {
		helper.retrieveOfferta(component, event, helper);
        helper.retrieveTipi(component, event, helper);
	},
    overRender : function(component,event,helper){
        helper.responsiveCSSBS(component, event, helper);
    },
    search : function(component,event,helper){
        component.set('v.bImportaBtn',true);
        component.set('v.messaggioErrore','');
        component.set('v.messaggioWarning','');
		component.set('v.prev2ImportId','');
        component.set('v.bCountRighe',false);
        helper.cercaPrev(component, event, helper);
    },
    importa : function(component,event,helper){
        helper.countRighePrev(component, event, helper);
        helper.verificaListino(component, event, helper);
		var errMsg = component.get("v.messaggioErrore");
        if(errMsg==''){
            helper.importaPrev(component, event, helper);
        }
        
    }
})