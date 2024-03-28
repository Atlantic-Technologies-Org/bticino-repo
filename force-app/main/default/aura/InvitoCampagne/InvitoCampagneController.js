({
    init : function(component, event, helper) {
        console.log("theme: "+component.get("v.themeName"));
        var action = component.get("c.getContactInfo");
        var actionTheme = component.get("c.getUIThemeDescription");

        var recordId = component.get("v.recordId");
        action.setParams({contactId : recordId});
        action.setCallback(this, function(data) {
            var nom = data.getReturnValue();
            if(nom.errorMessage){
                helper.showToastError( nom.errorMessage );
                component.set("v.showPage", false); 
            } else {
                component.set("v.contactName", nom.contactName);
                component.set("v.accountName", nom.accountName);    
                component.set("v.contactEmail", nom.contactEmail);
                component.set("v.contactCell", nom.contactCell);
                if(!component.get("v.contactEmail"))
                    component.set("v.isSentDisabled",true);
                var campaignTypesMap = JSON.parse(nom.picklistValues);
                //console.log("°°°campaignTypesMap: "+JSON.stringify(campaignTypesMap));
                var ListCampTypes = [];
                for (var key in campaignTypesMap) {
                    ListCampTypes.push({
                        value: campaignTypesMap[key],
                        key: key
                    });
                }
                component.set("v.allCampaignTypes", ListCampTypes); 
                //console.log("°°°ListCampTypes: "+JSON.stringify(ListCampTypes));
            }
        });
        actionTheme.setCallback(this, function(a) {
            component.set("v.themeName", a.getReturnValue());
        });
        $A.enqueueAction(action);
        $A.enqueueAction(actionTheme);
        helper.getCourse(component,'');
        console.log("context: "+component.get("v.UserContext"));
        console.log("theme: "+component.get("v.themeName"));
    },
    handleCancel: function (component, event, helper) {
        
        var contId = component.get("v.recordId");
        helper.goToObject(component, contId);
        //history.back();
    },
    searchCourse : function(component, event, helper) {
        var type = component.get("v.TypeToFilter");
        //console.log("***type: "+type);
		var value = component.get("v.searchValue");
		if(!value || value.length<2)   
            value='';
        
        helper.getCourse(component,value);
	},
    inviaInviti : function(component, event, helper) {
        var campaignsForInvite = component.get("v.campaignsForInvite");
        //console.log(" invio email, campaignsForInvite: " + JSON.stringify(campaignsForInvite));
        console.log(" invio email, campaignsForInvite length: " + campaignsForInvite.length);
        
        if(campaignsForInvite.length < 1){
            helper.showToastWarning("Seleziona almeno una campagna!");
            console.log("dovrei mostrare toast di errore!");
            }
        else{
            var sendEmails = component.get("c.sendInv");
            var idNominativo = component.get("v.recordId");
            let contactEmail = component.get("v.contactEmail");
            let contactCell	 = component.get("v.contactCell");
            console.log("idNominativo: "+idNominativo);
            sendEmails.setParams({"cCorsi" 	: JSON.stringify(campaignsForInvite),
                                  "idNom"  	: idNominativo,
                                  "emailNom": contactEmail,
                                  "cellNom": contactCell});
            sendEmails.setCallback(this, function(data) {
                var state=data.getState();
                console.log("in callback, state: "+state);
                if(component.isValid() && state === "SUCCESS"){
                    var messaggi = data.getReturnValue();
                    console.log(JSON.stringify(messaggi));
                    if(messaggi.errorMessage){
                        console.log('ho errori' +messaggi.errorMessage);
                        helper.showToastError( messaggi.errorMessage );
                        //helper.showToastError("test toast message " );
                        //helper.showToastWarning("test toast message " );
                    } else if(messaggi.successMessage){
                        console.log('non ho errori ' +messaggi.successMessage);
                        helper.showToastSuccess( messaggi.successMessage );
                    }
                    
                }
                else if(state === "ERROR"){
                    console.log("in Callback error");
                    
                    var errors = data.getError();
                    if (errors) {
                        if (errors[0] && errors[0].message) {
                            //helper.showToastError("Error retrieving filters: " + errors[0].message);
                            console.log("Error message: " + errors[0].message);
                        }
                    } else {
                        //helper.showToastError("An unknown error has occurred");
                        console.log("Unknown error");
                    }
                    
                }else {
                    //helper.showToastError("The operation was not completed");
                    console.log("Operation Incomplete");
                }
                
            });
            $A.enqueueAction(sendEmails);
        }
        //svuoto campagne selezionate:
        if(campaignsForInvite.length > 0){
            component.set("v.campaignsForInvite", []);
            component.set("v.checkedAll", false);
            console.log("test: "+JSON.stringify(component.get("v.campaignsForInvite")));
           
            
            var value = component.get("v.searchValue");
            if(!value || value.length<2)   
                value='';
            
            helper.getCourse(component,value);
        }
	},
    disableSend:function(component, event){
    	var validity = component.find("emailField").get("v.validity");
    	//console.log(validity.valid); //returns true
         if(validity.valid && !validity.valueMissing) {
             component.set("v.isSentDisabled",false);
             //console.log("valid input");
         } else{
             component.set("v.isSentDisabled",true);
             //console.log(" not valid input");
         }
	},
    selectAll : function(component, event){
        //console.log("in selectAll, checkedAll: "+component.get("v.checkedAll"));
        if(component.get("v.checkedAll")){
            let campaigns = component.get("v.items");
            component.set("v.campaignsForInvite", campaigns);
            console.log("campaignsForInvite: "+JSON.stringify(campaigns.length));
        }
        else
            component.set("v.campaignsForInvite", []);
    },
    /*
    clear:function(component){
        component.set("v.searchValue","");
        component.set("v.write",false);
    },
    */
    showSpinner:function(component){
         var spinner = component.find("spinner");
        $A.util.removeClass(spinner, "slds-hide");
        
    },
    hideSpinner:function(component){
         var spinner = component.find("spinner");
        $A.util.addClass(spinner, "slds-hide");
    },
    logCampaignType:function(component){
         var type = component.get("v.TypeToFilter");
        console.log("campaign type: "+type);
    }
})