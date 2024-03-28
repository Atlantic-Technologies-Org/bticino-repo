({
    initMethod : function(component, event, helper) {
        helper.checkIfMobile(component);
        helper.getLabels(component); 
        helper.getReportUrl(component);
        helper.getFilteredTrattativeList(component);
        //helper.getTrattativeList(component);BICSWITCHON
    },

    goToAsIsAction : function(component, event, helper) {
        //Check that just one Trattativa is Selected
        var selectedRows = component.find("tableComponent").getSelectedRows();
        console.log("Selected Rows:\n" + JSON.stringify(selectedRows));
        if (selectedRows.length == 1 && selectedRows[0].isDaCumulare) {
           helper.goToAsIs(component, selectedRows[0]);
        } else if (selectedRows.length == 0) {
            helper.showMessage(component, "warning", $A.get("$Label.c.CheckSelectionTitle"), $A.get("$Label.c.SelectOneRow"));
        } else {
            helper.showMessage(component, "warning", $A.get("$Label.c.CheckSelectionTitle"), $A.get("$Label.c.SelectOnlyOneRow"));
        }
    },

    goToReportAction : function(component, event, helper) {
        //Check that just one Trattativa is Selected
        var selectedRows = component.find("tableComponent").getSelectedRows();
        console.log("Selected Rows:\n" + JSON.stringify(selectedRows));
        if (selectedRows.length == 1) {
           helper.goToReport(component, selectedRows[0]);
        } else if (selectedRows.length == 0) {
            helper.showMessage(component, "warning", $A.get("$Label.c.CheckSelectionTitle"), $A.get("$Label.c.SelectOneRow"));
        } else {
            helper.showMessage(component, "warning", $A.get("$Label.c.CheckSelectionTitle"), $A.get("$Label.c.SelectOnlyOneRow"));
        }
    },

    /*BICSWITCHON
    filtersUpdated : function(component, event, helper) {

        helper.hideMessage(component);
        var filtersObj = component.get("v.tableFilters");
        if (filtersObj.isRagSociale || filtersObj.isSedeInvio || filtersObj.isGgPuntoVendita) {
            helper.showSpinner(component);
            helper.getFilteredTrattativeList(component);
        } else {
            helper.showMessage(component, "warning", $A.get("$Label.c.RefineSearchFiltersTitle"), $A.get("$Label.c.RefineSearchFiltersBody"));
        }
    },*/

    updateIsDaCumulareBoolean: function (component, event) {
        var selectedRows = event.getParam('selectedRows');
        var isDaCumulare = selectedRows.length>0?selectedRows[0].isDaCumulare:false;

        component.set('v.isDaCumulare', isDaCumulare);
    }
});