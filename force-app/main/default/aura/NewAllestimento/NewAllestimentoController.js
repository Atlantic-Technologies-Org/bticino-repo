({
	init : function(cmp, event, helper) {
        console.log("[NewAllestimentoController.js][init]");
		helper.setTipologieConfig(cmp);
    },
    typeChanged : function(cmp, event, helper) {
        helper.typeChanged(cmp);
    },
    installazioneChanged : function(cmp, event, helper){
        console.log("[NewAllestimentoController.js][installazioneChanged] installazioneChanged");
    },
    openProducts : function(cmp, event, helper) {
        var cmpTarget = cmp.find('productsModalbox');
        $A.util.addClass(cmpTarget, 'slds-fade-in-open');
        helper.openProducts(cmp);
    },
    closeProdotti : function(cmp, event, helper){
        var cmpTarget = cmp.find('productsModalbox');
        $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
        helper.clearProdotti(cmp);
    },
    saveAllestimento : function(cmp, event, helper){
        var params = event.getParam('arguments');
        var openNew = false;
        if (params) {
            var openNew = params.openNew;
            // add your code here
        }
        console.log("[NewAllestimentoController.js][saveAllestimento] openNew: " + openNew);
        helper.upsertAllestimento(cmp,openNew);
    },
    removeProdottoAllestimento : function(cmp, event, helper){
        var pill = event.getSource();
        var immagineProdotto = pill.get("v.name");
        helper.removeProdottoAllestimento(cmp, immagineProdotto);
    }
})