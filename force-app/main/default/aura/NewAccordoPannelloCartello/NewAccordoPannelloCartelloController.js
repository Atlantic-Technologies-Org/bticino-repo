({
    initMethod : function(component, event, helper) {
        helper.checkIfMobile(component);
        helper.getLabels(component);
        helper.getAvailableRTs(component);
        helper.preliminaryChecks(component);
        //console.log("NewAccordoPannelloCartello Component Initializated!");
    },

    closeTheAction : function(component, event, helper) {
        helper.closeAction(component);
    },

    backSection : function(component, event, helper) {
        var currSection = component.get("v.currentSection");
        if (currSection == 1) {
            helper.closeAction(component);
        } else {
            component.set("v.currentSection", currSection - 1);
        }
    },

    nextSection : function(component, event, helper) {
        var currSection = component.get("v.currentSection");
        if (helper.isValidSection(component, currSection) /*&& currSection < component.get("v.lastSection")*/) {
            component.set("v.currentSection", currSection + 1);
        }
    },

    submitForm : function(component, event, helper) {
        console.log(JSON.stringify(component.get("v.allestimentoReq")));
        var currSection = component.get("v.currentSection");
        if (helper.isValidSection(component, currSection)) {
            helper.saveRecord(component);
        }
    }
});