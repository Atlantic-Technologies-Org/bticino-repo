({
	doInit: function (component, event, helper) {
        helper.initRichiestaReso(component);
    },
    showSpinner: function (component) {
        component.set("v.isLoading", true);
    },
    hideSpinner: function (component) {
        component.set("v.isLoading", false);
    },
    submitButtonHandler: function (component, event, helper) {
        helper.updateRichiestaReso(component);
    },
    cancelButtonHandler: function (component, event, helper) {
        helper.handleCancel(component);
    },
})