({
	retrieveCampaign: function (component) {
        var helper = this;
        var getCampaign = component.get('c.getCampaign');

        getCampaign.setParams({
            'campaignMemberId': component.get('v.recordId')
        });

        getCampaign.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                var campaignName = result.getReturnValue();
                component.set("v.campaignName", campaignName);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error during getCompanies: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            } else {
                console.log("Operation Incomplete");
            }
        });

        $A.enqueueAction(getCampaign);
    },

    retrieveEmail: function (component) {
        var helper = this;
        var getEmail = component.get('c.getEmail');

        getEmail.setParams({
            'campaignMemberId': component.get('v.recordId')
        });

        getEmail.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                var email = result.getReturnValue();
                component.set("v.email", email);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error during getCompanies: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            } else {
                console.log("Operation Incomplete");
            }
        });

        $A.enqueueAction(getEmail);
    },

    retrievePermission: function (component) {
        var helper = this;
        var getPermission = component.get('c.getPermission');

        getPermission.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                var permission = result.getReturnValue();
                component.set("v.checkPermission", permission);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error during getCompanies: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            } else {
                console.log("Operation Incomplete");
            }
        });

        $A.enqueueAction(getPermission);
    },

    retrieveMemberStatus: function (component) {
        var helper = this;
        var getMemberStatus = component.get('c.getPermission');

        getMemberStatus.setParams({
            'campaignMemberId': component.get('v.recordId')
        });

        getMemberStatus.setCallback(component, function (result) {
            var state = result.getState();
            if (component.isValid() && state === "SUCCESS") {
                var permission = result.getReturnValue();
                component.set("v.checkPermission", permission);
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error during getCompanies: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            } else {
                console.log("Operation Incomplete");
            }
        });

        $A.enqueueAction(getMemberStatus);
    },

    sendEmailHelper: function (component) {
        var helper = this;
        var sendMailCtrl = component.get('c.sendEmail');

        console.log(component.get('v.email'));
        console.log(component.get('v.recordId'));

        sendMailCtrl.setParams({
            'campaignMemberId': component.get('v.recordId'),
            'email': component.get('v.email')
        });

        sendMailCtrl.setCallback(component, function (result) {
            var state = result.getState();
            component.set("v.disabledButton", "false");
            if (component.isValid() && state === "SUCCESS") {
                var message = result.getReturnValue();
                component.set("v.messageEmail",result.getReturnValue());
                if(message === 'Ok'){
                    component.set("v.sendCorrect", true);
                }
            } else if (state === "ERROR") {
                var errors = result.getError();
                if (errors) {
                    if (errors[0] && errors[0].message) {
                        console.log("Error during getCompanies: " + errors[0].message);
                    }
                } else {
                    console.log("Unknown error");
                }
            } else {
                console.log("Operation Incomplete");
            }
        });
        $A.enqueueAction(sendMailCtrl);
    }
})