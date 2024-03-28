({
    checkIfMobile : function(component) {
        var mobileDevice = $A.get("$Browser.isPhone");
        component.set("v.isMobile", mobileDevice);
        console.log("IsMobile --> " + component.get("v.isMobile"));
    },

    getLabels : function(component) {
        var action = component.get("c.getFieldLabels");
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("getLabels Action Callback Status: " + state);
            if (state === "SUCCESS") {
                //console.log("LabelsMap Returned:\n" + JSON.stringify(response.getReturnValue()));
                component.set("v.labels", response.getReturnValue());
                this.setTableHeader(component);
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
            }
        });
        $A.enqueueAction(action);
    },

    setTableHeader : function(component) {
        var labelsObj = component.get("v.labels");
        var headerColumns = [
            {"label": labelsObj.Tr_DaCumulare, "fieldName": "isDaCumulare", "type": "boolean", "sortable": false},
            //{"label": labelsObj.TG_GroupInfo, "fieldName": "sedeErogazLink", "type": "text", "sortable": false},
            {"label": labelsObj.Tr_Type, "fieldName": "trattativaTypeLabel", "type": "text", "sortable": false},
            {"label": labelsObj.Tr_RecuperoMode, "fieldName": "recuperoModeLabel", "type": "text", "sortable": false},
            /*{"label": labelsObj.Tr_SedeErogaz, "fieldName": "sedeErogazLink", "type": "text", "sortable": false},*/
            {"label": labelsObj.TG_TargetFatturatoSum, "fieldName": "targetFatturatoSum", "type": "currency", "sortable": false},
            {"label": labelsObj.TG_RecuperoStimatoSum, "fieldName": "recuperoStimatoSum", "type": "currency", "sortable": false},
            {"label": labelsObj.TG_ImportoMoDispoSum, "fieldName": "importoMoDispoSum", "type": "currency", "sortable": false},
            {"label": labelsObj.TG_TrattativeGrouped, "fieldName": "recordCount", "type": "number", "sortable": false}
        ];
        component.set("v.tableHeader", headerColumns);
    },

    getReportUrl : function(component) {
        var action = component.get("c.getBaseReportUrl");
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("getReportUrl Action Callback Status: " + state);
            if (state === "SUCCESS") {
                console.log("Report URL Returned: sellout & sellin " + response.getReturnValue());
                component.set("v.reportUrls", response.getReturnValue());
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
            }
        });
        $A.enqueueAction(action);
    },

    /*getTrattativeList : function(component) {
        var action = component.get("c.getDefaultFilters");
        action.setParams({
            "accId" : component.get("v.recordId")
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("getTrattativeList Action Callback Status: " + state);
            if (state === "SUCCESS") {
                console.log("Filters Returned:\n" + response.getReturnValue());
                var filtersObj = JSON.parse(response.getReturnValue());
                component.set("v.tableFilters", filtersObj);
                this.getFilteredTrattativeList(component);
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
                this.showMessage(component, "error", $A.get("$Label.c.GenericError"), errors[0].message);
                this.hideSpinner(component);
            }
        });
        $A.enqueueAction(action);
    },*/

    getFilteredTrattativeList : function(component) {
        this.showSpinner(component);//BICSWITCHON
        var action = component.get("c.getFilteredTrattative");
        action.setParams({
            "accId" : component.get("v.recordId")/*, BICSWITCHON
            "serFilters" : JSON.stringify(component.get("v.tableFilters"))*/
        });
        action.setCallback(this, function(response) {
            var state = response.getState();
            //console.log("getFilteredTrattativeList Action Callback Status: " + state);
            if (state === "SUCCESS") {
                console.log("Trattative Returned:\n" + response.getReturnValue());
                var trattativeListReturned = JSON.parse(response.getReturnValue());
                component.set("v.trattativeList", trattativeListReturned);
            } else {
                var errors = response.getError();
                console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                console.log(JSON.stringify(errors));
                this.showMessage(component, "error", $A.get("$Label.c.GenericError"), errors[0].message);
            }
            this.hideSpinner(component);
        });
        $A.enqueueAction(action);
    },

    goToAsIs : function(component, selectedRow) {
        this.hideMessage(component);
        if (selectedRow.isDaCumulare) {
            var action = component.get("c.goToAsIsApex");
            action.setParams({
                "serTrattativaObj" : JSON.stringify(selectedRow),
                "accId" : component.get("v.recordId")//, BICSWITCHON
            });
            action.setCallback(this, function(response) {
                var state = response.getState();
                //console.log("goToAsIs Action Callback Status: " + state);
                if (state === "SUCCESS") {
                    var message = response.getReturnValue();
                    if (message.startsWith('URL:')) {
                        var urlRedirect = message.slice(4);
                        console.log('URLredirect: ' + urlRedirect);
                        window.open(urlRedirect,"_self");/*BICSWITCHON, "_blank"*/
                    } else if (message.startsWith('Errore:')) {
                        this.showMessage(component, "error", $A.get("$Label.c.GenericError"), message);
                    } else {
                        this.showMessage(component, "error", $A.get("$Label.c.GenericError"), message);
                    }
                } else {
                    var errors = response.getError();
                    console.log("Retrieving Failed with state: " + state + "\nerrorMessage: " + errors[0].message);
                    console.log(JSON.stringify(errors));
                    this.showMessage(component, "error", $A.get("$Label.c.GenericError"), errors[0].message);
                }
                this.hideSpinner(component);
            });
            $A.enqueueAction(action);
        } /*else if (component.get("v.reportUrl")) {
            var filtersString = "/view?fv3=" + selectedRow.recuperoModeValue + '&fv4=' + selectedRow.trattativaTypeValue + '&fv5=' + encodeURIComponent(selectedRow.sedeErogazName);
            console.log("Filters String:\n" + filtersString);
            window.open(component.get("v.reportUrl") + filtersString, "_blank");
        } else {
            this.showMessage(component, "error", $A.get("$Label.c.Error_ErrorRetrievingReport"), errors[0].message);
        }*/
    },

    includesFunction: function (container, value) {
        var returnValue = false;
        var pos = container.indexOf(value);
        if (pos >= 0) {
            returnValue = true;
        }
        return returnValue;
    },

    goToReport : function(component, selectedRow) {
            this.hideMessage(component);
            var reportUrls = component.get("v.reportUrls");
            if (reportUrls) {
                var trattativeSellin = ['02','03','04'];
                var reportUrl = reportUrls[0]; //report sellout
                console.log(component.get("v.reportUrls").length);
                if(this.includesFunction(trattativeSellin,selectedRow.trattativaTypeValue) && reportUrls.length>1){
                    reportUrl = reportUrls[1]; //report sellin
                }
                console.log(' select row ' + JSON.stringify(selectedRow));
                console.log(' select row ' + selectedRow.codiceCliente );
                var filtersString = "/view?fv3=" + selectedRow.recuperoModeValue + '&fv4=' + selectedRow.trattativaTypeValue + '&fv5=' + encodeURIComponent(selectedRow.sedeErogazName) + '&fv6=' + selectedRow.isDaCumulare + '&fv7=' + selectedRow.codiceCliente;

                window.open(reportUrl + filtersString, "_blank");
            } else {
                this.showMessage(component, "error", $A.get("$Label.c.Error_ErrorRetrievingReport"), errors[0].message);
            }
        },

    showSpinner : function(component) {
        component.set("v.isSpinner", true);
    },

    hideSpinner : function(component) {
        component.set("v.isSpinner", false);
    },
 
    showMessage : function(component, type, title, messageBody) {
        component.set("v.errorType", type);
        component.set("v.errorTitle", title);
        component.set("v.errorMessage", messageBody);
        component.set("v.showErrorMessage", true);
    },

    hideMessage : function(component) {
        component.set("v.showErrorMessage", false);
    }
});