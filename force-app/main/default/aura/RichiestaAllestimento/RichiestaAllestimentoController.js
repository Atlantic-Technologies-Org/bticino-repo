({
	init : function(cmp, event, helper) {
        helper.setPuntiVendita(cmp);
        if(!cmp.get("v.recordId").startsWith("001")){
            cmp.set("v.isFromRichiesta", true);
        } else {
            cmp.set("v.isRichiestaChanged", true);
            helper.setTodayDate(cmp);
        }
	},
    handleLoad: function(cmp, event, helper) {
        cmp.set('v.showSpinner', false);
    },
    handleSubmit: function(cmp, event, helper) {
        cmp.set('v.disabled', true);
        cmp.set('v.showSpinner', true);
    },
    handleError: function(cmp, event, helper) {
        // errors are handled by lightning:inputField and lightning:messages
        // so this just hides the spinner
        cmp.set('v.showSpinner', false);
    },
    handleSuccess: function(cmp, event, helper) {
        var params = event.getParams();
        cmp.set('v.recordId', params.response.id);
        cmp.set('v.showSpinner', false);
        cmp.set('v.saved', true);
    },
    handleUploadFinished: function (cmp, event, helper) {
        // Get the list of uploaded files
        var uploadedFiles = event.getParam("files");
        helper.showToastSuccess(cmp, "Documenti caricati con successo");
    },
    setRichiestaChanged : function(cmp, event, helper) {
        console.log("[RichiestaAllestimentoController.js][setRichiestaChanged]");
        cmp.set("v.isRichiestaChanged", true);
    },
    openConfirmModal : function(cmp, event, helper) {
        console.log("[RichiestaAllestimentoController.js][openConfirmModal]");
        cmp.set("v.showShadow", true);
        var cmpTarget = cmp.find('confirmModal');
        $A.util.addClass(cmpTarget, 'slds-fade-in-open');
    },
    closeConfirmModal : function(cmp, event, helper) {
        console.log("[RichiestaAllestimentoController.js][closeConfirmModal]");
        cmp.set("v.showShadow", false);
        var cmpTarget = cmp.find('confirmModal');
        $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
    },
    openAllestimento : function(cmp, event, helper) {
        console.log("[RichiestaAllestimentoController.js][openAllestimento]");
        helper.saveRichiestaAllestimento(cmp, function(){
       		var allestimento = cmp.get("v.currentAllestimento");
            var cmpTarget = cmp.find('Modalbox');
            $A.util.addClass(cmpTarget, 'slds-fade-in-open');
            helper.createAllestimento(cmp, allestimento);
        });
    },
    openNewAllestimento : function(cmp, event, helper) {
        helper.saveRichiestaAllestimento(cmp, function(){
            var cmpTarget = cmp.find('Modalbox');
            $A.util.addClass(cmpTarget, 'slds-fade-in-open');
            helper.createAllestimento(cmp);
        });
    },
    inviaRichiesta : function(cmp, event, helper) {
        var richiestaAllestimento = cmp.get("v.richiestaAllestimento");
        richiestaAllestimento.Z_Stato__c = 'Inoltrata';
        cmp.set("v.richiestaAllestimento", richiestaAllestimento);
        cmp.set("v.isRichiestaChanged", true);
        helper.saveRichiestaAllestimento(cmp, function(){
            cmp.set("v.showShadow", false);
            var cmpTarget = cmp.find('confirmModal');
        	$A.util.removeClass(cmpTarget, 'slds-fade-in-open');
        });
    },
    saveAndOpenNewAllestimento : function(cmp, event, helper) {
        cmp.find("newAllestimentoCmp").saveAllestimento(true);
    },
    closeNewAllestimento : function(cmp, event, helper) {
        var cmpTarget = cmp.find('Modalbox');
        $A.util.removeClass(cmpTarget, 'slds-fade-in-open');
        helper.clearAllestimento(cmp);
    },
    closeAndOpenNewAllestimento : function(cmp, event, helper) {
        helper.clearAllestimento(cmp, true);
    },
    saveAllestimento : function(cmp, evenet, helper) {
        cmp.find("newAllestimentoCmp").saveAllestimento(false);
    }
})