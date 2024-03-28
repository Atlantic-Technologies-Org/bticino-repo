({
	doInit : function(component, event, helper) {
		var action = component.get("c.getPromozioni");
        console.log("account "+component.get("v.recordId"));
        action.setParams({"accId": component.get("v.recordId")});

        //callback
        action.setCallback(this, function(response) {
//            alert("getResponse");
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {
                component.set("v.promozioni", JSON.parse(response.getReturnValue()));
                 if(JSON.parse(response.getReturnValue())==''){
                    component.set("v.errorMessage","Nessuna promozione valida");
                }
//                console.log("OUTPUT "+response.getReturnValue());
            } 
			else if (state === "ERROR") {
                var errors = response.getError();
                helper.errorHandler(component,errors);                    
            }     
            else {
                console.log('Problem response state: ' + state);
                component.set("v.errorMessage","Problem response state: " + state);
            }
		});
        //send call
        $A.enqueueAction(action);
    },
    /*****MOVED IN HELPER*****
    errorHandler:function(component,errors){    
        if(errors){
            if(errors[0] && errors[0].message)// To show other type of exceptions
                component.set("v.errorMessage", errors[0].message);
            if(errors[0] && errors[0].pageErrors) // To show DML exceptions
                component.set("v.errorMessage", errors[0].pageErrors[0].message); 
        }
        else
            component.set("v.errorMessage","Unknown error");
    },
    ***********/
    goTo:function(component, event, helper){
//        alert('click '+event.currentTarget.dataset.id);
//        var r=confirm("sei sicuro di continuare?");
//        if(!r) return ;        
//        console.log(event.target);

        //LATRAP BICSWT-478
        //var action = component.get("c.createOpportunity");
        var action = component.get("c.creaTrattativa");
        var promozioni=component.get("v.promozioni");
        var idx = event.currentTarget.getAttribute("data-id");
        var selectedItem=promozioni[idx];
//        console.log("params "+JSON.stringify(selectedItem));

        action.setParams({"idCampaign": selectedItem.objCamp.Id,
                          "nameAccount":selectedItem.Acc.Name,
                          "idAccount":selectedItem.Acc.Id,
                          "contattoId":selectedItem.Contatto.Id,
                         });

        //callback
        action.setCallback(this, function(response) {
//            alert("getResponse "+ JSON.stringify(response.getReturnValue()));
            var ret=response.getReturnValue();
            var state = response.getState();
            if(component.isValid() && state === "SUCCESS") {


                 console.log('return trattativa ' + JSON.stringify(ret.trattativa));
                  console.log('return listRigheMDN ' + JSON.stringify(ret.righeMDNList));
                   console.log('return memberId ' + JSON.stringify(ret.memberId));


                // console.log('retrun value ' + JSON.stringify(ret));
                /*var GeneraToVeloceEvt = $A.get("e.c:GeneraToVeloceEvt");
                GeneraToVeloceEvt.setParams({ "Trattativa" : ret.trattativa });
                GeneraToVeloceEvt.setParams({ "MemberId" : ret.memberId });
                GeneraToVeloceEvt.setParams({ "RigheMdn" : ret.righeMDNList });
                GeneraToVeloceEvt.fire();*/



                //LATRAP BICSWT-478 modificato passaggio dati da Bt_ToVeloce a BT_Trattativa
                //$A.get("e.c:navigateToView").setParams({view: "BT_Trattativa",params:{recordId:ret.optyId,memberId:ret.memberId}}).fire();

                $A.get("e.c:navigateToView").setParams({view: "BT_Trattativa",params:{trattativa:ret.trattativa,RigheMDN:ret.righeMDNList,idCampaign:ret.idCampaign,idContatto:ret.idContatto,idAccount:ret.idAccount}}).fire();


                
            } 
            else if (state === "ERROR") {
                var errors = response.getError();              
                helper.errorHandler(component,errors); 
            }     
            else {
                console.log('Problem creating trattativa, response state: ' + state);
                component.set("v.errorMessage","Problem response state: " + state);
            }
		});
        //send call
        $A.enqueueAction(action);
	},
    /*doCancel:function(){
         $A.get("e.force:closeQuickAction").fire();
    },*/
    showSpinner:function(component){
        var spinner = component.find("spinner");
        $A.util.removeClass(spinner, "slds-hide");
    },
    hideSpinner:function(component){
        var spinner = component.find("spinner");
        $A.util.addClass(spinner, "slds-hide");
    },
    
})